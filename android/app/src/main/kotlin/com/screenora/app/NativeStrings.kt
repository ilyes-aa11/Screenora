package com.screenora.app

import android.content.Context
import java.util.Locale

/**
 * Text for the native block screen and the blocker notification, which are
 * drawn outside Flutter.
 *
 * Flutter sends the language the app is shown in (`setLanguage`); until it
 * has, the phone's language is used, falling back to English, the same rule
 * the app follows.
 */
class NativeStrings private constructor(private val language: String) {

    val code: String get() = language

    val isRtl: Boolean get() = language == "ar"

    fun blockedTitle(app: String) = when (language) {
        "ar" -> "$app محظور"
        "fr" -> "$app est bloquée"
        else -> "$app is blocked"
    }

    val blockedDetail: String
        get() = when (language) {
            "ar" -> "اخترت حظر هذا التطبيق في Screenora."
            "fr" -> "Vous avez choisi de bloquer cette app dans Screenora."
            else -> "You chose to block this app in Screenora."
        }

    fun limitTitle(app: String) = when (language) {
        "ar" -> "انتهى وقت $app لهذا اليوم"
        "fr" -> "$app, c’est fini pour aujourd’hui"
        else -> "$app is done for today"
    }

    fun limitDetail(used: Int, limit: Int) = when (language) {
        "ar" -> "استخدمت ${duration(used)} من حدك البالغ ${duration(limit)}. سيُفتح مجددًا غدًا."
        "fr" -> "Vous avez utilisé ${duration(used)} sur votre limite de ${duration(limit)}. " +
            "L’app sera de nouveau disponible demain."
        else -> "You used ${duration(used)} of your ${duration(limit)} limit. It unlocks again tomorrow."
    }

    val dailyTitle: String
        get() = when (language) {
            "ar" -> "تم بلوغ الحد اليومي لوقت الشاشة"
            "fr" -> "Limite quotidienne atteinte"
            else -> "Daily screen limit reached"
        }

    fun dailyDetail(used: Int, goal: Int) = when (language) {
        "ar" -> "قضيت ${duration(used)} على هاتفك اليوم، متجاوزًا حدك البالغ ${duration(goal)}. " +
            "ستُفتح التطبيقات مجددًا غدًا."
        "fr" -> "Vous avez passé ${duration(used)} sur votre téléphone aujourd’hui, au-delà de " +
            "votre limite de ${duration(goal)}. Les apps seront de nouveau disponibles demain."
        else -> "You've spent ${duration(used)} on your phone today, past your " +
            "${duration(goal)} limit. Apps unlock again tomorrow."
    }

    /** A schedule is open. */
    val scheduleTitle: String
        get() = when (language) {
            "ar" -> "وقت بعيد عن الشاشة"
            "fr" -> "Temps de pause"
            else -> "Time away"
        }

    fun scheduleDetail(name: String, endMinute: Int) = when (language) {
        "ar" -> "جدول «$name» نشط الآن. جميع التطبيقات محظورة حتى ${clockTime(endMinute)}."
        "fr" -> "Le planning « $name » est en cours. Toutes les apps sont bloquées jusqu’à " +
            "${clockTime(endMinute)}."
        else -> "“$name” is on. All apps are blocked until ${clockTime(endMinute)}."
    }

    val goHome: String
        get() = when (language) {
            "ar" -> "الذهاب إلى الشاشة الرئيسية"
            "fr" -> "Aller à l’écran d’accueil"
            else -> "Go to home screen"
        }

    val thisApp: String
        get() = when (language) {
            "ar" -> "هذا التطبيق"
            "fr" -> "Cette app"
            else -> "This app"
        }

    val channelName: String
        get() = when (language) {
            "ar" -> "حدود وقت الشاشة"
            "fr" -> "Limites de temps d’écran"
            else -> "Screen time limits"
        }

    val channelDescription: String
        get() = when (language) {
            "ar" -> "يظهر أثناء تطبيق Screenora لحدودك."
            "fr" -> "Affichée pendant que Screenora applique vos limites."
            else -> "Shown while Screenora enforces your limits."
        }

    val notificationTitle: String
        get() = when (language) {
            "ar" -> "حدود وقت الشاشة مفعّلة"
            "fr" -> "Les limites de temps d’écran sont actives"
            else -> "Screen time limits are on"
        }

    val notificationText: String
        get() = when (language) {
            "ar" -> "يغطي Screenora التطبيقات عند انتهاء وقتها."
            "fr" -> "Screenora masque les apps quand leur temps est écoulé."
            else -> "Screenora covers apps when their time is up."
        }

    /** `7:00 AM`, or `07:00` in French, like `Formatters.clockTime` in the app. */
    private fun clockTime(minuteOfDay: Int): String {
        val hour = minuteOfDay / 60
        val minute = (minuteOfDay % 60).toString().padStart(2, '0')
        if (language == "fr") return "${hour.toString().padStart(2, '0')}:$minute"
        val hour12 = if (hour % 12 == 0) 12 else hour % 12
        val period = when (language) {
            "ar" -> if (hour < 12) "ص" else "م"
            else -> if (hour < 12) "AM" else "PM"
        }
        return "$hour12:$minute $period"
    }

    /** `45m`, `2h`, `1h 05m` (in the current language). */
    fun duration(minutes: Int): String {
        val h = minutes / 60
        val m = minutes % 60
        val (hu, mu) = when (language) {
            "ar" -> " س" to " د"
            "fr" -> " h" to " min"
            else -> "h" to "m"
        }
        return when {
            h == 0 -> "$m$mu"
            m == 0 -> "$h$hu"
            else -> "$h$hu ${m.toString().padStart(2, '0')}$mu"
        }
    }

    companion object {
        private const val PREFS = "screenora_blocker"
        private const val KEY_LANGUAGE = "language"
        private val SUPPORTED = setOf("en", "ar", "fr")

        fun load(context: Context): NativeStrings {
            val saved = prefs(context).getString(KEY_LANGUAGE, null)
            val language = saved?.takeIf { it in SUPPORTED }
                ?: Locale.getDefault().language.takeIf { it in SUPPORTED }
                ?: "en"
            return NativeStrings(language)
        }

        /** Saves the app's language. Returns `true` if it changed. */
        fun save(context: Context, language: String): Boolean {
            val code = language.takeIf { it in SUPPORTED } ?: "en"
            if (prefs(context).getString(KEY_LANGUAGE, null) == code) return false
            prefs(context).edit().putString(KEY_LANGUAGE, code).apply()
            return true
        }

        private fun prefs(context: Context) =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    }
}
