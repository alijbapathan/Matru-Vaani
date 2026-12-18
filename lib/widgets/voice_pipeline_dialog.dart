import 'dart:async';

import 'package:flutter/material.dart';

import '../services/asr_service.dart';
import '../theme/app_colors.dart';

/// Shows an honest, interactive voice-to-transcript pipeline demonstration.
/// Clearly labels that Whisper C++ weights are not bundled in this build and
/// uses pre-scripted sample transcripts fed into the LIVE symptom extractor
/// and deterministic rule engine.
Future<SampleVoiceScenario?> showVoicePipelineDialog(
  BuildContext context, {
  required String Function(String, String, String) tr,
}) =>
    showDialog<SampleVoiceScenario>(
      context: context,
      builder: (_) => _VoicePipelineDialog(tr: tr),
    );

class _VoicePipelineDialog extends StatefulWidget {
  const _VoicePipelineDialog({required this.tr});

  final String Function(String, String, String) tr;

  @override
  State<_VoicePipelineDialog> createState() => _VoicePipelineDialogState();
}

class _VoicePipelineDialogState extends State<_VoicePipelineDialog> {
  SampleVoiceScenario? _selected;
  int _stage = 0; // 0 = idle, 1 = listening wave, 2 = transcript ready
  Timer? _timer;
  int _tick = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _runSample(SampleVoiceScenario scenario) {
    _timer?.cancel();
    setState(() {
      _selected = scenario;
      _stage = 1;
      _tick = 0;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 180), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _tick++;
        if (_tick >= 8) {
          _stage = 2;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppColors.lavender,
                        child: Icon(Icons.graphic_eq_rounded,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.tr(
                                'Voice Pipeline Demo',
                                'वॉइस पाइपलाइन डेमो',
                                'व्हॉइस पाइपलाइन डेमो',
                              ),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              widget.tr(
                                'Sample transcript → live parser → live rule engine',
                                'सैंपल ट्रांसक्रिप्ट → लाइव पार्सर → नियम इंजन',
                                'सॅम्पल ट्रान्सक्रिप्ट → थेट पार्सर → नियम इंजिन',
                              ),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.yellowBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.tr(
                        'Honest prototype status: live Whisper C++ weights are NOT bundled in this build. Pick a sample phrase below to preview the exact pipeline fed into the real parser and rules.',
                        'स्पष्ट स्थिति: इस बिल्ड में Whisper मॉडल शामिल नहीं है। नीचे कोई सैंपल चुनकर वास्तविक पार्सर और नियम इंजन का प्रवाह देखें।',
                        'स्पष्ट स्थिती: या बिल्डमध्ये Whisper मॉडेल नाही. खालील सॅम्पल निवडून खरा पार्सर व नियम इंजिन प्रवाह पहा.',
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: AppColors.yellow,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final scenario in sampleVoiceScenarios)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _runSample(scenario),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _selected?.id == scenario.id
                                ? AppColors.lavender
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selected?.id == scenario.id
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.play_circle_outline,
                                  color: AppColors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      scenario.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '"${scenario.transcript}"',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_stage == 1) ...[
                    const SizedBox(height: 14),
                    Center(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(11, (i) {
                              final height =
                                  10.0 + (((_tick + i * 2) % 5) * 6.0);
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: 6,
                                height: height,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.tr(
                              'Simulating Whisper sample decode…',
                              'सैंपल ट्रांसक्रिप्ट लोड हो रहा है…',
                              'सॅम्पल ट्रान्सक्रिप्ट तयार होत आहे…',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_stage == 2 && _selected != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.greenBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.green.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Transcript Ready (sample • not live mic)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selected!.transcript,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.pop(context, _selected),
                        icon: const Icon(Icons.auto_fix_high_outlined),
                        label: Text(
                          widget.tr(
                            'Send to Live Parser & Review Chips',
                            'लाइव पार्सर में भेजें',
                            'थेट पार्सरमध्ये पाठवा',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}
