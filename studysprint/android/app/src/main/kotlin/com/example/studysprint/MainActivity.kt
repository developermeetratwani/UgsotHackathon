package com.example.studysprint

import android.app.AppOpsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Native Android MethodChannel bridge for Regain-style Focus Shield.
 * Persists comma-separated package rules cleanly for FocusAccessibilityService
 * and optionally starts FocusShieldService as a backup foreground monitor.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "studysprint/app_blocker"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasUsageAccess" -> result.success(hasUsageStatsPermission())
                    "openUsageAccessSettings" -> {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                            data = Uri.parse("package:$packageName")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        try {
                            startActivity(intent)
                        } catch (_: Throwable) {
                            startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            })
                        }
                        result.success(true)
                    }
                    "hasOverlayPermission" -> {
                        val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            Settings.canDrawOverlays(this)
                        } else {
                            true
                        }
                        result.success(granted)
                    }
                    "openOverlaySettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName"),
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                        }
                        result.success(true)
                    }
                    "hasAccessibilityPermission" -> result.success(isAccessibilityServiceEnabled())
                    "openAccessibilitySettings" -> {
                        startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        })
                        result.success(true)
                    }
                    "openAppSettings" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.parse("package:$packageName"),
                            ).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            },
                        )
                        result.success(true)
                    }
                    "setFocusShield" -> {
                        val active = call.argument<Boolean>("active") ?: false
                        val rawList = call.argument<List<String>>("blockedPackages") ?: emptyList()
                        val blockShorts = call.argument<Boolean>("blockShorts") ?: true
                        val subject = call.argument<String>("subject") ?: "Focus Sprint"

                        val expanded = FocusShieldService.expandBlockedPackages(rawList, blockShorts)
                        FocusShieldService.saveShieldRules(
                            context = this,
                            active = active,
                            packages = expanded,
                            blockShorts = blockShorts,
                            subject = subject,
                        )

                        val serviceIntent = Intent(this, FocusShieldService::class.java)
                        val usageGranted = hasUsageStatsPermission()
                        val accGranted = isAccessibilityServiceEnabled()

                        if (active && expanded.isNotEmpty() && usageGranted) {
                            serviceIntent.action = FocusShieldService.ACTION_START
                            serviceIntent.putStringArrayListExtra(
                                FocusShieldService.EXTRA_PACKAGES,
                                ArrayList(expanded),
                            )
                            serviceIntent.putExtra(FocusShieldService.EXTRA_SUBJECT, subject)
                            try {
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                    startForegroundService(serviceIntent)
                                } else {
                                    startService(serviceIntent)
                                }
                            } catch (_: Throwable) {
                            }
                        } else {
                            serviceIntent.action = FocusShieldService.ACTION_STOP
                            try {
                                stopService(serviceIntent)
                            } catch (_: Throwable) {
                            }
                        }
                        result.success(active && expanded.isNotEmpty() && (accGranted || usageGranted))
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
            packageName,
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expected = ComponentName(this, FocusAccessibilityService::class.java)
        val enabled = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
        ) ?: return false
        return enabled.split(":").any { item ->
            val parsed = ComponentName.unflattenFromString(item.trim())
            parsed == expected
        }
    }
}
