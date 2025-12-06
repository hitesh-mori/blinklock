package com.example.blinklock

import android.app.admin.DevicePolicyManager
import android.content.*
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.view.accessibility.AccessibilityManager
import android.accessibilityservice.AccessibilityServiceInfo
import android.provider.Settings
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.blinklock/eye_guard"
    private val EVENT_CHANNEL = "com.blinklock/status_events"
    private val RINGTONE_REQUEST_CODE = 1001
    
    private var devicePolicyManager: DevicePolicyManager? = null
    private var adminComponent: ComponentName? = null
    private var eventSink: EventChannel.EventSink? = null
    private var pendingRingtoneResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent) {
        when (intent.action) {
            "TOGGLE_MONITORING" -> {
                flutterEngine?.dartExecutor?.binaryMessenger?.let {
                    MethodChannel(it, CHANNEL).invokeMethod("toggleMonitoring", null)
                }
            }
            "com.example.blinklock.START_MONITORING" -> {
                // Widget wants to start monitoring - tell Flutter
                flutterEngine?.dartExecutor?.binaryMessenger?.let {
                    MethodChannel(it, CHANNEL).invokeMethod("startMonitoring", null)
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        devicePolicyManager = getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
        adminComponent = ComponentName(this, BlinkLockAdmin::class.java)
        
        // Set up status callback from service
        EyeGuardService.onStatusUpdate = { status, faceDetected, eyesClosed ->
            runOnUiThread {
                eventSink?.success(mapOf(
                    "type" to "status",
                    "status" to status,
                    "faceDetected" to faceDetected,
                    "eyesClosed" to eyesClosed
                ))
            }
        }
        
        // Set up rule triggered callback
        EyeGuardService.onRuleTriggered = { ruleId, action ->
            runOnUiThread {
                eventSink?.success(mapOf(
                    "type" to "rule_triggered",
                    "ruleId" to ruleId,
                    "action" to action
                ))
            }
        }

        // Set up interaction callback
        EyeGuardService.onInteractionDetected = {
            runOnUiThread {
                eventSink?.success(mapOf(
                    "type" to "interaction",
                    "status" to "Screen Touched / Activity"
                ))
            }
        }
        
        // Set up service stopped callback
        EyeGuardService.onServiceStopped = {
            runOnUiThread {
                eventSink?.success(mapOf(
                    "type" to "stopped"
                ))
            }
        }
        
        // Event channel for real-time status updates
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }
                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
        
        // Method channel for commands
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startBackgroundService" -> {
                    val threshold = call.argument<Int>("threshold") ?: 5
                    val mode = call.argument<String>("mode") ?: "sleep_lock"
                    val alarmUri = call.argument<String>("alarmUri")
                    val rules = call.argument<String>("rules")
                    startBackgroundService(threshold, mode, alarmUri, rules)
                    result.success(true)
                }
                "stopBackgroundService" -> {
                    stopBackgroundService()
                    result.success(true)
                }
                "isServiceRunning" -> {
                    result.success(EyeGuardService.isRunning)
                }
                "requestDeviceAdmin" -> {
                    requestDeviceAdmin()
                    result.success(true)
                }
                "revokeDeviceAdmin" -> {
                    revokeDeviceAdmin()
                    result.success(true)
                }
                "lockScreen" -> {
                    val success = lockScreen()
                    result.success(success)
                }
                "isDeviceAdminActive" -> {
                    result.success(isDeviceAdminActive())
                }
                "pickRingtone" -> {
                    pendingRingtoneResult = result
                    pickRingtone()
                }
                "getSystemRingtones" -> {
                    result.success(getSystemRingtones())
                }
                "isAccessibilityEnabled" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "openAccessibilitySettings" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    startActivity(intent)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
    
    private fun startBackgroundService(threshold: Int, mode: String, alarmUri: String?, rules: String?) {
        val intent = Intent(this, EyeGuardService::class.java).apply {
            putExtra("threshold", threshold)
            putExtra("mode", mode)
            alarmUri?.let { putExtra("alarmUri", it) }
            rules?.let { putExtra("rules", it) }
        }
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }
    
    private fun stopBackgroundService() {
        val intent = Intent(this, EyeGuardService::class.java).apply {
            action = EyeGuardService.ACTION_STOP
        }
        startService(intent)
    }
    
    private fun isDeviceAdminActive(): Boolean {
        return try {
            adminComponent?.let { devicePolicyManager?.isAdminActive(it) } ?: false
        } catch (e: Exception) {
            false
        }
    }
    
    private fun requestDeviceAdmin() {
        try {
            val intent = Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
                putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, adminComponent)
                putExtra(DevicePolicyManager.EXTRA_ADD_EXPLANATION, 
                    "BlinkLock needs Device Admin to lock your screen when you fall asleep.")
            }
            startActivity(intent)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    private fun revokeDeviceAdmin() {
        try {
            devicePolicyManager?.removeActiveAdmin(adminComponent!!)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    private fun lockScreen(): Boolean {
        return try {
            if (isDeviceAdminActive()) {
                devicePolicyManager?.lockNow()
                true
            } else {
                false
            }
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
    
    private fun pickRingtone() {
        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
            putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
            putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, "Select Alarm Sound")
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
        }
        startActivityForResult(intent, RINGTONE_REQUEST_CODE)
    }
    
    private fun getSystemRingtones(): List<Map<String, String>> {
        val ringtones = mutableListOf<Map<String, String>>()
        
        val manager = RingtoneManager(this)
        manager.setType(RingtoneManager.TYPE_ALARM)
        
        val cursor = manager.cursor
        while (cursor.moveToNext()) {
            val title = cursor.getString(RingtoneManager.TITLE_COLUMN_INDEX)
            val uri = manager.getRingtoneUri(cursor.position).toString()
            ringtones.add(mapOf("title" to title, "uri" to uri))
        }
        
        return ringtones
    }
    
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        
        if (requestCode == RINGTONE_REQUEST_CODE) {
            val uri = data?.getParcelableExtra<Uri>(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
            if (uri != null) {
                val title = RingtoneManager.getRingtone(this, uri)?.getTitle(this) ?: "Unknown"
                pendingRingtoneResult?.success(mapOf(
                    "uri" to uri.toString(),
                    "title" to title
                ))
            } else {
                pendingRingtoneResult?.success(null)
            }
            pendingRingtoneResult = null
        }
    }
    private fun isAccessibilityServiceEnabled(): Boolean {
        val am = getSystemService(Context.ACCESSIBILITY_SERVICE) as AccessibilityManager
        val enabledServices = am.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
        for (service in enabledServices) {
            if (service.id.contains(packageName) && service.id.contains("TouchAccessibilityService")) {
                return true
            }
        }
        return false
    }
}
