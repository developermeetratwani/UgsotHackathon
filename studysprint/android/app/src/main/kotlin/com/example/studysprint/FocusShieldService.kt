package com.example.studysprint

import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Process
import android.provider.Settings
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Foreground Service powering real-time Android app blocking during Focus Shield sprints.
 * Uses UsageStatsManager.queryEvents (ACTIVITY_RESUMED) + WindowManager system overlay
 * so Android 10-15 background activity restrictions cannot bypass the shield.
 */
class FocusShieldService : Service() {
    companion object {
        const val PREFS_NAME = "studysprint_shield_prefs"
        const val KEY_ACTIVE = "shield_active"
        const val KEY_PACKAGES = "blocked_packages"
        const val KEY_BLOCK_SHORTS = "block_shorts"

        const val ACTION_START = "com.example.studysprint.SHIELD_START"
        const val ACTION_STOP = "com.example.studysprint.SHIELD_STOP"
        const val EXTRA_PACKAGES = "blockedPackages"
        const val EXTRA_SUBJECT = "subject"
        private const val CHANNEL_ID = "studysprint_focus_shield"
        private const val NOTIFICATION_ID = 4102

        @Volatile
        var isRunning: Boolean = false
            private set

        private val APP_SYNONYMS: Map<String, List<String>> = mapOf(
            "instagram" to listOf("com.instagram.android", "com.instagram.lite"),
            "youtube" to listOf("com.google.android.youtube", "com.google.android.apps.youtube.kids"),
            "shorts" to listOf("com.google.android.youtube"),
            "snapchat" to listOf("com.snapchat.android"),
            "whatsapp" to listOf("com.whatsapp", "com.whatsapp.w4b"),
            "facebook" to listOf("com.facebook.katana", "com.facebook.lite"),
            "twitter" to listOf("com.twitter.android"),
            "x.com" to listOf("com.twitter.android"),
            "reddit" to listOf("com.reddit.frontpage"),
            "pubg" to listOf("com.pubg.imobile", "com.tencent.ig"),
            "bgmi" to listOf("com.pubg.imobile"),
            "freefire" to listOf("com.dts.freefireth", "com.dts.freefiremax"),
            "games" to listOf("com.pubg.imobile", "com.dts.freefireth", "com.supercell.clashofclans"),
            "telegram" to listOf("org.telegram.messenger"),
            "discord" to listOf("com.discord"),
            "netflix" to listOf("com.netflix.mediaclient"),
        )

        fun expandBlockedPackages(rawEntries: List<String>, blockShorts: Boolean): Set<String> {
            val resolved = mutableSetOf<String>()
            for (raw in rawEntries) {
                val lower = raw.lowercase()
                for (token in lower.split("·", ",")) {
                    val trimmed = token.trim()
                    if (trimmed.isEmpty()) continue
                    if (trimmed.startsWith("com.") || trimmed.startsWith("org.") || trimmed.startsWith("in.")) {
                        resolved.add(trimmed)
                    }
                    for ((keyword, pkgs) in APP_SYNONYMS) {
                        if (trimmed.contains(keyword)) {
                            resolved.addAll(pkgs)
                        }
                    }
                }
            }
            if (blockShorts) {
                resolved.add("com.google.android.youtube")
            }
            return resolved
        }
    }

    private val handler = Handler(Looper.getMainLooper())
    private var blockedPackages: Set<String> = emptySet()
    private var currentSubject: String = "Study Sprint"
    private var lastDetectedForeground: String? = null
    private var lastTriggerMs: Long = 0L
    private var overlayView: LinearLayout? = null

    private val pollRunnable = object : Runnable {
        override fun run() {
            if (!isRunning) return
            val fg = queryLatestForegroundPackage()
            if (fg != null) {
                lastDetectedForeground = fg
            }
            val activePkg = lastDetectedForeground
            if (activePkg != null && activePkg == packageName) {
                dismissOverlay()
            } else if (activePkg != null && shouldBlockPackage(activePkg)) {
                val now = System.currentTimeMillis()
                if (now - lastTriggerMs >= 1100L) {
                    lastTriggerMs = now
                    showShieldOverlay(activePkg)
                    bringStudySprintToFront()
                }
            }
            handler.postDelayed(this, 450L)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            isRunning = false
            handler.removeCallbacks(pollRunnable)
            dismissOverlay()
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
            return START_NOT_STICKY
        }

        val pkgs = intent?.getStringArrayListExtra(EXTRA_PACKAGES) ?: arrayListOf()
        blockedPackages = pkgs.toSet()
        currentSubject = intent?.getStringExtra(EXTRA_SUBJECT)?.takeIf { it.isNotBlank() } ?: "Focus Sprint"

        ensureNotificationChannel()
        startForeground(NOTIFICATION_ID, buildNotification())
        isRunning = true
        handler.removeCallbacks(pollRunnable)
        handler.post(pollRunnable)
        return START_STICKY
    }

    override fun onDestroy() {
        isRunning = false
        handler.removeCallbacks(pollRunnable)
        dismissOverlay()
        super.onDestroy()
    }

    private fun shouldBlockPackage(pkg: String): Boolean {
        val lower = pkg.lowercase()
        if (lower == packageName.lowercase()) return false
        if (lower.contains("launcher") || lower == "com.android.systemui" || lower == "com.android.settings") {
            return false
        }
        return blockedPackages.any { target -> lower == target || lower.contains(target) }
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

    private fun queryLatestForegroundPackage(): String? {
        if (!hasUsageStatsPermission()) return null
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val end = System.currentTimeMillis()
        val events = usm.queryEvents(end - 60_000L, end)
        val event = UsageEvents.Event()
        var latestPkg: String? = null
        var latestTime = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val isForegroundEvent =
                event.eventType == UsageEvents.Event.ACTIVITY_RESUMED ||
                    event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND
            if (isForegroundEvent && event.timeStamp >= latestTime && !event.packageName.isNullOrBlank()) {
                latestTime = event.timeStamp
                latestPkg = event.packageName
            }
        }
        return latestPkg
    }

    private fun bringStudySprintToFront() {
        try {
            val intent = Intent(this, MainActivity::class.java).apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                )
            }
            startActivity(intent)
        } catch (_: Throwable) {
            // If Android blocks background activity launch, WindowManager overlay still stays visible.
        }
    }

    private fun showShieldOverlay(blockedPkg: String) {
        if (!Settings.canDrawOverlays(this)) return
        if (overlayView != null) return
        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager

        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#B83A06"))
            val pad = (resources.displayMetrics.density * 28).toInt()
            setPadding(pad, pad, pad, pad)
        }

        val badge = TextView(this).apply {
            text = "SHIELD ACTIVE"
            textSize = 13f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.parseColor("#FED7AA"))
            gravity = Gravity.CENTER
        }

        val title = TextView(this).apply {
            text = "Focus Shield Active"
            textSize = 26f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, 18, 0, 10)
        }

        val body = TextView(this).apply {
            text = "Blocked $blockedPkg while studying $currentSubject.\nTake a breath and stay locked in."
            textSize = 15f
            setTextColor(Color.parseColor("#FFF7ED"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 36)
        }

        val returnBtn = Button(this).apply {
            text = "Return to StudySprint"
            setTypeface(null, Typeface.BOLD)
            setBackgroundColor(Color.WHITE)
            setTextColor(Color.parseColor("#B83A06"))
            val hp = (resources.displayMetrics.density * 22).toInt()
            val vp = (resources.displayMetrics.density * 14).toInt()
            setPadding(hp, vp, hp, vp)
            setOnClickListener {
                dismissOverlay()
                bringStudySprintToFront()
            }
        }

        container.addView(badge)
        container.addView(title)
        container.addView(body)
        container.addView(returnBtn)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            },
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        )

        try {
            wm.addView(container, params)
            overlayView = container
        } catch (_: Throwable) {
            overlayView = null
        }
    }

    private fun dismissOverlay() {
        val view = overlayView ?: return
        overlayView = null
        try {
            val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
            wm.removeView(view)
        } catch (_: Throwable) {
        }
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val existing = nm.getNotificationChannel(CHANNEL_ID)
            if (existing == null) {
                val ch = NotificationChannel(
                    CHANNEL_ID,
                    "StudySprint Focus Shield",
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    description = "Active while blocking Instagram, Shorts, and distracting apps."
                }
                nm.createNotificationChannel(ch)
            }
        }
    }

    private fun buildNotification(): Notification {
        val openIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            openIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setContentTitle("Focus Shield Active · $currentSubject")
            .setContentText("Blocking ${blockedPackages.size} distracting app targets")
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock)
            .setOngoing(true)
            .setContentIntent(pendingIntent)
            .build()
    }
}
