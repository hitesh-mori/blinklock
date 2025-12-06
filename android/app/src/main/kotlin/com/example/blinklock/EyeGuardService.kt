package com.example.blinklock

import android.Manifest
import android.annotation.SuppressLint
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.net.Uri
import android.os.*
import android.util.Log
import android.util.Size
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleService
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetector
import com.google.mlkit.vision.face.FaceDetectorOptions
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import android.app.admin.DevicePolicyManager
import android.media.RingtoneManager
import android.media.Ringtone
import android.media.MediaPlayer
import org.json.JSONArray
import org.json.JSONObject

class EyeGuardService : LifecycleService() {
    
    companion object {
        const val CHANNEL_ID = "BlinkLockChannel"
        const val NOTIFICATION_ID = 1
        const val ACTION_STOP = "com.example.blinklock.STOP"
        const val TAG = "EyeGuardService"
        
        var isRunning = false
        var thresholdSeconds = 5
        var currentMode = "sleep_lock"
        var customAlarmUri: String? = null
        var customRules: List<Map<String, Any?>> = emptyList()
        
        // Event callbacks
        var onStatusUpdate: ((String, Boolean, Boolean) -> Unit)? = null
        var onRuleTriggered: ((String, String) -> Unit)? = null // ruleId, action
        var onInteractionDetected: (() -> Unit)? = null
        var onServiceStopped: (() -> Unit)? = null
    }
    
    private var cameraProvider: ProcessCameraProvider? = null
    private var imageAnalyzer: ImageAnalysis? = null
    private var faceDetector: FaceDetector? = null
    private lateinit var cameraExecutor: ExecutorService
    
    private var eyesClosed = false
    private var faceDetected = false
    private var noFaceDetectedTime: Long = 0
    private var eyesClosedStartTime: Long = 0
    private var ringtone: Ringtone? = null
    private var mediaPlayer: MediaPlayer? = null
    
    private val handler = Handler(Looper.getMainLooper())
    private var checkRunnable: Runnable? = null
    
    // Widget update timer
    private var widgetUpdateRunnable: Runnable? = null

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "Service onCreate")
        cameraExecutor = Executors.newSingleThreadExecutor()
        createNotificationChannel()
        initFaceDetector()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        super.onStartCommand(intent, flags, startId)
        
        when (intent?.action) {
            ACTION_STOP -> {
                stopAlarm()
                onServiceStopped?.invoke()
                stopSelf()
                return START_NOT_STICKY
            }
        }
        
        thresholdSeconds = intent?.getIntExtra("threshold", 5) ?: 5
        currentMode = intent?.getStringExtra("mode") ?: "sleep_lock"
        customAlarmUri = intent?.getStringExtra("alarmUri")
        
        // Parse custom rules
        val rulesJson = intent?.getStringExtra("rules")
        if (rulesJson != null) {
            try {
                val jsonArray = JSONArray(rulesJson)
                val rulesList = mutableListOf<Map<String, Any?>>()
                for (i in 0 until jsonArray.length()) {
                    val obj = jsonArray.getJSONObject(i)
                    rulesList.add(mapOf(
                        "id" to obj.getString("id"),
                        "name" to obj.getString("name"),
                        "trigger" to obj.getString("trigger"),
                        "triggers" to if (!obj.isNull("triggers")) {
                            val arr = obj.getJSONArray("triggers")
                            val list = mutableListOf<String>()
                            for (j in 0 until arr.length()) list.add(arr.getString(j))
                            list
                        } else listOf(obj.getString("trigger")),
                        "action" to obj.getString("action"),
                        "thresholdSeconds" to obj.getInt("thresholdSeconds"),
                        "isEnabled" to obj.getBoolean("isEnabled"),
                        "alarmUri" to if (!obj.isNull("alarmUri")) obj.getString("alarmUri") else null,
                        "alarmTitle" to if (!obj.isNull("alarmTitle")) obj.getString("alarmTitle") else null
                    ) as Map<String, Any?>)
                }
                customRules = rulesList
                Log.d(TAG, "Loaded ${customRules.size} custom rules: $customRules")
            } catch (e: Exception) {
                Log.e(TAG, "Failed to parse rules: $rulesJson", e)
            }
        } else {
            Log.d(TAG, "No rules provided in intent")
        }
        
        Log.d(TAG, "Service starting - Mode: $currentMode, Threshold: ${thresholdSeconds}s")
        
        startForeground(NOTIFICATION_ID, createNotification("Starting..."))
        isRunning = true
        startCamera()
        startGeneralMonitoring()
        startWidgetUpdates()
        
        return START_STICKY
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "Service onDestroy")
        isRunning = false
        stopAlarm()
        stopCamera()
        cameraExecutor.shutdown()
        faceDetector?.close()
        checkRunnable?.let { handler.removeCallbacks(it) }
        generalCheckRunnable?.let { handler.removeCallbacks(it) }
        widgetUpdateRunnable?.let { handler.removeCallbacks(it) }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "BlinkLock Eye Guard",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shows when BlinkLock is monitoring your eyes"
                setShowBadge(false)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(status: String): Notification {
        val openIntent = packageManager.getLaunchIntentForPackage(packageName)
        val openPendingIntent = PendingIntent.getActivity(
            this, 0, openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        val stopIntent = Intent(this, EyeGuardService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPendingIntent = PendingIntent.getService(
            this, 1, stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        val modeText = when (currentMode) {
            "study_mode" -> "Study Mode"
            "custom_rules" -> "Custom Rules"
            else -> "Sleep Lock"
        }
        
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("BlinkLock - $modeText")
            .setContentText(status)
            .setSmallIcon(android.R.drawable.ic_menu_view)
            .setOngoing(true)
            .setContentIntent(openPendingIntent)
            .addAction(android.R.drawable.ic_media_pause, "Stop", stopPendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setSilent(true)
            .build()
    }
    
    private fun updateNotification(status: String) {
        val notification = createNotification(status)
        val manager = getSystemService(NotificationManager::class.java)
        manager.notify(NOTIFICATION_ID, notification)
    }

    private fun initFaceDetector() {
        val options = FaceDetectorOptions.Builder()
            .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
            .setClassificationMode(FaceDetectorOptions.CLASSIFICATION_MODE_ALL)
            .setMinFaceSize(0.15f)
            .build()
        faceDetector = FaceDetection.getClient(options)
    }

    private fun startCamera() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) 
            != PackageManager.PERMISSION_GRANTED) {
            Log.e(TAG, "Camera permission not granted")
            updateNotification("BlinkLock is monitoring")
            return
        }
        
        val cameraProviderFuture = ProcessCameraProvider.getInstance(this)
        
        cameraProviderFuture.addListener({
            try {
                cameraProvider = cameraProviderFuture.get()
                bindCameraUseCases()
            } catch (e: Exception) {
                Log.e(TAG, "Camera initialization failed", e)
                updateNotification("BlinkLock is monitoring")
            }
        }, ContextCompat.getMainExecutor(this))
    }

    @SuppressLint("UnsafeOptInUsageError")
    private fun bindCameraUseCases() {
        val cameraProvider = cameraProvider ?: return
        
        val cameraSelector = CameraSelector.Builder()
            .requireLensFacing(CameraSelector.LENS_FACING_FRONT)
            .build()
        
        imageAnalyzer = ImageAnalysis.Builder()
            .setTargetResolution(Size(640, 480))
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
            .build()
            .also { analysis ->
                analysis.setAnalyzer(cameraExecutor) { imageProxy ->
                    processImage(imageProxy)
                }
            }
        
        try {
            cameraProvider.unbindAll()
            cameraProvider.bindToLifecycle(this, cameraSelector, imageAnalyzer)
            Log.d(TAG, "Camera bound successfully")
            updateNotification("BlinkLock is monitoring")
        } catch (e: Exception) {
            Log.e(TAG, "Camera binding failed", e)
            updateNotification("BlinkLock is monitoring")
        }
    }

    private fun stopCamera() {
        cameraProvider?.unbindAll()
    }

    @androidx.camera.core.ExperimentalGetImage
    private fun processImage(imageProxy: ImageProxy) {
        val mediaImage = imageProxy.image
        if (mediaImage == null) {
            imageProxy.close()
            return
        }
        
        val image = InputImage.fromMediaImage(mediaImage, imageProxy.imageInfo.rotationDegrees)
        
        faceDetector?.process(image)
            ?.addOnSuccessListener { faces ->
                if (faces.isNotEmpty()) {
                    if (!faceDetected) {
                        stopAlarm()
                        triggeredRules.clear()
                    }
                    faceDetected = true
                    noFaceDetectedTime = 0
                    noFaceCheckRunnable?.let { handler.removeCallbacks(it) }
                    
                    val face = faces[0]
                    val leftEyeOpen = face.leftEyeOpenProbability ?: 1f
                    val rightEyeOpen = face.rightEyeOpenProbability ?: 1f
                    val avgOpen = (leftEyeOpen + rightEyeOpen) / 2
                    
                    val areEyesClosed = avgOpen < 0.3f
                    
                    if (areEyesClosed && !eyesClosed) {
                        eyesClosed = true
                        eyesClosedStartTime = System.currentTimeMillis()
                        startEyesClosedCheck()
                        // Don't update notification constantly
                    } else if (!areEyesClosed && eyesClosed) {
                        eyesClosed = false
                        checkRunnable?.let { handler.removeCallbacks(it) }
                        stopAlarm()
                        triggeredRules.clear() // Reset rules
                        // Don't update notification constantly
                    }
                    
                    onStatusUpdate?.invoke(
                        if (areEyesClosed) "Eyes closed" else "Eyes open",
                        true,
                        areEyesClosed
                    )
                } else {
                    // No face detected
                    if (faceDetected) {
                        faceDetected = false
                        stopAlarm() // Stop any existing alarm (e.g. from eyes closed)
                        triggeredRules.clear()
                        noFaceDetectedTime = System.currentTimeMillis()
                        startNoFaceCheck()
                    } else if (noFaceCheckRunnable == null) {
                        if (noFaceDetectedTime == 0L) noFaceDetectedTime = System.currentTimeMillis()
                        startNoFaceCheck()
                    }
                    eyesClosed = false
                    checkRunnable?.let { handler.removeCallbacks(it) }
                    // Don't spam notification with "No face detected"
                    onStatusUpdate?.invoke("No face detected", false, false)
                }
            }
            ?.addOnCompleteListener {
                imageProxy.close()
            }
    }

    private fun startEyesClosedCheck() {
        checkRunnable?.let { handler.removeCallbacks(it) }
        
        checkRunnable = object : Runnable {
            override fun run() {
                if (eyesClosed && isRunning) {
                    val closedDuration = (System.currentTimeMillis() - eyesClosedStartTime) / 1000
                    updateNotification("Eyes closed: ${closedDuration}s / ${thresholdSeconds}s")
                    
                    // Check custom rules first
                    checkRules("eyes_closed", closedDuration.toInt())
                    
                    // Then check main mode
                    if (currentMode != "custom_rules" && closedDuration >= thresholdSeconds) {
                        triggerAction()
                    } else {
                        handler.postDelayed(this, 500)
                    }
                }
            }
        }
        handler.postDelayed(checkRunnable!!, 500)
    }

    private var noFaceCheckRunnable: Runnable? = null

    private fun startNoFaceCheck() {
        noFaceCheckRunnable?.let { handler.removeCallbacks(it) }
        
        noFaceCheckRunnable = object : Runnable {
            override fun run() {
                if (!faceDetected && isRunning) {
                    val noFaceDuration = (System.currentTimeMillis() - noFaceDetectedTime) / 1000
                    checkRules("no_face", noFaceDuration.toInt())
                    handler.postDelayed(this, 500)
                }
            }
        }
        handler.postDelayed(noFaceCheckRunnable!!, 500)
    }

    private var generalCheckRunnable: Runnable? = null

    private var lastProcessedInteractionTime: Long = 0

    private fun startGeneralMonitoring() {
        generalCheckRunnable?.let { handler.removeCallbacks(it) }
        
        generalCheckRunnable = object : Runnable {
            override fun run() {
                if (isRunning) {
                    // Check for new interaction to revoke actions
                    if (LastInteraction.timestamp > lastProcessedInteractionTime) {
                        Log.d(TAG, "New interaction detected, stopping alarm")
                        lastProcessedInteractionTime = LastInteraction.timestamp
                        stopAlarm()
                        triggeredRules.clear()
                        onInteractionDetected?.invoke()
                    }

                    if (currentMode == "custom_rules") {
                        val idleDuration = (System.currentTimeMillis() - LastInteraction.timestamp) / 1000
                        checkRules("no_touch", idleDuration.toInt())
                        checkRules("no_activity", idleDuration.toInt())
                    }
                }
                handler.postDelayed(this, 500)
            }
        }
        handler.postDelayed(generalCheckRunnable!!, 500)
    }

    private val triggeredRules = mutableSetOf<String>()

    private fun checkRules(trigger: String, duration: Int) {
        // Only check rules if in custom_rules mode
        if (currentMode != "custom_rules") return

        Log.d(TAG, "Checking rules for trigger: $trigger, duration: $duration")
        for (rule in customRules) {
            val isEnabled = rule["isEnabled"] as? Boolean ?: false
            val ruleTriggers = rule["triggers"] as? List<String> ?: listOf(rule["trigger"] as? String ?: "")
            val ruleThreshold = rule["thresholdSeconds"] as? Int ?: 5
            val ruleId = rule["id"] as? String ?: ""
            
            Log.d(TAG, "Evaluating rule: $ruleTriggers, enabled: $isEnabled, threshold: $ruleThreshold")
            
            if (isEnabled && ruleTriggers.contains(trigger) && duration >= ruleThreshold && !triggeredRules.contains(ruleId)) {
                val action = rule["action"] as? String ?: ""
                val ruleName = rule["name"] as? String ?: ""
                val ruleAlarmUri = rule["alarmUri"] as? String
                
                Log.d(TAG, "Rule triggered: $ruleName -> $action")
                executeRuleAction(action, ruleAlarmUri)
                onRuleTriggered?.invoke(ruleId, action)
                triggeredRules.add(ruleId)
            }
        }
    }

    private fun executeRuleAction(action: String, specificAlarmUri: String? = null) {
        when (action) {
            "lock" -> lockScreen()
            "alarm" -> playAlarm(specificAlarmUri)
            "vibrate" -> vibrateOnly()
            "notification" -> showNotificationAlert()
        }
    }

    private fun vibrateOnly() {
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator?.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 500, 200, 500), 0))
        } else {
            @Suppress("DEPRECATION")
            vibrator?.vibrate(longArrayOf(0, 500, 200, 500), 0)
        }
    }

    private fun showNotificationAlert() {
        val manager = getSystemService(NotificationManager::class.java)
        
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val alertChannel = NotificationChannel(
                "BlinkLockAlert",
                "BlinkLock Alerts",
                NotificationManager.IMPORTANCE_HIGH
            )
            alertChannel.setShowBadge(true)
            manager.createNotificationChannel(alertChannel)
        }
        
        val openIntent = packageManager.getLaunchIntentForPackage(packageName)
        val openPendingIntent = PendingIntent.getActivity(
            this, 0, openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        
        val notification = NotificationCompat.Builder(this, "BlinkLockAlert")
            .setContentTitle("BlinkLock Alert")
            .setContentText("Eyes closed detected!")
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(openPendingIntent)
            .build()
        
        manager.notify(2, notification)
    }

    private fun triggerAction() {
        Log.d(TAG, "Triggering action for mode: $currentMode")
        
        when (currentMode) {
            "sleep_lock" -> lockScreen()
            "study_mode" -> playAlarm()
        }
    }
    
    private fun lockScreen() {
        Log.d(TAG, "Locking screen")
        updateNotification("Locking screen...")
        
        val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager
        val adminComponent = ComponentName(this, BlinkLockAdmin::class.java)
        
        try {
            if (dpm?.isAdminActive(adminComponent) == true) {
                dpm.lockNow()
                eyesClosed = false
            } else {
                updateNotification("Device Admin not enabled")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to lock screen", e)
        }
    }
    
    private fun playAlarm(specificUri: String? = null) {
        Log.d(TAG, "Playing alarm")
        updateNotification("WAKE UP! Open your eyes!")
        
        // Stop any existing playback
        stopAlarm()
        
        val uriToPlay = specificUri ?: customAlarmUri
        
        // Try custom alarm URI first
        if (uriToPlay != null) {
            try {
                val uri = Uri.parse(uriToPlay)
                
                // Try MediaPlayer first for looping support
                mediaPlayer = MediaPlayer().apply {
                    setDataSource(applicationContext, uri)
                    setAudioAttributes(
                        android.media.AudioAttributes.Builder()
                            .setUsage(android.media.AudioAttributes.USAGE_ALARM)
                            .setContentType(android.media.AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build()
                    )
                    isLooping = true
                    prepare()
                    start()
                }
                Log.d(TAG, "Playing custom alarm via MediaPlayer: $uriToPlay")
            } catch (e: Exception) {
                Log.e(TAG, "MediaPlayer failed for custom alarm, trying Ringtone", e)
                // Fallback to Ringtone for custom URI
                try {
                    val uri = Uri.parse(uriToPlay)
                    ringtone = RingtoneManager.getRingtone(applicationContext, uri)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        ringtone?.isLooping = true
                    }
                    ringtone?.audioAttributes = android.media.AudioAttributes.Builder()
                        .setUsage(android.media.AudioAttributes.USAGE_ALARM)
                        .setContentType(android.media.AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                    ringtone?.play()
                    Log.d(TAG, "Playing custom alarm via Ringtone")
                } catch (e2: Exception) {
                    Log.e(TAG, "Ringtone failed for custom alarm", e2)
                    playDefaultAlarm()
                }
            }
        } else {
            playDefaultAlarm()
        }
        
        // Vibrate
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator?.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 500, 200, 500), 0))
        } else {
            @Suppress("DEPRECATION")
            vibrator?.vibrate(longArrayOf(0, 500, 200, 500), 0)
        }
    }

    private fun playDefaultAlarm() {
        try {
            val alarmUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            
            ringtone = RingtoneManager.getRingtone(applicationContext, alarmUri)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                ringtone?.isLooping = true
            }
            ringtone?.audioAttributes = android.media.AudioAttributes.Builder()
                .setUsage(android.media.AudioAttributes.USAGE_ALARM)
                .setContentType(android.media.AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            ringtone?.play()
            Log.d(TAG, "Playing default alarm")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to get ringtone", e)
        }
    }
    
    private fun stopAlarm() {
        ringtone?.stop()
        ringtone = null
        
        mediaPlayer?.stop()
        mediaPlayer?.release()
        mediaPlayer = null
        
        val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        vibrator?.cancel()
    }
    
    private fun startWidgetUpdates() {
        widgetUpdateRunnable?.let { handler.removeCallbacks(it) }
        
        widgetUpdateRunnable = object : Runnable {
            override fun run() {
                if (isRunning) {
                    try {
                        // Update widget to refresh session timer
                        BlinkLockWidget.updateWidgetFromService(this@EyeGuardService)
                        Log.d(TAG, "Widget updated from service timer")
                    } catch (e: Exception) {
                        Log.e(TAG, "Error updating widget from service", e)
                    }
                    // Update every 60 seconds (1 minute)
                    handler.postDelayed(this, 60000)
                }
            }
        }
        // Initial update immediately
        handler.post(widgetUpdateRunnable!!)
    }
}
