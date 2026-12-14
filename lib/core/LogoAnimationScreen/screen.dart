import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';

import '../../features/authentication/presentation/cubit/auth_cubit.dart';
import '../../features/authentication/presentation/cubit/auth_state.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../constants/logo_constant.dart';
import '../theme/app_colors.dart';

class ThisScreen extends StatefulWidget {
  const ThisScreen({super.key});

  @override
  State<ThisScreen> createState() => _ThisScreenState();
}

class _ThisScreenState extends State<ThisScreen> {
  late VideoPlayerController _controller;
  bool _isNavigated = false;
  Timer? _safetyTimer;

  @override
  void initState() {
    super.initState();
    _initVideoPlayer();

    // Safety fallback timer: max 3.5 seconds to ensure seamless navigation
    _safetyTimer = Timer(const Duration(milliseconds: 3500), () {
      _navigateToNextScreen();
    });
  }

  Future<void> _initVideoPlayer() async {
    _controller = VideoPlayerController.asset(LogoConstant.logoConstant.logo);

    try {
      await _controller.initialize();
      if (!mounted) return;

      setState(() {});
      await _controller.setVolume(0.0);
      await _controller.setLooping(false);
      await _controller.play();

      _controller.addListener(() {
        if (!mounted) return;
        if (_controller.value.isInitialized &&
            _controller.value.position >= _controller.value.duration) {
          _navigateToNextScreen();
        }
      });
    } catch (e) {
      debugPrint('Video Player initialization error: $e');
      // On video load error, proceed automatically via safety timer
    }
  }

  void _navigateToNextScreen() {
    if (_isNavigated || !mounted) return;
    _isNavigated = true;
    _safetyTimer?.cancel();

    final authState = context.read<AuthCubit>().state;
    Widget targetPage = const OnboardingPage();
    if (authState is AuthAuthenticatedState) {
      targetPage = const DashboardPage();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) => targetPage,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _safetyTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = context.backgroundColor;
    final primaryTextColor = context.textPrimaryColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF016DFC),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 56,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'بصيرة • Bassera AI',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF016DFC)),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

typedef LogoAnimationScreen = ThisScreen;
