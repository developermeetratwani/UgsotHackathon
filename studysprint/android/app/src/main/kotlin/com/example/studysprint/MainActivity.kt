package com.example.studysprint

import android.app.AppOpsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/**
 * Native Android MethodChannel bridge for StudySprint Focus Shield,
 * Razorpay Checkout, Avatar Picker, WhatsApp/System Share, and Soundscapes.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "studysprint/app_blocker"
    private val razorpayRequestCode = 9421
    private val avatarPickerRequestCode = 9422
    private var pendingRazorpayResult: MethodChannel.Result? = null
    private var pendingAvatarResult: MethodChannel.Result? = null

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
                    "openRazorpayCheckout" -> {
                        if (pendingRazorpayResult != null) {
                            result.success(mapOf("ok" to false, "error" to "Checkout already open"))
                            return@setMethodCallHandler
                        }
                        pendingRazorpayResult = result
                        val intent = Intent(this, RazorpayCheckoutActivity::class.java).apply {
                            putExtra(
                                RazorpayCheckoutActivity.EXTRA_KEY_ID,
                                call.argument<String>("keyId") ?: "",
                            )
                            putExtra(
                                RazorpayCheckoutActivity.EXTRA_ORDER_ID,
                                call.argument<String>("orderId") ?: "",
                            )
                            putExtra(
                                RazorpayCheckoutActivity.EXTRA_AMOUNT_PAISE,
                                call.argument<Int>("amountPaise") ?: 10000,
                            )
                            putExtra(
                                RazorpayCheckoutActivity.EXTRA_DESCRIPTION,
                                call.argument<String>("description") ?: "StudySprint",
                            )
                        }
                        try {
                            startActivityForResult(intent, razorpayRequestCode)
                        } catch (t: Throwable) {
                            pendingRazorpayResult = null
                            result.success(
                                mapOf(
                                    "ok" to false,
                                    "error" to (t.message ?: "Unable to launch Razorpay Checkout"),
                                ),
                            )
                        }
                    }
                    "startSoundscape" -> {
                        val track = call.argument<String>("track") ?: "No Music"
                        val vol = (call.argument<Double>("volume") ?: 0.6).toFloat()
                        FocusAudioEngine.start(track, vol)
                        result.success(true)
                    }
                    "stopSoundscape" -> {
                        FocusAudioEngine.stop()
                        result.success(true)
                    }
                    "setSoundscapeVolume" -> {
                        val vol = (call.argument<Double>("volume") ?: 0.6).toFloat()
                        FocusAudioEngine.setVolume(vol)
                        result.success(true)
                    }
                    "pickAvatarImage" -> {
                        if (pendingAvatarResult != null) {
                            result.success(null)
                            return@setMethodCallHandler
                        }
                        pendingAvatarResult = result
                        val pickIntent = Intent(Intent.ACTION_GET_CONTENT).apply {
                            type = "image/*"
                            addCategory(Intent.CATEGORY_OPENABLE)
                        }
                        try {
                            startActivityForResult(
                                Intent.createChooser(pickIntent, "Choose Profile Photo"),
                                avatarPickerRequestCode,
                            )
                        } catch (_: Throwable) {
                            pendingAvatarResult = null
                            result.success(null)
                        }
                    }
                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val title = call.argument<String>("title") ?: "Share via"
                        val preferWhatsApp = call.argument<Boolean>("preferWhatsApp") ?: false
                        val sendIntent = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        var launched = false
                        if (preferWhatsApp) {
                            try {
                                val waIntent = Intent(sendIntent).apply {
                                    setPackage("com.whatsapp")
                                }
                                startActivity(waIntent)
                                launched = true
                            } catch (_: Throwable) {
                                try {
                                    val waWeb = Intent(
                                        Intent.ACTION_VIEW,
                                        Uri.parse("https://wa.me/?text=${Uri.encode(text)}"),
                                    )
                                    startActivity(waWeb)
                                    launched = true
                                } catch (_: Throwable) {
                                }
                            }
                        }
                        if (!launched) {
                            try {
                                startActivity(Intent.createChooser(sendIntent, title))
                                launched = true
                            } catch (_: Throwable) {
                            }
                        }
                        result.success(launched)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == avatarPickerRequestCode && pendingAvatarResult != null) {
            val cb = pendingAvatarResult
            pendingAvatarResult = null
            if (resultCode == RESULT_OK && data?.data != null) {
                cb?.success(encodeAvatarUri(data.data!!))
            } else {
                cb?.success(null)
            }
            return
        }
        if (requestCode == razorpayRequestCode && pendingRazorpayResult != null) {
            val cb = pendingRazorpayResult
            pendingRazorpayResult = null
            if (resultCode == RESULT_OK && data != null) {
                cb?.success(
                    mapOf(
                        "ok" to true,
                        "paymentId" to (data.getStringExtra(RazorpayCheckoutActivity.RESULT_PAYMENT_ID) ?: ""),
                        "signature" to (data.getStringExtra(RazorpayCheckoutActivity.RESULT_SIGNATURE) ?: ""),
                    ),
                )
            } else {
                val cancelled = data?.getBooleanExtra(RazorpayCheckoutActivity.RESULT_CANCELLED, false) ?: true
                val err = data?.getStringExtra(RazorpayCheckoutActivity.RESULT_ERROR)
                    ?: if (cancelled) "CANCELLED" else "Payment not completed"
                cb?.success(mapOf("ok" to false, "error" to err))
            }
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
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

    private fun encodeAvatarUri(uri: Uri): String? {
        return try {
            contentResolver.openInputStream(uri)?.use { stream ->
                val raw = BitmapFactory.decodeStream(stream) ?: return null
                val size = minOf(raw.width, raw.height)
                val x = (raw.width - size) / 2
                val y = (raw.height - size) / 2
                val square = Bitmap.createBitmap(raw, x, y, size, size)
                val scaled = Bitmap.createScaledBitmap(square, 144, 144, true)
                val out = ByteArrayOutputStream()
                scaled.compress(Bitmap.CompressFormat.JPEG, 78, out)
                "data:image/jpeg;base64," + Base64.encodeToString(out.toByteArray(), Base64.NO_WRAP)
            }
        } catch (_: Throwable) {
            null
        }
    }
}
