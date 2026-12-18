import 'package:flutter/material.dart';

import '../engine/risk_engine.dart';
import '../theme/app_colors.dart';

class RiskBadge extends StatelessWidget {
  const RiskBadge({
    super.key,
    required this.tier,
    required this.tr,
    this.compact = false,
  });

  final Tier tier;
  final String Function(String, String, String) tr;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon, String label) = switch (tier) {
      Tier.red => (
          AppColors.red,
          AppColors.redBg,
          Icons.emergency_outlined,
          tr('RED • URGENT', 'लाल • आपातकालीन', 'लाल • तात्काळ'),
        ),
      Tier.yellow => (
          AppColors.yellow,
          AppColors.yellowBg,
          Icons.warning_amber_rounded,
          tr('YELLOW • ASSESS', 'पीला • जाँच आवश्यक', 'पिवळा • तपासणी'),
        ),
      Tier.green => (
          AppColors.green,
          AppColors.greenBg,
          Icons.check_circle_outline,
          tr('GREEN • ROUTINE', 'हरा • नियमित', 'हिरवा • नियमित'),
        ),
      Tier.unknown => (
          AppColors.secondaryText,
          AppColors.lavender,
          Icons.help_outline,
          tr('UNKNOWN • CLARIFY', 'अस्पष्ट • जानकारी दें', 'अस्पष्ट • माहिती द्या'),
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 8,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 18, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: compact ? 11 : 13,
            ),
          ),
        ],
      ),
    );
  }
}

class OfflineIndicator extends StatelessWidget {
  const OfflineIndicator({super.key, required this.tr});

  final String Function(String, String, String) tr;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.greenBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.green.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined,
                size: 14, color: AppColors.green),
            const SizedBox(width: 5),
            Text(
              tr('Offline Ready', 'ऑफ़लाइन तैयार', 'ऑफलाइन तयार'),
              style: const TextStyle(
                color: AppColors.green,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class LogicMetricRow extends StatelessWidget {
  const LogicMetricRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 160,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.primaryText,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
}

class NeutralQuickExitScreen extends StatelessWidget {
  const NeutralQuickExitScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: Color(0xFFF6F6F8),
        body: Center(
          child: Text(
            'Welcome',
            style: TextStyle(color: Color(0xFF766B82), fontSize: 22),
          ),
        ),
      );
}
