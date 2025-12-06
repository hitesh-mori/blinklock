package com.example.blinklock

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import android.util.Log

class TouchAccessibilityService : AccessibilityService() {
    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        
        val eventType = event.eventType
        
        // Filter out events that are likely just UI updates (like timers)
        // TYPE_WINDOW_CONTENT_CHANGED = 2048
        // TYPE_NOTIFICATION_STATE_CHANGED = 64
        // TYPE_ANNOUNCEMENT = 16384
        if (eventType == AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED ||
            eventType == AccessibilityEvent.TYPE_NOTIFICATION_STATE_CHANGED ||
            eventType == AccessibilityEvent.TYPE_ANNOUNCEMENT) {
            return
        }

        // Update on interaction
        LastInteraction.update()
    }

    override fun onInterrupt() {
        // Required method
    }
}
