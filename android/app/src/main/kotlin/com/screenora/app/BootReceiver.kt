package com.screenora.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Restarts enforcement after the phone reboots, if any rules are saved. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        if (!BlockingRules.load(context).isEmpty) BlockerService.start(context)
    }
}
