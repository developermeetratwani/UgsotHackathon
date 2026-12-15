package com.example.studysprint

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Real-time AccessibilityService blocker (Regain/Opal pattern).
 * Fires instantaneously when any distracting app (Instagram, Snapchat, Games, YouTube Shorts)
 * opens on screen, performs GLOBAL_ACTION_HOME, and brings StudySprint back to focus.
 */
class FocusAccessibilityService : AccessibilityService() {
    private var lastTriggerMs: Long = 0L

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        val ev = event ?: return
        val pkg = ev.packageName?.toString()?.lowercase() ?: return
        if (pkg == packageName.lowercase() || pkg.contains("launcher") || pkg == "com.android.systemui") {
            return
        }

        val prefs = getSharedPreferences(FocusShieldService.PREFS_NAME, Context.MODE_PRIVATE)
        val active = prefs.getBoolean(FocusShieldService.KEY_ACTIVE, false)
        if (!active) return

        val blocked = prefs.getStringSet(FocusShieldService.KEY_PACKAGES, emptySet()) ?: emptySet()
        val blockShorts = prefs.getBoolean(FocusShieldService.KEY_BLOCK_SHORTS, true)

        var shouldBlock = blocked.any { target -> pkg == target || pkg.contains(target) }

        // Detect YouTube Shorts or Instagram Reels even when full app isn't listed separately.
        if (!shouldBlock && blockShorts) {
            if (pkg == "com.google.android.youtube" && containsShortsNode(rootInActiveWindow)) {
                shouldBlock = true
            } else if (pkg.contains("instagram") && containsReelsNode(rootInActiveWindow)) {
                shouldBlock = true
            }
        }

        if (!shouldBlock) return

        val now = System.currentTimeMillis()
        if (now - lastTriggerMs < 900L) return
        lastTriggerMs = now

        performGlobalAction(GLOBAL_ACTION_HOME)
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

    override fun onInterrupt() {}
}
