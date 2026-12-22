package com.example.focus_move

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.app.*
import android.os.Build
import android.content.pm.PackageManager

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", 0)
        val prefs = context.getSharedPreferences("focus", Context.MODE_PRIVATE)
        val name = prefs.getString("routine_$id", null) ?: return
        if (Build.VERSION.SDK_INT >= 33 && context.checkSelfPermission("android.permission.POST_NOTIFICATIONS") != PackageManager.PERMISSION_GRANTED) { schedule(context, id); return }
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) nm.createNotificationChannel(NotificationChannel("routines", "Rutinas", NotificationManager.IMPORTANCE_DEFAULT))
        val open = PendingIntent.getActivity(context, id, Intent(context, MainActivity::class.java), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, "routines") else @Suppress("DEPRECATION") Notification.Builder(context)
        nm.notify(id, builder.setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("FocusMove").setContentText("Es hora de: $name").setContentIntent(open).setAutoCancel(true).build())
        schedule(context, id)
    }

    companion object {
        fun schedule(context: Context, id: Int) {
            val prefs = context.getSharedPreferences("focus", Context.MODE_PRIVATE)
            if (!prefs.contains("routine_$id")) return
            val minute = prefs.getInt("minute_$id", 540)
            val time = java.util.Calendar.getInstance().apply {
                set(java.util.Calendar.HOUR_OF_DAY, minute / 60)
                set(java.util.Calendar.MINUTE, minute % 60)
                set(java.util.Calendar.SECOND, 0)
                set(java.util.Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis()) add(java.util.Calendar.DAY_OF_YEAR, 1)
            }.timeInMillis
            val pending = PendingIntent.getBroadcast(context, id, Intent(context, ReminderReceiver::class.java).putExtra("id", id), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, pending)
        }
        fun cancel(context: Context, id: Int) {
            val pending = PendingIntent.getBroadcast(context, id, Intent(context, ReminderReceiver::class.java).putExtra("id", id), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            (context.getSystemService(Context.ALARM_SERVICE) as AlarmManager).cancel(pending)
        }
    }
}
