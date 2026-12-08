import 'package:jurika/core/constants/app_colors.dart';
import 'package:jurika/features/shared/presentation/widgets/animated_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 8500), widget.onFinished);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.primary,
      ),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const Text(
                  'Jurika',
                  style: TextStyle(
                    fontSize: 38, // Scaled up from 34
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Apprends. Comprends. Réussis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 36),
                const AnimatedLogo(size: 220),
                const Spacer(),

                Container(
                  color: Colors.white.withValues(alpha: 0.08),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: const HorizontalTicker(
                    text: '★ APPRENDS ★ COMPRENDS ★ RÉUSSIS ★',
                  ),
                ),
                const SizedBox(height: 18),
                const SizedBox(
                  width: 150,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.white24,
                    color: AppColors.accent,
                    minHeight: 5,
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom horizontal scrolling text ticker widget
class HorizontalTicker extends StatefulWidget {
  const HorizontalTicker({super.key, required this.text});
  final String text;

  @override
  State<HorizontalTicker> createState() => _HorizontalTickerState();
}

class _HorizontalTickerState extends State<HorizontalTicker> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScrolling());
  }

  void _startScrolling() async {
    if (!mounted || !_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) {
      Future.delayed(const Duration(milliseconds: 100), _startScrolling);
      return;
    }

    // Slow scroll to the end
    await _scrollController.animateTo(
      maxScroll,
      duration: const Duration(seconds: 22),
      curve: Curves.linear,
    );

    // Jump back to the start and loop
    if (mounted) {
      _scrollController.jumpTo(0.0);
      _startScrolling();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(right: 40),
            child: Text(
              widget.text,
              style: const TextStyle(
                fontSize: 16, // Scaled up from 14
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
