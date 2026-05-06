import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:usage_stats/usage_stats.dart';
import '../../core/constants/app_constants.dart';
import 'chat_bubble.dart';

class AnimatedSequenceOverlay extends StatefulWidget {
  const AnimatedSequenceOverlay({super.key});

  @override
  State<AnimatedSequenceOverlay> createState() => _AnimatedSequenceOverlayState();
}

class _AnimatedSequenceOverlayState extends State<AnimatedSequenceOverlay> with TickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isLoaded = false;
  
  double _scale = 1.0;
  double _baseScale = 1.0;

  // Tracker State Variables
  Timer? _trackingTimer;
  String? _currentPackage;
  DateTime? _appStartTime;
  
  // UI State Variables
  String? _currentMessage; 
  Color _messageColor = Colors.black87;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: AppConstants.sequenceDuration,
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheAllImages();
    });

    _initUsageTracking();
  }

  Future<void> _initUsageTracking() async {
    // 1. Ask the user for permission to track apps
    bool? isGranted = await UsageStats.checkUsagePermission();
    if (isGranted != true) {
      await UsageStats.grantUsagePermission();
    }

    // 2. Start checking the foreground app every second
    _trackingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _checkForegroundApp();
    });
  }

  Future<void> _checkForegroundApp() async {
    DateTime endDate = DateTime.now();
    // Look at the last 1 minute of events to find what just opened
    DateTime startDate = endDate.subtract(const Duration(minutes: 1)); 

    try {
      List<EventUsageInfo> events = await UsageStats.queryEvents(startDate, endDate);
      
      EventUsageInfo? latestEvent;
      // Find the most recent 'ACTIVITY_RESUMED' event (Event Type 1)
      for (var event in events) {
        if (event.eventType == '1') {
          if (latestEvent == null || int.parse(event.timeStamp!) > int.parse(latestEvent.timeStamp!)) {
            latestEvent = event;
          }
        }
      }

      if (latestEvent != null && latestEvent.packageName != null) {
        String pkg = latestEvent.packageName!;

        // Ignore the phone's home screen and YOUR app's package name
        // IMPORTANT: Replace 'com.example.your_app' with your actual package name!
        if (pkg.contains('launcher') || pkg.contains('nexuslauncher') || pkg == 'com.example.your_app') {
          if (mounted && _currentMessage != null) {
            setState(() => _currentMessage = null);
          }
          return;
        }

        // If the user opened a NEW app, reset the timer
        if (_currentPackage != pkg) {
          _currentPackage = pkg;
          _appStartTime = DateTime.now(); 
        }

        // Calculate how long they have been using it
        if (_appStartTime != null) {
          Duration usage = DateTime.now().difference(_appStartTime!);
          int minutes = usage.inMinutes;
          int seconds = usage.inSeconds % 60;

          String friendlyName = _getFriendlyAppName(pkg);
          
          if (mounted) {
            setState(() {
              // Update the ticking timer text
              _currentMessage = "Using $friendlyName\n${minutes}m ${seconds}s";
              
              // If over 2 minutes, turn text red!
              _messageColor = minutes >= 2 ? Colors.red : Colors.black87;
            });
          }
        }
      }
    } catch (e) {
      log("Error fetching usage stats: $e");
    }
  }

  // Helper method to turn ugly package names into clean app names
  String _getFriendlyAppName(String package) {
    if (package.contains('youtube')) return 'YouTube';
    if (package.contains('instagram')) return 'Instagram';
    if (package.contains('twitter') || package.contains('x')) return 'X';
    if (package.contains('whatsapp')) return 'WhatsApp';
    if (package.contains('facebook')) return 'Facebook';
    
    // Fallback: Just grab the last word of the package name and capitalize it
    List<String> parts = package.split('.');
    String rawName = parts.isNotEmpty ? parts.last : package;
    return rawName[0].toUpperCase() + rawName.substring(1);
  }

  // ... (Keep your _precacheAllImages method exactly as it was)
  Future<void> _precacheAllImages() async {
    try {
      List<Future> futures = [];
      for (int i = 1; i <= AppConstants.sequenceTotalFrames; i++) {
        String path = '${AppConstants.sequenceAssetPrefix}${i.toString().padLeft(4, '0')}${AppConstants.sequenceAssetExtension}';
        futures.add(precacheImage(AssetImage(path), context));
      }
      await Future.wait(futures);
      if (mounted) {
        setState(() => _isLoaded = true);
      }
    } catch (e, stack) {
      log('Error precaching images', error: e, stackTrace: stack);
    }
  }

  @override
  void dispose() {
    _trackingTimer?.cancel(); // Always clean up the timer!
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: GestureDetector(
          onScaleStart: (details) => _baseScale = _scale,
          onScaleUpdate: (details) {
            setState(() {
              _scale = (_baseScale * details.scale).clamp(AppConstants.minScale, AppConstants.maxScale);
            });
          },
          child: Transform.scale(
            scale: _scale,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _currentMessage != null
                        ? Column(
                            key: const ValueKey('visible_bubble'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Pass the dynamic color to the ChatBubble!
                              Transform.translate(
  offset: const Offset(0, 25), // Adjust this number (25, 30, 40) to push the bubble down!
  child: ChatBubble(message: _currentMessage!, textColor: _messageColor),
),
                            ],
                          )
                        : const SizedBox(key: ValueKey('hidden_bubble'), height: 60),
                  ),

                  // The Cat Animation
                  SizedBox(
                    width: AppConstants.defaultCharacterSize,
                    height: AppConstants.defaultCharacterSize,
                    child: !_isLoaded 
                        ? const SizedBox.shrink() 
                        : AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              try {
                                int frameIndex = (_animationController.value * (AppConstants.sequenceTotalFrames - 1)).round();
                                String framePath = '${AppConstants.sequenceAssetPrefix}${(frameIndex + 1).toString().padLeft(4, '0')}${AppConstants.sequenceAssetExtension}';

                                return Image.asset(
                                  framePath,
                                  width: AppConstants.defaultCharacterSize,
                                  height: AppConstants.defaultCharacterSize,
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.high,
                                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                                );
                              } catch (e) {
                                return const SizedBox.shrink();
                              }
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}