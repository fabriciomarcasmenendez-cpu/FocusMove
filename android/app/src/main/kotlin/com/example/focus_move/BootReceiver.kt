package com.example.focus_move

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val prefs = context.getSharedPreferences("focus", Context.MODE_PRIVATE)
        prefs.all.keys.filter { it.startsWith("routine_") }.forEach {
            it.removePrefix("routine_").toIntOrNull()?.let { id -> ReminderReceiver.schedule(context, id) }
        }
    }
}
