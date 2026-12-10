package com.example.studysprint

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Native Android MethodChannel bridge for Regain-style Focus Shield.
 * Uses UsageStatsManager to detect when a blocked app comes to foreground during an active sprint
 * and brings StudySprint back to focus.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "studysprint/app_blocker"
    private val handler = Handler(Looper.getMainLooper())
    private var shieldActive = false
    private var blockedPackages: Set<String> = emptySet()

    private val pollRunnable = object : Runnable {
        override fun run() {
            if (!shieldActive) return
            val fg = getForegroundPackage()
            if (fg != null && fg != packageName && blockedPackages.any { fg.contains(it) }) {
                val bringBack = Intent(this@MainActivity, MainActivity::class.java).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
                }
                startActivity(bringBack)
            }
            handler.postDelayed(this, 1200)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasUsageAccess" -> result.success(hasUsageStatsPermission())
                    "openUsageAccessSettings" -> {
                        startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        })
                        result.success(true)
                    }
                    "setFocusShield" -> {
                        val active = call.argument<Boolean>("active") ?: false
                        val rawList = call.argument<List<String>>("blockedPackages") ?: emptyList()
                        blockedPackages = rawList
                            .flatMap { it.split("·") }
                            .map { it.trim() }
                            .filter { it.contains(".") && !it.endsWith(".com") }
                            .toSet()
                        shieldActive = active && hasUsageStatsPermission()
                        handler.removeCallbacks(pollRunnable)
                        if (shieldActive) {
                            handler.postDelayed(pollRunnable, 1200)
                        }
                        result.success(shieldActive)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.unsafeCheckOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun getForegroundPackage(): String? {
        if (!hasUsageStatsPermission()) return null
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val end = System.currentTimeMillis()
        val stats = usm.queryUsageStats(UsageStatsManager.INTERVAL_DAILY, end - 5000, end)
        return stats?.maxByOrNull { it.lastTimeUsed }?.packageName
    }

    override fun onDestroy() {
        handler.removeCallbacks(pollRunnable)
        super.onDestroy()
    }
}
