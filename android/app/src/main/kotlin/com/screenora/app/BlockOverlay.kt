package com.screenora.app

import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.util.TypedValue
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView

/**
 * A full-screen window drawn over the blocked app. It swallows every touch,
 * so the app underneath can't be used until the user leaves it.
 *
 * Needs "Display over other apps" (`Settings.canDrawOverlays`).
 */
class BlockOverlay(private val context: Context, private val helper: ScreenTimeHelper) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private var root: View? = null
    private var shown: BlockReason? = null

    private lateinit var icon: ImageView
    private lateinit var title: TextView
    private lateinit var detail: TextView

    val isShowing: Boolean get() = root != null

    /** Shows the overlay for [reason], or updates the text if it's already up. */
    fun show(reason: BlockReason) {
        if (root == null) {
            val view = buildView()
            windowManager.addView(view, layoutParams())
            root = view
        }
        if (reason != shown) bind(reason)
        shown = reason
    }

    fun hide() {
        root?.let { runCatching { windowManager.removeView(it) } }
        root = null
        shown = null
    }

    private fun bind(reason: BlockReason) {
        val appName = appLabel(reason.packageName)
        when (reason) {
            is BlockReason.AppBlocked -> {
                title.text = "$appName is blocked"
                detail.text = "You chose to block this app in Screenora."
            }
            is BlockReason.AppLimit -> {
                title.text = "$appName is done for today"
                detail.text = "You used ${duration(reason.usedMinutes)} of your " +
                    "${duration(reason.limitMinutes)} limit. It unlocks again tomorrow."
            }
            is BlockReason.DailyLimit -> {
                title.text = "Daily screen limit reached"
                detail.text = "You've spent ${duration(reason.usedMinutes)} on your phone today, " +
                    "past your ${duration(reason.goalMinutes)} limit. Apps unlock again tomorrow."
            }
        }
        val png = helper.getAppIcon(reason.packageName)
        if (png != null) {
            icon.setImageBitmap(BitmapFactory.decodeByteArray(png, 0, png.size))
            icon.visibility = View.VISIBLE
        } else {
            icon.visibility = View.GONE
        }
    }

    private fun goHome() {
        val home = Intent(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_HOME)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(home)
        hide()
    }

    private fun buildView(): View {
        icon = ImageView(context).apply {
            layoutParams = LinearLayout.LayoutParams(dp(72), dp(72)).apply {
                bottomMargin = dp(24)
            }
        }
        title = TextView(context).apply {
            setTextColor(INK)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 24f)
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }
        detail = TextView(context).apply {
            setTextColor(MUTED)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            gravity = Gravity.CENTER
            setLineSpacing(0f, 1.2f)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply { topMargin = dp(12); bottomMargin = dp(32) }
        }
        val button = Button(context).apply {
            text = "Go to home screen"
            isAllCaps = false
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            typeface = Typeface.DEFAULT_BOLD
            background = GradientDrawable().apply {
                setColor(ACCENT)
                cornerRadius = dp(14).toFloat()
            }
            setPadding(dp(28), dp(14), dp(28), dp(14))
            setOnClickListener { goHome() }
        }

        val content = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(32), dp(32), dp(32), dp(32))
            addView(icon)
            addView(title)
            addView(detail)
            addView(button)
        }

        // Back leaves the blocked app too, instead of reaching it.
        return object : FrameLayout(context) {
            override fun dispatchKeyEvent(event: KeyEvent): Boolean {
                if (event.keyCode == KeyEvent.KEYCODE_BACK) {
                    if (event.action == KeyEvent.ACTION_UP) goHome()
                    return true
                }
                return super.dispatchKeyEvent(event)
            }
        }.apply {
            setBackgroundColor(PAPER)
            isClickable = true // swallow touches
            isFocusableInTouchMode = true
            addView(
                content,
                FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.MATCH_PARENT,
                    FrameLayout.LayoutParams.WRAP_CONTENT,
                    Gravity.CENTER,
                ),
            )
        }
    }

    private fun layoutParams(): WindowManager.LayoutParams {
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }
        return WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            type,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.OPAQUE,
        ).apply { gravity = Gravity.CENTER }
    }

    private fun appLabel(packageName: String): String = try {
        val pm = context.packageManager
        pm.getApplicationLabel(pm.getApplicationInfo(packageName, 0)).toString()
    } catch (e: Exception) {
        "This app"
    }

    private fun duration(minutes: Int): String {
        val h = minutes / 60
        val m = minutes % 60
        return when {
            h == 0 -> "${m}m"
            m == 0 -> "${h}h"
            else -> "${h}h ${m.toString().padStart(2, '0')}m"
        }
    }

    private fun dp(value: Int): Int =
        (value * context.resources.displayMetrics.density).toInt()

    private companion object {
        val PAPER = Color.rgb(0xF7, 0xF4, 0xEE)
        val INK = Color.rgb(0x1F, 0x24, 0x2B)
        val MUTED = Color.rgb(0x5F, 0x66, 0x70)
        val ACCENT = Color.rgb(0x2F, 0x6F, 0x5E)
    }
}
