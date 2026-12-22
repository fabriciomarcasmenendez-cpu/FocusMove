package com.example.focus_move

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import android.content.pm.PackageManager
import android.Manifest

class MainActivity : FlutterActivity() {
    private val channelName = "focus_move/usage"

    private fun hasUsageAccess(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "load" -> {
                        val prefs = getSharedPreferences("focus", Context.MODE_PRIVATE)
                        val routines = prefs.all.keys.filter { it.startsWith("routine_") }.mapNotNull { key ->
                            val id = key.removePrefix("routine_").toIntOrNull() ?: return@mapNotNull null
                            mapOf("id" to id, "name" to (prefs.getString(key, "") ?: ""), "minute" to prefs.getInt("minute_$id", 540))
                        }
                        val limits = prefs.all.keys.filter { it.startsWith("limit_") }.associate { key ->
                            key.removePrefix("limit_") to prefs.getInt(key, 0)
                        }
                        result.success(mapOf("routines" to routines, "limits" to limits))
                    }
                    "saveRoutine" -> {
                        val name = call.argument<String>("name")?.trim().orEmpty()
                        val minute = call.argument<Int>("minute") ?: -1
                        require(name.isNotEmpty() && minute in 0..1439)
                        val prefs = getSharedPreferences("focus", Context.MODE_PRIVATE)
                        val id = prefs.getInt("nextId", 1)
                        prefs.edit().putInt("nextId", id + 1).putString("routine_$id", name).putInt("minute_$id", minute).apply()
                        ReminderReceiver.schedule(this, id)
                        result.success(id)
                    }
                    "deleteRoutine" -> {
                        val id = call.argument<Int>("id") ?: error("Missing id")
                        ReminderReceiver.cancel(this, id)
                        getSharedPreferences("focus", Context.MODE_PRIVATE).edit().remove("routine_$id").remove("minute_$id").apply()
                        result.success(null)
                    }
                    "setLimit" -> {
                        val pkg = call.argument<String>("package") ?: error("Missing package")
                        val minutes = call.argument<Int>("minutes") ?: 0
                        require(pkg.isNotBlank() && minutes in 0..1440)
                        val edit = getSharedPreferences("focus", Context.MODE_PRIVATE).edit()
                        if (minutes == 0) edit.remove("limit_$pkg") else edit.putInt("limit_$pkg", minutes)
                        edit.apply()
                        result.success(null)
                    }
                    "notificationPermission" -> {
                        val allowed = Build.VERSION.SDK_INT < 33 || checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
                        if (!allowed) requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 100)
                        result.success(allowed)
                    }
                    "hasAccess" -> result.success(hasUsageAccess())
                    "openSettings" -> {
                        startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                        result.success(null)
                    }
                    "todayUsage" -> {
                        if (!hasUsageAccess()) {
                            result.error("permission_denied", "Activa el acceso de uso en Ajustes.", null)
                        } else {
                            val start = Calendar.getInstance().apply {
                                set(Calendar.HOUR_OF_DAY, 0)
                                set(Calendar.MINUTE, 0)
                                set(Calendar.SECOND, 0)
                                set(Calendar.MILLISECOND, 0)
                            }.timeInMillis
                            val end = System.currentTimeMillis()
                            val manager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
                            val stats = manager.queryUsageStats(UsageStatsManager.INTERVAL_DAILY, start, end)
                            val rows = stats.orEmpty().filter { it.totalTimeInForeground > 0 }
                                .groupBy { it.packageName }
                                .map { (pkg, entries) ->
                                    val label = try {
                                        val info = packageManager.getApplicationInfo(pkg, 0)
                                        packageManager.getApplicationLabel(info).toString()
                                    } catch (_: Exception) { pkg }
                                    mapOf("package" to pkg, "label" to label,
                                        "milliseconds" to entries.sumOf { it.totalTimeInForeground })
                                }.sortedByDescending { it["milliseconds"] as Long }
                            result.success(rows)
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("usage_error", e.message, null)
            }
        }
    }
}
