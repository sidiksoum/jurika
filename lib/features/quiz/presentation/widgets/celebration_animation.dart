import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class CelebrationAnimation extends StatefulWidget {
  const CelebrationAnimation({super.key, required this.isSuccess});

  final bool isSuccess;

  @override
  State<CelebrationAnimation> createState() => _CelebrationAnimationState();
}

class _CelebrationAnimationState extends State<CelebrationAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;
  late final Animation<double> _sparkleRotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _pulse = Tween<double>(begin: 0.94, end: 1.04).animate(curve);
    _sparkleRotation = Tween<double>(begin: -0.035, end: 0.035).animate(curve);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = widget.isSuccess ? AppColors.accent : Colors.white;

    return Semantics(
      label: widget.isSuccess
          ? 'Félicitations pour la réussite du quiz'
          : 'Continuez vos révisions',
      child: SizedBox(
        width: 174,
        height: 174,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 146,
              height: 146,
              decoration: BoxDecoration(
                color: widget.isSuccess
                    ? AppColors.accent.withValues(alpha: 0.16)
                    : Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
            ),
            ScaleTransition(
              scale: _pulse,
              child: Text(
                widget.isSuccess ? '🎓' : '📚',
                style: const TextStyle(fontSize: 74),
              ),
            ),
            Positioned(
              top: 10,
              right: 12,
              child: RotationTransition(
                turns: _sparkleRotation,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: accentColor,
                  size: 29,
                ),
              ),
            ),
            Positioned(
              left: 7,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.gavel_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
            ),
            const Positioned(
              right: 4,
              bottom: 17,
              child: Text('✨', style: TextStyle(fontSize: 22)),
            ),
          ],
        ),
      ),
    );
  }
}
