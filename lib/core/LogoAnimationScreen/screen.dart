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
  late final VideoPlayerController _controller;

  Timer? _safetyTimer;

  bool _isNavigated = false;
  bool _isVideoReady = false;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.asset(LogoConstant.logoConstant.logo);

    _controller.addListener(_videoListener);

    _initVideoPlayer();

    _safetyTimer = Timer(
      const Duration(milliseconds: 5000),
      _navigateToNextScreen,
    );
  }

  Future<void> _initVideoPlayer() async {
    try {
      await _controller.initialize();

      if (!mounted || _isNavigated) return;

      await _controller.setVolume(0.0);

      if (!mounted || _isNavigated) return;

      await _controller.setLooping(false);

      if (!mounted || _isNavigated) return;

      setState(() {
        _isVideoReady = true;
      });

      await _controller.play();
    } catch (e) {
      debugPrint('Video Player initialization error: $e');

      if (mounted) {
        _navigateToNextScreen();
      }
    }
  }

  void _videoListener() {
    if (_isNavigated || !mounted) return;

    final value = _controller.value;

    if (value.isInitialized &&
        value.duration > Duration.zero &&
        value.position >= value.duration) {
      _navigateToNextScreen();
    }

    if (value.hasError) {
      debugPrint('Video Player error: ${value.errorDescription}');
      _navigateToNextScreen();
    }
  }

  void _navigateToNextScreen() {
    if (_isNavigated || !mounted) return;

    _isNavigated = true;

    _safetyTimer?.cancel();

    final authState = context.read<AuthCubit>().state;

    final Widget targetPage = authState is AuthAuthenticatedState
        ? const DashboardPage()
        : const OnboardingPage();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) {
          return targetPage;
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _safetyTimer?.cancel();

    _controller.removeListener(_videoListener);

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: Center(
        child: _isVideoReady
            ? SizedBox(
                width: 160,
                height: 160,
                child: ClipOval(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: VideoPlayer(_controller),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}