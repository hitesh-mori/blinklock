import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:flutter/services.dart';

/// Service that handles real camera-based eye detection
class EyeDetectionService extends ChangeNotifier {
  CameraController? _cameraController;
  FaceDetector? _faceDetector;

  bool _isInitialized = false;
  bool _isDetecting = false;
  bool _isMonitoring = false;
  bool _eyesClosed = false;
  DateTime? _eyesClosedSince;

  // Settings
  int _eyesClosedThresholdSeconds = 5;
  double _eyeOpenThreshold = 0.3; // Below this = eyes closed

  // Callbacks
  Function(int secondsClosed)? onEyesClosed;
  Function()? onTriggerAction;

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isMonitoring => _isMonitoring;
  bool get eyesClosed => _eyesClosed;
  CameraController? get cameraController => _cameraController;

  /// Initialize camera and face detector
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Get front camera
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      // Initialize camera
      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await _cameraController!.initialize();

      // Initialize face detector with eye detection
      _faceDetector = FaceDetector(
        options: FaceDetectorOptions(
          enableClassification: true, // For eye open probability
          performanceMode: FaceDetectorMode.fast,
          minFaceSize: 0.15,
        ),
      );

      _isInitialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('EyeDetectionService: Failed to initialize: $e');
      return false;
    }
  }

  /// Start monitoring for closed eyes
  Future<void> startMonitoring({
    int thresholdSeconds = 5,
    Function(int)? onEyesClosed,
    Function()? onTrigger,
  }) async {
    if (!_isInitialized || _isMonitoring) return;

    _eyesClosedThresholdSeconds = thresholdSeconds;
    this.onEyesClosed = onEyesClosed;
    onTriggerAction = onTrigger;

    _isMonitoring = true;
    notifyListeners();

    // Start processing camera frames
    await _cameraController?.startImageStream(_processImage);
  }

  /// Stop monitoring
  Future<void> stopMonitoring() async {
    if (!_isMonitoring) return;

    await _cameraController?.stopImageStream();
    _isMonitoring = false;
    _eyesClosed = false;
    _eyesClosedSince = null;
    notifyListeners();
  }

  /// Process camera image for face detection
  void _processImage(CameraImage image) async {
    if (_isDetecting) return;
    _isDetecting = true;

    try {
      // Convert camera image to InputImage
      final inputImage = _convertCameraImage(image);
      if (inputImage == null) {
        _isDetecting = false;
        return;
      }

      // Detect faces
      final faces = await _faceDetector?.processImage(inputImage);

      if (faces != null && faces.isNotEmpty) {
        final face = faces.first;

        // Check eye open probability
        final leftEyeOpen = face.leftEyeOpenProbability ?? 1.0;
        final rightEyeOpen = face.rightEyeOpenProbability ?? 1.0;
        final avgEyeOpen = (leftEyeOpen + rightEyeOpen) / 2;

        final areEyesClosed = avgEyeOpen < _eyeOpenThreshold;

        if (areEyesClosed) {
          if (!_eyesClosed) {
            _eyesClosed = true;
            _eyesClosedSince = DateTime.now();
            notifyListeners();
          }

          // Check duration
          final closedDuration = DateTime.now().difference(_eyesClosedSince!);
          final secondsClosed = closedDuration.inSeconds;

          onEyesClosed?.call(secondsClosed);

          if (secondsClosed >= _eyesClosedThresholdSeconds) {
            onTriggerAction?.call();
          }
        } else {
          if (_eyesClosed) {
            _eyesClosed = false;
            _eyesClosedSince = null;
            notifyListeners();
          }
        }
      }
    } catch (e) {
      debugPrint('EyeDetectionService: Detection error: $e');
    }

    _isDetecting = false;
  }

  /// Convert CameraImage to InputImage for ML Kit
  InputImage? _convertCameraImage(CameraImage image) {
    try {
      final camera = _cameraController!.description;

      final imageRotation = InputImageRotationValue.fromRawValue(
        camera.sensorOrientation,
      );

      if (imageRotation == null) return null;

      final inputImageFormat = InputImageFormatValue.fromRawValue(
        image.format.raw,
      );

      if (inputImageFormat == null) return null;

      final plane = image.planes.first;

      return InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: imageRotation,
          format: inputImageFormat,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
    } catch (e) {
      debugPrint('Error converting image: $e');
      return null;
    }
  }

  /// Lock the screen (requires device admin on Android)
  Future<void> lockScreen() async {
    const channel = MethodChannel('com.blinklock/eye_guard');
    try {
      await channel.invokeMethod('lockScreen');
    } catch (e) {
      debugPrint('Failed to lock screen: $e');
    }
  }

  /// Set detection threshold
  void setThreshold(int seconds) {
    _eyesClosedThresholdSeconds = seconds;
  }

  /// Set eye open sensitivity
  void setSensitivity(double threshold) {
    _eyeOpenThreshold = threshold.clamp(0.1, 0.5);
  }

  @override
  void dispose() {
    stopMonitoring();
    _cameraController?.dispose();
    _faceDetector?.close();
    super.dispose();
  }
}
