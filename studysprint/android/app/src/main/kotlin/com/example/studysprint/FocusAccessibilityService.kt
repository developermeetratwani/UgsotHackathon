package com.example.studysprint

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.os.Build
import android.view.Gravity
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Primary zero-delay Android app blocker using AccessibilityService + TYPE_ACCESSIBILITY_OVERLAY.
 * Draws a full-screen StudySprint Lock UI directly on top of Instagram, Snapchat, Games, or
 * YouTube Shorts without requiring SYSTEM_ALERT_WINDOW or background activity launch exemptions.
 */
class FocusAccessibilityService : AccessibilityService() {
    private var lastTriggerMs: Long = 0L
    private var overlayView: LinearLayout? = null

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        val ev = event ?: return
        val pkg = ev.packageName?.toString()?.lowercase() ?: return

        if (pkg == packageName.lowercase() || pkg.contains("launcher") || pkg.contains("home")) {
            dismissOverlay()
            return
        }
        if (pkg == "com.android.systemui" || pkg == "com.android.settings") {
            return
        }

        val rules = FocusShieldService.loadShieldRules(this)
        if (!rules.active) {
            dismissOverlay()
            return
        }

        var blockedMatch = rules.packages.any { target -> pkg == target || pkg.contains(target) }
        var blockLabel = pkg

        if (!blockedMatch && rules.blockShorts) {
            if (pkg == "com.google.android.youtube" && containsShortsNode(rootInActiveWindow)) {
                blockedMatch = true
                blockLabel = "YouTube Shorts"
            } else if (pkg.contains("instagram") && containsReelsNode(rootInActiveWindow)) {
                blockedMatch = true
                blockLabel = "Instagram Reels"
            }
        }

        if (!blockedMatch) {
            dismissOverlay()
            return
        }

        val now = System.currentTimeMillis()
        if (now - lastTriggerMs < 700L && overlayView != null) return
        lastTriggerMs = now

        // First attach full-screen Accessibility Overlay directly above Instagram/Shorts.
        showAccessibilityOverlay(blockLabel, rules.subject)
    }

    private fun showAccessibilityOverlay(blockedName: String, subject: String) {
        if (overlayView != null) return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP_MR1) {
            performGlobalAction(GLOBAL_ACTION_HOME)
            return
        }

        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val density = resources.displayMetrics.density

        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#050505"))
            val pad = (density * 28).toInt()
            setPadding(pad, pad, pad, pad)
        }

        val badge = TextView(this).apply {
            text = "MINDFUL PAUSE · STRICT MODE"
            textSize = 13f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.parseColor("#83D65C"))
            gravity = Gravity.CENTER
        }

        val title = TextView(this).apply {
            text = "Take a Deep Breath"
            textSize = 26f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.parseColor("#FCFFFA"))
            gravity = Gravity.CENTER
            setPadding(0, (density * 14).toInt(), 0, (density * 10).toInt())
        }

        val body = TextView(this).apply {
            text = "Blocked $blockedName while $subject is locked.\nReturn to StudySprint Focus Shield."
            textSize = 15f
            setTextColor(Color.parseColor("#A1A69F"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, (density * 26).toInt())
        }

        val returnBtn = Button(this).apply {
            text = "Return to StudySprint"
            setTypeface(null, Typeface.BOLD)
            setBackgroundColor(Color.parseColor("#83D65C"))
            setTextColor(Color.parseColor("#0D0D0D"))
            setPadding((density * 22).toInt(), (density * 14).toInt(), (density * 22).toInt(), (density * 14).toInt())
            setOnClickListener {
                dismissOverlay()
                performGlobalAction(GLOBAL_ACTION_HOME)
                launchStudySprint()
            }
        }

        val exitHomeBtn = Button(this).apply {
            text = "Exit to Home Screen"
            setTextColor(Color.parseColor("#FCFFFA"))
            setBackgroundColor(Color.TRANSPARENT)
            setPadding((density * 16).toInt(), (density * 14).toInt(), (density * 16).toInt(), (density * 10).toInt())
            setOnClickListener {
                dismissOverlay()
                performGlobalAction(GLOBAL_ACTION_HOME)
            }
        }

        container.addView(badge)
        container.addView(title)
        container.addView(body)
        container.addView(returnBtn)
        container.addView(exitHomeBtn)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        )

        try {
            wm.addView(container, params)
            overlayView = container
        } catch (_: Throwable) {
            overlayView = null
            performGlobalAction(GLOBAL_ACTION_HOME)
            launchStudySprint()
        }
    }

    private fun launchStudySprint() {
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

    private fun containsShortsNode(root: AccessibilityNodeInfo?): Boolean {
        if (root == null) return false
        val idMatches = listOf(
            "com.google.android.youtube:id/reel_recycler",
            "com.google.android.youtube:id/reel_watch_fragment_root",
            "com.google.android.youtube:id/shorts_player_view",
        )
        for (viewId in idMatches) {
            if (root.findAccessibilityNodeInfosByViewId(viewId)?.isNotEmpty() == true) {
                return true
            }
        }
        return false
    }

    private fun containsReelsNode(root: AccessibilityNodeInfo?): Boolean {
        if (root == null) return false
        val idMatches = listOf(
            "com.instagram.android:id/clips_viewer_view_pager",
            "com.instagram.android:id/clips_tab",
        )
        for (viewId in idMatches) {
            if (root.findAccessibilityNodeInfosByViewId(viewId)?.isNotEmpty() == true) {
                return true
            }
        }
        return false
    }

    override fun onInterrupt() {
        dismissOverlay()
    }

    override fun onDestroy() {
        dismissOverlay()
        super.onDestroy()
    }
}
