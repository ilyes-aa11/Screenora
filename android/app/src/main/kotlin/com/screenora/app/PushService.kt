package com.screenora.app

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

/**
 * Receives the server's push messages (FCM data messages: `{type, ...}`).
 *
 * On a child phone, `rules_changed` and `unlinked` are handled here, natively,
 * so they take effect even while Screenora is closed: [RemoteRules.sync]
 * fetches the rules (or finds out the phone was unlinked) and updates the
 * blocker. Every message is then passed to Flutter if it is running
 * ([MainActivity.sendPushEvent]), which refreshes what's on screen.
 */
class PushService : FirebaseMessagingService() {

    /** Runs on a background thread; the network call is allowed to block. */
    override fun onMessageReceived(message: RemoteMessage) {
        val type = message.data["type"] ?: return
        when (type) {
            // "unlinked" is checked with the server rather than trusted: a late
            // message must not undo a re-link of this same phone.
            "rules_changed", "unlinked" -> RemoteRules.sync(applicationContext)
        }
        MainActivity.sendPushEvent(message.data)
    }

    override fun onNewToken(token: String) {
        // A child phone tells the server itself; Flutter may not be running.
        RemoteRules.sendPushToken(applicationContext, token)
        MainActivity.sendPushEvent(mapOf("type" to "token"))
    }
}
