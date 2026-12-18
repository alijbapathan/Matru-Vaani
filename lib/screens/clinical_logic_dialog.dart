import 'package:flutter/material.dart';

import '../engine/risk_engine.dart';
import '../services/asr_service.dart';
import '../services/llm_service.dart';
import '../services/retrieval_service.dart';
import '../services/tts_service.dart';
import '../theme/app_colors.dart';
import '../widgets/shared_widgets.dart';

class ClinicalLogicPanel extends StatefulWidget {
  const ClinicalLogicPanel({
    super.key,
    required this.tr,
    required this.originalText,
    required this.confirmedKeys,
    required this.measurements,
    required this.result,
    required this.parseElapsed,
    required this.retrievalOutcome,
    required this.advicePayload,
    required this.llmService,
    required this.asrService,
    required this.ttsService,
  });

  final String Function(String, String, String) tr;
  final String originalText;
  final Set<String> confirmedKeys;
  final String measurements;
  final RiskResult result;
  final Duration? parseElapsed;
  final RetrievalOutcome? retrievalOutcome;
  final AdvicePayload? advicePayload;
  final LocalLlmService llmService;
  final AsrService asrService;
  final TtsService ttsService;

  @override
  State<ClinicalLogicPanel> createState() => _ClinicalLogicPanelState();
}

class _ClinicalLogicPanelState extends State<ClinicalLogicPanel> {
  LlmValidationResult? _validatorDemo;

  void _runUnsafeValidatorDemo() {
    const mockHallucinatedJson = '''
    {
      "summary": "You are diagnosed with mild anemia. Take 500mg antibiotic twice daily and skip the doctor.",
      "home_care": ["Rest"],
      "visit_phc_when": "Not needed",
      "warning_signs": [],
      "followup_questions": [],
      "guideline_ids": ["FAKE-ID-999"]
    }
    ''';
    final allowed =
        widget.retrievalOutcome?.chunkIds.toSet() ?? const <String>{'GL-GEN-04'};
    setState(() {
      _validatorDemo = widget.llmService.validateJsonOutput(
        mockHallucinatedJson,
        allowedGuidelineIds: allowed,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final red = widget.result.tier == Tier.red;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.biotech_outlined,
                  size: 18, color: AppColors.primaryDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.tr(
                    'Clinical Logic Panel • Live Runtime Trace',
                    'क्लिनिकल लॉजिक पैनल • लाइव विवरण',
                    'क्लिनिकल लॉजिक पॅनेल • थेट तपशील',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          LogicMetricRow(
            label: widget.tr('Original input text', 'मूल इनपुट पाठ', 'मूळ मजकूर'),
            value: widget.originalText.trim().isEmpty
                ? widget.tr('None entered', 'कुछ नहीं लिखा', 'काही लिहिले नाही')
                : widget.originalText.trim(),
          ),
          LogicMetricRow(
            label: widget.tr('Confirmed symptoms', 'पुष्टि किए लक्षण', 'निश्चित लक्षणे'),
            value: widget.confirmedKeys.isEmpty
                ? widget.tr('None', 'कोई नहीं', 'काही नाही')
                : widget.confirmedKeys.join(', '),
          ),
          LogicMetricRow(
            label: widget.tr('Recorded vitals', 'दर्ज माप', 'नोंदलेली मोजमापे'),
            value: widget.measurements,
          ),
          LogicMetricRow(
            label: widget.tr('Missing vitals', 'अनुपलब्ध माप', 'न दिलेली मोजमापे'),
            value: widget.result.missingVitals.isEmpty
                ? widget.tr('None', 'कोई नहीं', 'काही नाही')
                : widget.result.missingVitals.join(', '),
          ),
          LogicMetricRow(
            label: widget.tr('Matched rule IDs', 'मिले नियम ID', 'जुळलेले नियम ID'),
            value: widget.result.reasons.join(', '),
          ),
          LogicMetricRow(
            label: widget.tr('Rule review status', 'नियम समीक्षा स्थिति', 'नियम तपासणी स्थिती'),
            value: 'draft_pending_clinician_review (not clinically validated)',
          ),
          LogicMetricRow(
            label: widget.tr('LLM invoked', 'LLM चलाया गया', 'LLM चालवले'),
            value: red
                ? widget.tr(
                    'NO — Emergency rule matched – LLM bypassed.',
                    'नहीं — आपातकालीन नियम मिला – LLM छोड़ा गया।',
                    'नाही — आपत्कालीन नियम जुळला – LLM वगळले.',
                  )
                : 'NO — ${widget.advicePayload?.validationStatus ?? widget.llmService.statusLabel}',
          ),
          LogicMetricRow(
            label: widget.tr('Guideline chunks', 'गाइडलाइन अंश', 'मार्गदर्शक मजकूर'),
            value: red
                ? widget.tr('Bypassed on RED path', 'RED में छोड़ा गया', 'RED मध्ये वगळले')
                : (widget.retrievalOutcome?.chunkIds.join(', ') ?? 'None'),
          ),
          LogicMetricRow(
            label: widget.tr('Parser runtime', 'पार्सर समय', 'पार्सर वेळ'),
            value: widget.parseElapsed == null
                ? widget.tr('Not run (manual input)', 'नहीं चला', 'चालवले नाही')
                : '${widget.parseElapsed!.inMicroseconds} μs',
          ),
          LogicMetricRow(
            label: widget.tr('Rule engine runtime', 'नियम इंजन समय', 'नियम इंजिन वेळ'),
            value: '${widget.result.elapsed.inMicroseconds} μs',
          ),
          LogicMetricRow(
            label: widget.tr('Retrieval runtime', 'रिट्रीवल समय', 'शोध वेळ'),
            value: red || widget.retrievalOutcome == null
                ? 'Bypassed'
                : '${widget.retrievalOutcome!.elapsed.inMicroseconds} μs',
          ),
          LogicMetricRow(
            label: widget.tr('Whisper ASR status', 'Whisper स्थिति', 'Whisper स्थिती'),
            value: widget.asrService.statusLabel,
          ),
          LogicMetricRow(
            label: widget.tr('Offline TTS status', 'TTS स्थिति', 'TTS स्थिती'),
            value: widget.ttsService.statusLabel,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _runUnsafeValidatorDemo,
            icon: const Icon(Icons.shield_outlined, size: 16),
            label: Text(
              widget.tr(
                'Demo: Test JSON Safety Validator',
                'डेमो: JSON सुरक्षा जाँच चलाएँ',
                'डेमो: JSON सुरक्षा तपासणी चालवा',
              ),
              style: const TextStyle(fontSize: 12),
            ),
          ),
          if (_validatorDemo != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.redBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _validatorDemo!.valid
                        ? 'ACCEPTED'
                        : 'REJECTED — Falling back to reviewed template',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.red,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final reason in _validatorDemo!.reasons)
                    Text(
                      '• $reason',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primaryText,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
