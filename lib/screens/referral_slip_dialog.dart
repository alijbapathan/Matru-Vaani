import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/referral_slip.dart';
import '../theme/app_colors.dart';

Future<void> showReferralSlipDialog(
  BuildContext context, {
  required ReferralSlipData data,
  required String Function(String, String, String) tr,
}) async {
  final slipText = formatReferralSlipText(data);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.description_outlined,
                      color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr(
                        'Bilingual Referral Slip (A4 Draft)',
                        'द्विभाषी रेफरल पर्ची (A4 प्रारूप)',
                        'द्विभाषिक रेफरल चिठ्ठी (A4 मसुदा)',
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      slipText,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.45,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text(tr('Close', 'बंद करें', 'बंद करा')),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: slipText));
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: Text(tr(
                              'Referral slip copied to clipboard',
                              'रेफरल पर्ची कॉपी हुई',
                              'रेफरल चिठ्ठी कॉपी झाली',
                            )),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_outlined, size: 17),
                    label: Text(tr(
                      'Copy A4 slip',
                      'पर्ची कॉपी करें',
                      'चिठ्ठी कॉपी करा',
                    )),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
