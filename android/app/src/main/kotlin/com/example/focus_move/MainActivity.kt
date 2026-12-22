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
