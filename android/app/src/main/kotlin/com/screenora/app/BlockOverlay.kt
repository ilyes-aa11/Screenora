package com.screenora.app

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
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
 * While it's up it holds audio focus, so apps that keep playing in the
 * background (music, video with background play) are told to stop.
 *
 * Needs "Display over other apps" (`Settings.canDrawOverlays`).
 */
class BlockOverlay(private val context: Context) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    /** Built once and reused, so showing the overlay only adds a window. */
    private val root: View by lazy { buildView() }
    private var attached = false
    private var shown: BlockReason? = null
    private var shownLanguage: String? = null

    private lateinit var icon: ImageView
    private lateinit var title: TextView
    private lateinit var detail: TextView
    private lateinit var button: Button

    private val focusListener = AudioManager.OnAudioFocusChangeListener { }
    private val focusRequest: AudioFocusRequest? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build(),
                )
                .setOnAudioFocusChangeListener(focusListener)
                .build()
        } else {
            null
        }

    val isShowing: Boolean get() = attached

    /** Whether it's up because of a schedule. */
    val isShowingSchedule: Boolean get() = attached && shown is BlockReason.Scheduled

    /** Shows the overlay for [reason], or updates the text if it's already up. */
    fun show(reason: BlockReason) {
        val strings = NativeStrings.load(context)
        if (reason != shown || strings.code != shownLanguage) {
            bind(reason, strings)
            shown = reason
            shownLanguage = strings.code
        }
        if (!attached) {
            windowManager.addView(root, layoutParams())
            attached = true
            silenceOtherApps()
        }
    }

    fun hide() {
        if (attached) {
            runCatching { windowManager.removeView(root) }
            attached = false
            releaseAudio()
        }
        shown = null
        shownLanguage = null
    }

    /**
     * Takes lasting audio focus: well-behaved players pause and don't resume
     * on their own when it's given back.
     */
    private fun silenceOtherApps() {
        runCatching {
            if (focusRequest != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioManager.requestAudioFocus(focusRequest)
            } else {
                @Suppress("DEPRECATION")
                audioManager.requestAudioFocus(
                    focusListener,
                    AudioManager.STREAM_MUSIC,
                    AudioManager.AUDIOFOCUS_GAIN,
                )
            }
        }
    }

    private fun releaseAudio() {
        runCatching {
            if (focusRequest != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioManager.abandonAudioFocusRequest(focusRequest)
            } else {
                @Suppress("DEPRECATION")
                audioManager.abandonAudioFocus(focusListener)
            }
        }
    }

    private fun bind(reason: BlockReason, strings: NativeStrings) {
        root // make sure the views exist
        val appName = appLabel(reason.packageName, strings)
        when (reason) {
            is BlockReason.AppBlocked -> {
                title.text = strings.blockedTitle(appName)
                detail.text = strings.blockedDetail
            }
            is BlockReason.AppLimit -> {
                title.text = strings.limitTitle(appName)
                detail.text = strings.limitDetail(reason.usedMinutes, reason.limitMinutes)
            }
            is BlockReason.Scheduled -> {
                title.text = strings.scheduleTitle
                detail.text = strings.scheduleDetail(reason.scheduleName, reason.endMinute)
            }
            is BlockReason.DailyLimit -> {
                title.text = strings.dailyTitle
                detail.text = strings.dailyDetail(reason.usedMinutes, reason.goalMinutes)
            }
        }
        button.text = strings.goHome
        root.layoutDirection =
            if (strings.isRtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR
        val drawable = runCatching {
            context.packageManager.getApplicationIcon(reason.packageName)
        }.getOrNull()
        icon.setImageDrawable(drawable)
        icon.visibility = if (drawable != null) View.VISIBLE else View.GONE
    }

    private fun goHome() {
        val home = Intent(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_HOME)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        runCatching { context.startActivity(home) }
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
        button = Button(context).apply {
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

    private fun appLabel(packageName: String, strings: NativeStrings): String = try {
        val pm = context.packageManager
        pm.getApplicationLabel(pm.getApplicationInfo(packageName, 0)).toString()
    } catch (e: Exception) {
        strings.thisApp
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
