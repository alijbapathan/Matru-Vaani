import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/local_store.dart';
import 'data/visit_record.dart';
import 'engine/intake_parser.dart';
import 'engine/risk_engine.dart';
import 'screens/clinical_logic_dialog.dart';
import 'screens/facilities_page.dart';
import 'screens/referral_slip_dialog.dart';
import 'services/asr_service.dart';
import 'services/llm_service.dart';
import 'services/referral_slip.dart';
import 'services/retrieval_service.dart';
import 'services/tts_service.dart';
import 'theme/app_colors.dart';
import 'widgets/shared_widgets.dart';
import 'widgets/voice_pipeline_dialog.dart';

void runMatruVaani(LocalStore store) => runApp(MatruVaaniApp(store: store));

class MatruVaaniApp extends StatefulWidget {
  const MatruVaaniApp({super.key, required this.store});
  final LocalStore store;

  @override
  State<MatruVaaniApp> createState() => _MatruVaaniAppState();
}

class _MatruVaaniAppState extends State<MatruVaaniApp> {
  String language = 'English';
  String? mode; // null = welcome, 'select' = mode picker, 'self' | 'asha' | 'exit'

  String tr(String en, String hi, String mr) => switch (language) {
        'Hindi' => hi,
        'Marathi' => mr,
        _ => en,
      };

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Matru-Vaani',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.background,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
          cardTheme: CardThemeData(
            color: AppColors.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        home: mode == 'exit'
            ? const NeutralQuickExitScreen()
            : mode == null
                ? _WelcomeScreen(
                    language: language,
                    tr: tr,
                    onLanguage: (v) => setState(() => language = v),
                    onContinue: () => setState(() => mode = 'select'),
                  )
                : mode == 'select'
                    ? _ModeScreen(
                        tr: tr,
                        onSelect: (v) => setState(() => mode = v),
                        onBack: () => setState(() => mode = null),
                      )
                    : _AppShell(
                        store: widget.store,
                        language: language,
                        mode: mode!,
                        tr: tr,
                        onLanguage: (v) => setState(() => language = v),
                        onSwitchMode: () => setState(() => mode = 'select'),
                        onQuickExit: () => setState(() => mode = 'exit'),
                      ),
      );
}

class _WelcomeScreen extends StatelessWidget {
  const _WelcomeScreen({
    required this.language,
    required this.tr,
    required this.onLanguage,
    required this.onContinue,
  });

  final String language;
  final String Function(String, String, String) tr;
  final ValueChanged<String> onLanguage;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.lavender,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Icon(
                          Icons.health_and_safety_outlined,
                          size: 38,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Matru-Vaani',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr(
                          'Your health, your voice.',
                          'आपका स्वास्थ्य, आपकी आवाज़।',
                          'तुमचे आरोग्य, तुमचा आवाज.',
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      OfflineIndicator(tr: tr),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          tr(
                            'Choose language / भाषा चुनें / भाषा निवडा',
                            'भाषा चुनें',
                            'भाषा निवडा',
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in const [
                            ('English', 'English'),
                            ('Hindi', 'हिंदी'),
                            ('Marathi', 'मराठी'),
                          ])
                            ChoiceChip(
                              label: Text(option.$2),
                              selected: language == option.$1,
                              selectedColor: AppColors.lavender,
                              onSelected: (_) => onLanguage(option.$1),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: onContinue,
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(
                            tr('Continue', 'आगे बढ़ें', 'पुढे जा'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        tr(
                          'Matru-Vaani is a maternal and adolescent health assistance and referral aid. It does not diagnose, prescribe or replace qualified medical care. In an emergency, seek immediate medical assistance and call 108.',
                          'मातृ-वाणी एक मातृ एवं किशोर स्वास्थ्य सहायता और रेफरल टूल है। यह निदान या उपचार का विकल्प नहीं है। आपात स्थिति में तुरंत 108 पर कॉल करें।',
                          'मातृ-वाणी हे मातृ व किशोर आरोग्य सहाय्य व रेफरल साधन आहे. हे निदान किंवा उपचाराचा पर्याय नाही. आपत्कालीन स्थितीत तात्काळ 108 वर कॉल करा.',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.45,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _ModeScreen extends StatelessWidget {
  const _ModeScreen({
    required this.tr,
    required this.onSelect,
    required this.onBack,
  });

  final String Function(String, String, String) tr;
  final ValueChanged<String> onSelect;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: onBack,
          ),
          title: Text(tr('Select Mode', 'मोड चुनें', 'मोड निवडा')),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: [
                  Text(
                    tr(
                      'How would you like to use Matru-Vaani?',
                      'आप मातृ-वाणी का उपयोग कैसे करना चाहती हैं?',
                      'तुम्हाला मातृ-वाणी कसे वापरायचे आहे?',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 600;
                      final cards = [
                        _ModeCard(
                          icon: Icons.favorite_outline,
                          title: tr('Self-Use Mode', 'स्व-उपयोग मोड', 'स्व-वापर मोड'),
                          subtitle: tr(
                            'Private health guidance for women and adolescent girls. No saved health history and persistent Quick Exit.',
                            'महिलाओं और किशोरियों के लिए निजी मार्गदर्शन। कोई इतिहास सहेजा नहीं जाता।',
                            'महिला व किशोरवयीन मुलींसाठी खाजगी मार्गदर्शन. कोणतीही नोंद जतन होत नाही.',
                          ),
                          badge: tr('No history stored', 'कोई रिकॉर्ड नहीं', 'नोंद नाही'),
                          onTap: () => onSelect('self'),
                        ),
                        _ModeCard(
                          icon: Icons.medical_information_outlined,
                          title: tr('ASHA / ANM Mode', 'आशा / एएनएम मोड', 'आशा / एएनएम मोड'),
                          subtitle: tr(
                            'Assisted assessments, BP evaluation, offline visit records, local facilities, and bilingual referral slips.',
                            'सहायता प्राप्त जाँच, रक्तचाप मूल्यांकन, विज़िट रिकॉर्ड और रेफरल पर्ची।',
                            'सहाय्यित तपासणी, रक्तदाब मूल्यांकन, भेट नोंदी व रेफरल चिठ्ठी.',
                          ),
                          badge: tr('Offline records', 'ऑफ़लाइन रिकॉर्ड', 'ऑफलाइन नोंदी'),
                          onTap: () => onSelect('asha'),
                        ),
                      ];
                      if (wide) {
                        return Row(
                          children: [
                            Expanded(child: cards[0]),
                            const SizedBox(width: 16),
                            Expanded(child: cards[1]),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          cards[0],
                          const SizedBox(height: 16),
                          cards[1],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.lavender,
                  child: Icon(icon, size: 28, color: AppColors.primary),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _AppShell extends StatefulWidget {
  const _AppShell({
    required this.store,
    required this.language,
    required this.mode,
    required this.tr,
    required this.onLanguage,
    required this.onSwitchMode,
    required this.onQuickExit,
  });

  final LocalStore store;
  final String language;
  final String mode;
  final String Function(String, String, String) tr;
  final ValueChanged<String> onLanguage;
  final VoidCallback onSwitchMode;
  final VoidCallback onQuickExit;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  final AsrService asrService = const AsrService();
  final LocalLlmService llmService = const LocalLlmService();
  final TtsService ttsService = const TtsService();

  int page = 0;
  bool get isAsha => widget.mode == 'asha';

  // Loaded offline assets (with pure-Dart defaults)
  List<ClinicalRule> rules = defaultClinicalRules;
  List<SymptomAlias> aliases = defaultSymptomAliases;
  List<RetrievedGuideline> guidelineCorpus = defaultGuidelineChunks;

  // Assessment state
  String patientCategory = 'Pregnant woman';
  final Set<String> selected = {};
  bool confirmNoSymptoms = false;
  final TextEditingController reference = TextEditingController();
  final TextEditingController systolic = TextEditingController();
  final TextEditingController diastolic = TextEditingController();
  final TextEditingController weeks = TextEditingController();
  final TextEditingController durationDays = TextEditingController();
  final TextEditingController notes = TextEditingController();

  ParsedIntake? parsed;
  RiskResult? result;
  RetrievalOutcome? retrievalOutcome;
  AdvicePayload? advicePayload;

  // Persistence state (ASHA mode only)
  final List<VisitRecord> visits = [];
  final List<LocalFacility> facilities = [];
  bool loadingData = true;
  String? storageError;

  @override
  void initState() {
    super.initState();
    _loadOfflineAssets();
    _loadStoreData();
  }

  Future<void> _loadOfflineAssets() async {
    try {
      final rulesRaw = await rootBundle.loadString('assets/data/rules.json');
      final aliasesRaw = await rootBundle.loadString('assets/data/aliases.json');
      final chunksRaw =
          await rootBundle.loadString('assets/data/guideline_chunks.json');
      if (!mounted) return;
      setState(() {
        rules = parseRulesJson(rulesRaw);
        aliases = parseAliasesJson(aliasesRaw);
        guidelineCorpus = parseGuidelineChunksJson(chunksRaw);
      });
    } catch (_) {
      // Built-in pure-Dart defaults are already active.
    }
  }

  Future<void> _loadStoreData() async {
    try {
      final loadedVisits = await widget.store.listVisits();
      final loadedFacilities = await widget.store.listFacilities();
      if (!mounted) return;
      setState(() {
        visits
          ..clear()
          ..addAll(loadedVisits);
        facilities
          ..clear()
          ..addAll(loadedFacilities);
        loadingData = false;
        storageError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        loadingData = false;
        storageError = error.toString();
      });
    }
  }

  @override
  void dispose() {
    reference.dispose();
    systolic.dispose();
    diastolic.dispose();
    weeks.dispose();
    durationDays.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> _runVoicePipelineDemo() async {
    final chosen = await showVoicePipelineDialog(context, tr: widget.tr);
    if (chosen == null || !mounted) return;
    setState(() {
      notes.text = chosen.transcript;
      parsed = parseIntake(chosen.transcript, aliases: aliases);
      result = null;
      retrievalOutcome = null;
      advicePayload = null;
    });
  }

  void _parseNotes() {
    final extracted = parseIntake(notes.text, aliases: aliases);
    setState(() {
      parsed = extracted;
    });
  }

  void _applyParsedMeasurements() {
    final p = parsed;
    if (p == null) return;
    setState(() {
      if (p.systolic != null) systolic.text = '${p.systolic}';
      if (p.diastolic != null) diastolic.text = '${p.diastolic}';
      if (p.pregnancyWeeks != null) weeks.text = '${p.pregnancyWeeks}';
      if (p.symptomDurationDays != null) {
        durationDays.text = '${p.symptomDurationDays}';
      }
    });
  }

  void _assessNow() {
    final sys = int.tryParse(normalizeDigits(systolic.text.trim()));
    final dia = int.tryParse(normalizeDigits(diastolic.text.trim()));
    final wk = int.tryParse(normalizeDigits(weeks.text.trim()));

    final risk = assess(
      selected,
      systolic: sys,
      diastolic: dia,
      pregnancyWeeks: wk,
      confirmNoSymptoms: confirmNoSymptoms,
      language: widget.language,
      rules: rules,
    );

    RetrievalOutcome? retrieval;
    AdvicePayload? advice;
    if (risk.tier != Tier.red) {
      retrieval = retrieveGuidelines(
        symptomKeys: selected,
        language: widget.language,
        tierName: risk.tier.name,
        corpus: guidelineCorpus,
      );
      advice = llmService.buildAdvice(
        riskResult: risk,
        retrievedChunks: retrieval.chunks,
        language: widget.language,
      );
    }

    setState(() {
      result = risk;
      retrievalOutcome = retrieval;
      advicePayload = advice;
    });
  }

  String get _measurementSummary {
    final parts = <String>[];
    if (systolic.text.trim().isNotEmpty || diastolic.text.trim().isNotEmpty) {
      parts.add(
        'BP ${systolic.text.trim().isEmpty ? '—' : systolic.text.trim()}/${diastolic.text.trim().isEmpty ? '—' : diastolic.text.trim()} mmHg',
      );
    }
    if (weeks.text.trim().isNotEmpty) parts.add('${weeks.text.trim()} weeks');
    if (durationDays.text.trim().isNotEmpty) {
      parts.add('${durationDays.text.trim()} day(s)');
    }
    return parts.isEmpty ? 'Not entered' : parts.join(' • ');
  }

  Future<void> _saveVisit() async {
    final current = result;
    if (current == null || !isAsha) return;
    final now = DateTime.now();
    final record = VisitRecord(
      id: now.microsecondsSinceEpoch.toString(),
      reference: reference.text.trim().isEmpty
          ? 'REF-${now.millisecondsSinceEpoch % 10000}'
          : reference.text.trim(),
      date: now,
      tier: current.tier,
      symptoms: selected.map((k) => _symptomLabel(k, widget.tr)).toList(),
      measurements: _measurementSummary,
      summary: current.guidance,
      category: patientCategory,
      referralStatus: current.tier == Tier.red
          ? 'Urgent referral advised'
          : 'Routine follow-up',
    );
    await widget.store.saveVisit(record);
    if (!mounted) return;
    setState(() {
      visits.insert(0, record);
      page = 2; // Jump to Visits
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.tr(
          'Visit saved offline (${widget.store.storageLabel})',
          'विज़िट ऑफ़लाइन सहेजी गई',
          'भेट ऑफलाइन जतन झाली',
        )),
      ),
    );
  }

  void _openReferralSlip() {
    final current = result;
    if (current == null) return;
    final facility = facilities.isNotEmpty ? facilities.first : null;
    showReferralSlipDialog(
      context,
      tr: widget.tr,
      data: ReferralSlipData(
        patientReference: reference.text.trim().isEmpty
            ? 'Not entered'
            : reference.text.trim(),
        patientCategory: patientCategory,
        assessedAt: DateTime.now(),
        tier: current.tier,
        symptoms: selected.map((k) => _symptomLabel(k, widget.tr)).toList(),
        measurements: _measurementSummary,
        matchedRuleIds: current.reasons,
        guidance: current.guidance,
        guidelineIds: retrievalOutcome?.chunkIds ?? const [],
        language: widget.language,
        facilityName: facility?.name,
        facilityAddress: facility?.address,
        facilityPhone: facility?.phone,
        workerNote: notes.text.trim().isEmpty ? null : notes.text.trim(),
      ),
    );
  }

  void _startTopic(String presetCategory, Set<String> presetSymptoms) {
    setState(() {
      patientCategory = presetCategory;
      selected
        ..clear()
        ..addAll(presetSymptoms);
      confirmNoSymptoms = false;
      result = null;
      retrievalOutcome = null;
      advicePayload = null;
      page = 1;
    });
  }

  void _clearAssessment() => setState(() {
        selected.clear();
        confirmNoSymptoms = false;
        notes.clear();
        parsed = null;
        systolic.clear();
        diastolic.clear();
        weeks.clear();
        durationDays.clear();
        reference.clear();
        result = null;
        retrievalOutcome = null;
        advicePayload = null;
        page = 1;
      });

  @override
  Widget build(BuildContext context) {
    final destinations = isAsha
        ? [
            (Icons.dashboard_outlined, widget.tr('Dashboard', 'डैशबोर्ड', 'डॅशबोर्ड')),
            (Icons.assignment_outlined, widget.tr('Assess', 'जाँच', 'तपासणी')),
            (Icons.history_outlined, widget.tr('Visits', 'विज़िट', 'भेटी')),
            (Icons.local_hospital_outlined, widget.tr('Facilities', 'केंद्र', 'केंद्रे')),
            (Icons.help_outline, widget.tr('Help', 'सहायता', 'मदत')),
          ]
        : [
            (Icons.home_outlined, widget.tr('Home', 'होम', 'होम')),
            (Icons.assignment_outlined, widget.tr('Check Symptoms', 'लक्षण जाँचें', 'लक्षणे तपासा')),
            (Icons.help_outline, widget.tr('Help', 'सहायता', 'मदत')),
          ];

    final maxIdx = destinations.length - 1;
    if (page > maxIdx) page = 0;

    final body = isAsha
        ? switch (page) {
            0 => _buildDashboard(),
            1 => _buildAssessment(),
            2 => _buildVisits(),
            3 => FacilitiesPage(
                tr: widget.tr,
                facilities: facilities,
                onAddFacility: (f) async {
                  await widget.store.saveFacility(f);
                  if (!mounted) return;
                  setState(() => facilities.add(f));
                },
                onDeleteFacility: (id) async {
                  await widget.store.deleteFacility(id);
                  if (!mounted) return;
                  setState(() => facilities.removeWhere((f) => f.id == id));
                },
              ),
            _ => _buildHelp(),
          }
        : switch (page) {
            0 => _buildSelfUseHome(),
            1 => _buildAssessment(),
            _ => _buildHelp(),
          };

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 960;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            titleSpacing: 16,
            title: Row(
              children: [
                const Icon(Icons.health_and_safety_outlined,
                    color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  'Matru-Vaani',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 10),
                if (wide) OfflineIndicator(tr: widget.tr),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: widget.tr('Language', 'भाषा', 'भाषा'),
                icon: const Icon(Icons.translate_outlined),
                onSelected: widget.onLanguage,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'English', child: Text('English')),
                  PopupMenuItem(value: 'Hindi', child: Text('हिंदी')),
                  PopupMenuItem(value: 'Marathi', child: Text('मराठी')),
                ],
              ),
              IconButton(
                tooltip: widget.tr('Switch mode', 'मोड बदलें', 'मोड बदला'),
                icon: const Icon(Icons.swap_horiz_outlined),
                onPressed: widget.onSwitchMode,
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12, left: 4),
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.redBg,
                    foregroundColor: AppColors.red,
                  ),
                  onPressed: widget.onQuickExit,
                  icon: const Icon(Icons.exit_to_app, size: 17),
                  label: Text(widget.tr('Exit', 'निकास', 'बाहेर')),
                ),
              ),
            ],
          ),
          body: Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: page,
                  onDestinationSelected: (i) => setState(() => page = i),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: AppColors.surface,
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: Icon(d.$1),
                        label: Text(d.$2, style: const TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
              if (wide) const VerticalDivider(width: 1, color: AppColors.border),
              Expanded(child: body),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: page,
                  onDestinationSelected: (i) => setState(() => page = i),
                  destinations: [
                    for (final d in destinations)
                      NavigationDestination(icon: Icon(d.$1), label: d.$2),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSelfUseHome() => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            color: AppColors.lavender,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OfflineIndicator(tr: widget.tr),
                  const SizedBox(height: 12),
                  Text(
                    widget.tr(
                      'Private Health Guidance',
                      'निजी स्वास्थ्य मार्गदर्शन',
                      'खाजगी आरोग्य मार्गदर्शन',
                    ),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.tr(
                      'No login and no saved health history. Use Quick Exit anytime to show a neutral screen.',
                      'कोई लॉगिन या सहेजा हुआ इतिहास नहीं। कभी भी तुरंत बाहर निकलने के लिए Exit दबाएँ।',
                      'लॉगिन नाही आणि कोणतीही नोंद जतन होत नाही. कधीही Exit दाबून सामान्य स्क्रीन दाखवा.',
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _clearAssessment,
                    icon: const Icon(Icons.assignment_outlined),
                    label: Text(widget.tr(
                      'Check Symptoms Now',
                      'अभी लक्षण जाँचें',
                      'आता लक्षणे तपासा',
                    )),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            widget.tr('Health Topics', 'स्वास्थ्य विषय', 'आरोग्य विषय'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              _TopicCard(
                icon: Icons.pregnant_woman_outlined,
                title: widget.tr('Pregnancy Health', 'गर्भावस्था स्वास्थ्य', 'गर्भधारणा आरोग्य'),
                subtitle: widget.tr('Danger signs, BP & ANC check-ups', 'खतरे के संकेत व जाँच', 'धोक्याची लक्षणे व तपासणी'),
                onTap: () => _startTopic('Pregnant woman', {}),
              ),
              _TopicCard(
                icon: Icons.water_drop_outlined,
                title: widget.tr('Period & Bleeding', 'माहवारी और रक्तस्राव', 'मासिक पाळी व रक्तस्राव'),
                subtitle: widget.tr('Heavy, painful or irregular periods', 'अधिक या अनियमित माहवारी', 'जास्त किंवा अनियमित पाळी'),
                onTap: () => _startTopic('Adolescent girl', {'painfulPeriod'}),
              ),
              _TopicCard(
                icon: Icons.bolt_outlined,
                title: widget.tr('Weakness & Dizziness', 'कमजोरी और चक्कर', 'अशक्तपणा व चक्कर'),
                subtitle: widget.tr('Nutrition & anemia screening advice', 'पोषण और एनीमिया सलाह', 'पोषण व रक्ताल्पता सल्ला'),
                onTap: () => _startTopic('General', {'weakness', 'dizziness'}),
              ),
            ],
          ),
        ],
      );

  Widget _buildDashboard() {
    final redCount = visits.where((v) => v.tier == Tier.red).length;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Card(
          color: AppColors.lavender,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.tr(
                    'ASHA / ANM Field Dashboard',
                    'आशा / एएनएम डैशबोर्ड',
                    'आशा / एएनएम डॅशबोर्ड',
                  ),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.tr(
                    'Offline-first maternal & adolescent triage prototype • ${widget.store.storageLabel}',
                    'ऑफ़लाइन मातृ व किशोर स्वास्थ्य प्रोटोटाइप',
                    'ऑफलाइन मातृ व किशोर आरोग्य प्रोटोटाइप',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: _clearAssessment,
                      icon: const Icon(Icons.add_circle_outline),
                      label: Text(widget.tr(
                        'New Assessment',
                        'नई जाँच शुरू करें',
                        'नवीन तपासणी',
                      )),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => page = 2),
                      icon: const Icon(Icons.history_outlined),
                      label: Text(widget.tr(
                        'View Visits (${visits.length})',
                        'विज़िट देखें (${visits.length})',
                        'भेटी पहा (${visits.length})',
                      )),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _StatCard(
              icon: Icons.people_outline,
              label: widget.tr('Saved Visits', 'सहेजी विज़िट', 'जतन भेटी'),
              value: '${visits.length}',
              color: AppColors.primary,
            ),
            _StatCard(
              icon: Icons.emergency_outlined,
              label: widget.tr('RED Referrals', 'लाल रेफरल', 'लाल रेफरल'),
              value: '$redCount',
              color: AppColors.red,
            ),
            _StatCard(
              icon: Icons.local_hospital_outlined,
              label: widget.tr('Local Facilities', 'स्थानीय केंद्र', 'स्थानिक केंद्रे'),
              value: '${facilities.length}',
              color: AppColors.green,
            ),
            _StatCard(
              icon: Icons.rule_folder_outlined,
              label: widget.tr('Active Rules', 'सक्रिय नियम', 'सक्रिय नियम'),
              value: '${rules.length}',
              color: AppColors.yellow,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.tr(
                    'On-Device AI & Runtime Status (Honest Feature Flags)',
                    'ऑन-डिवाइस AI और रनटाइम स्थिति',
                    'ऑन-डिव्हाइस AI व रनटाइम स्थिती',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.primaryDark,
                  ),
                ),
                const Divider(height: 20),
                LogicMetricRow(
                  label: 'Deterministic rules',
                  value: 'Loaded (${rules.length} rules • draft_pending_clinician_review)',
                ),
                LogicMetricRow(
                  label: 'Guideline chunks',
                  value: 'Loaded (${guidelineCorpus.length} EN/HI/MR chunks)',
                ),
                LogicMetricRow(
                  label: 'Whisper ASR',
                  value: asrService.statusLabel,
                ),
                LogicMetricRow(
                  label: 'Local LLM (GGUF)',
                  value: llmService.statusLabel,
                ),
                LogicMetricRow(
                  label: 'Offline TTS',
                  value: ttsService.statusLabel,
                ),
                LogicMetricRow(
                  label: 'Local storage',
                  value: widget.store.storageLabel,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssessment() => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 980;
          final form = _buildAssessmentForm();
          final resultView = result == null
              ? Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(Icons.fact_check_outlined,
                            size: 40, color: AppColors.secondaryLavender),
                        const SizedBox(height: 12),
                        Text(
                          widget.tr(
                            'Ready to Evaluate',
                            'जाँच के लिए तैयार',
                            'तपासणीसाठी तयार',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.tr(
                            'Select confirmed symptoms and enter BP if available, then tap "Check Risk". RED cases bypass any AI model immediately.',
                            'पुष्टि किए लक्षण चुनें और उपलब्ध हो तो BP दर्ज करें, फिर "जोखिम जाँचें" दबाएँ।',
                            'निश्चित लक्षणे निवडा व उपलब्ध असल्यास BP भरा, नंतर "धोका तपासा" दाबा.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildResultPanel();

          if (wide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: form),
                  const SizedBox(width: 20),
                  Expanded(flex: 5, child: resultView),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              form,
              const SizedBox(height: 16),
              resultView,
              const SizedBox(height: 24),
            ],
          );
        },
      );

  void _loadDemoCase(Tier tier) {
    setState(() {
      selected.clear();
      confirmNoSymptoms = false;
      switch (tier) {
        case Tier.red:
          patientCategory = 'Pregnant woman';
          reference.text = 'DEMO-RED-01';
          systolic.text = '160';
          diastolic.text = '110';
          weeks.text = '30';
          durationDays.text = '1';
          notes.text = 'BP १६०/११०, मला रक्तस्राव नाही, तीव्र डोकेदुखी आहे';
          selected.add('severeHeadache');
          break;
        case Tier.yellow:
          patientCategory = 'Pregnant woman';
          reference.text = 'DEMO-YEL-02';
          systolic.text = '126';
          diastolic.text = '82';
          weeks.text = '22';
          durationDays.text = '2';
          notes.text = 'बुखार २ दिन से है';
          selected.add('fever');
          break;
        case Tier.green:
          patientCategory = 'Pregnant woman';
          reference.text = 'DEMO-GRN-03';
          systolic.text = '118';
          diastolic.text = '76';
          weeks.text = '24';
          durationDays.text = '';
          notes.text = '';
          confirmNoSymptoms = true;
          break;
        case Tier.unknown:
          break;
      }
      parsed = notes.text.trim().isEmpty
          ? null
          : parseIntake(notes.text, aliases: aliases);
    });
    _assessNow();
  }

  void _openVisitReferralSlip(VisitRecord visit) {
    final facility = facilities.isNotEmpty ? facilities.first : null;
    showReferralSlipDialog(
      context,
      tr: widget.tr,
      data: ReferralSlipData(
        patientReference: visit.reference,
        patientCategory: visit.category,
        assessedAt: visit.date,
        tier: visit.tier,
        symptoms: visit.symptoms,
        measurements: visit.measurements,
        matchedRuleIds: [
          visit.tier == Tier.red
              ? 'Saved RED visit'
              : visit.tier == Tier.yellow
                  ? 'Saved YELLOW visit'
                  : 'Saved visit',
        ],
        guidance: visit.summary,
        guidelineIds: const [],
        language: widget.language,
        facilityName: facility?.name,
        facilityAddress: facility?.address,
        facilityPhone: facility?.phone,
      ),
    );
  }

  Widget _buildAssessmentForm() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: AppColors.lavender,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tr(
                      'Quick Demo Cases (for stage presentation)',
                      'त्वरित डेमो केस',
                      'त्वरित डेमो केसेस',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        backgroundColor: AppColors.redBg,
                        avatar: const Icon(Icons.emergency_outlined,
                            size: 15, color: AppColors.red),
                        label: const Text(
                          'Demo RED (MR)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.red,
                          ),
                        ),
                        onPressed: () => _loadDemoCase(Tier.red),
                      ),
                      ActionChip(
                        backgroundColor: AppColors.yellowBg,
                        avatar: const Icon(Icons.warning_amber_rounded,
                            size: 15, color: AppColors.yellow),
                        label: const Text(
                          'Demo YELLOW (HI)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.yellow,
                          ),
                        ),
                        onPressed: () => _loadDemoCase(Tier.yellow),
                      ),
                      ActionChip(
                        backgroundColor: AppColors.greenBg,
                        avatar: const Icon(Icons.check_circle_outline,
                            size: 15, color: AppColors.green),
                        label: const Text(
                          'Demo GREEN (EN)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.green,
                          ),
                        ),
                        onPressed: () => _loadDemoCase(Tier.green),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tr(
                      'Patient Details & Vitals',
                      'रोगी विवरण और माप',
                      'रुग्ण तपशील व मोजमापे',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: patientCategory,
                    decoration: InputDecoration(
                      labelText: widget.tr('Patient category', 'श्रेणी', 'श्रेणी'),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Pregnant woman', child: Text('Pregnant woman')),
                      DropdownMenuItem(value: 'Postpartum', child: Text('Postpartum')),
                      DropdownMenuItem(value: 'Adolescent girl', child: Text('Adolescent girl')),
                      DropdownMenuItem(value: 'General', child: Text('General')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => patientCategory = v);
                    },
                  ),
                  if (isAsha) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: reference,
                      decoration: InputDecoration(
                        labelText: widget.tr(
                          'Local reference ID (no real name needed)',
                          'स्थानीय संदर्भ ID (असली नाम न लिखें)',
                          'स्थानिक संदर्भ ID (खरे नाव नको)',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: systolic,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Systolic BP',
                            hintText: 'e.g. 140',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: diastolic,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Diastolic BP',
                            hintText: 'e.g. 90',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: weeks,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: widget.tr(
                              'Pregnancy weeks',
                              'गर्भावस्था सप्ताह',
                              'गर्भधारणा आठवडे',
                            ),
                            hintText: 'e.g. 28',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: durationDays,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: widget.tr(
                              'Duration (days)',
                              'अवधि (दिन)',
                              'कालावधी (दिवस)',
                            ),
                            hintText: 'e.g. 2',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.tr(
                            'Voice / Text Intake (Confirmation-First)',
                            'आवाज़ / टेक्स्ट इनपुट',
                            'आवाज / मजकूर इनपुट',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: asrService.statusLabel,
                        onPressed: _runVoicePipelineDemo,
                        icon: const Icon(Icons.graphic_eq_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    asrService.statusLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notes,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: widget.tr(
                        'Try: "BP १६०/११०, मला रक्तस्राव नाही, तीव्र डोकेदुखी आहे"',
                        'उदाहरण: "BP 160/110, रक्तस्राव नहीं, तेज़ सिरदर्द"',
                        'उदाहरण: "BP १६०/११०, मला रक्तस्राव नाही, तीव्र डोकेदुखी"',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _parseNotes,
                        icon:
                            const Icon(Icons.auto_fix_high_outlined, size: 17),
                        label: Text(widget.tr(
                          'Extract suggestions',
                          'सुझाव निकालें',
                          'सूचना काढा',
                        )),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _runVoicePipelineDemo,
                        icon: const Icon(Icons.graphic_eq_rounded, size: 17),
                        label: Text(widget.tr(
                          'Voice Pipeline Demo',
                          'वॉइस पाइपलाइन डेमो',
                          'व्हॉइस पाइपलाइन डेमो',
                        )),
                      ),
                    ],
                  ),
                  if (parsed != null) ...[
                    const SizedBox(height: 12),
                    _buildParsedSuggestions(parsed!),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tr(
                      'Confirm Symptoms (20 core keys)',
                      'लक्षणों की पुष्टि करें',
                      'लक्षणे निश्चित करा',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final opt in _symptoms)
                        FilterChip(
                          avatar: Icon(opt.icon, size: 16),
                          label: Text(
                            opt.label(widget.tr),
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: selected.contains(opt.key),
                          selectedColor: AppColors.lavender,
                          onSelected: (checked) => setState(() {
                            if (checked) {
                              selected.add(opt.key);
                              confirmNoSymptoms = false;
                            } else {
                              selected.remove(opt.key);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: confirmNoSymptoms,
                    title: Text(
                      widget.tr(
                        'Confirmed: none of the listed symptoms are present',
                        'पुष्टि: इनमें से कोई लक्षण नहीं है',
                        'निश्चित: यापैकी कोणतेही लक्षण नाही',
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                    onChanged: (v) => setState(() {
                      confirmNoSymptoms = v ?? false;
                      if (confirmNoSymptoms) selected.clear();
                    }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: _assessNow,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(widget.tr(
                              'Check Risk',
                              'जोखिम जाँचें',
                              'धोका तपासा',
                            )),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: _clearAssessment,
                        child: Text(widget.tr('Clear', 'साफ़ करें', 'पुसा')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );

  Widget _buildParsedSuggestions(ParsedIntake p) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Extracted in ${p.elapsed.inMicroseconds} μs • tap positive chips to confirm:',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            if (p.mentions.isEmpty)
              Text(
                widget.tr(
                  'No known symptom phrase matched.',
                  'कोई लक्षण वाक्यांश नहीं मिला।',
                  'कोणतेही लक्षण जुळले नाहीत.',
                ),
                style: const TextStyle(fontSize: 12),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: p.mentions.map((m) {
                  final label = _symptomLabel(m.key, widget.tr);
                  final tag = m.contradictory
                      ? ' (conflicting)'
                      : m.negated
                          ? ' (NEGATED — ignored)'
                          : m.fuzzyMatched
                              ? ' (fuzzy)'
                              : '';
                  return ActionChip(
                    backgroundColor:
                        m.negated ? AppColors.greenBg : AppColors.yellowBg,
                    label: Text(
                      '$label$tag',
                      style: const TextStyle(fontSize: 11),
                    ),
                    onPressed: m.negated
                        ? null
                        : () => setState(() {
                              selected.add(m.key);
                              confirmNoSymptoms = false;
                            }),
                  );
                }).toList(),
              ),
            if (p.invalidBp) ...[
              const SizedBox(height: 8),
              Text(
                'Invalid BP reading detected: ${p.rawBpText ?? ''}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.red,
                ),
              ),
            ] else if (p.hasMeasurements) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _applyParsedMeasurements,
                icon: const Icon(Icons.input, size: 15),
                label: Text(
                  'Apply vitals: ${[
                    if (p.systolic != null) 'BP ${p.systolic}/${p.diastolic}',
                    if (p.pregnancyWeeks != null) '${p.pregnancyWeeks} wks',
                    if (p.symptomDurationDays != null)
                      '${p.symptomDurationDays}d',
                  ].join(' • ')}',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ],
        ),
      );

  Widget _buildResultPanel() {
    final current = result!;
    final red = current.tier == Tier.red;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RiskBadge(tier: current.tier, tr: widget.tr),
            const SizedBox(height: 14),
            Text(
              current.guidance,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppColors.primaryText,
              ),
            ),
            if (current.missingVitals.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.yellowBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Missing vitals (not treated as normal): ${current.missingVitals.join(', ')}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.yellow,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            if (red) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.redBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.flash_on_outlined, color: AppColors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.tr(
                          'Emergency rule matched – LLM bypassed.',
                          'आपातकालीन नियम मिला – LLM छोड़ा गया।',
                          'आपत्कालीन नियम जुळला – LLM वगळले.',
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!red && advicePayload != null) ...[
              const Divider(height: 24),
              Text(
                widget.tr(
                  'Grounded Guidance (Template Fallback)',
                  'मार्गदर्शन (स्थानीय टेम्पलेट)',
                  'मार्गदर्शन (स्थानिक टेम्पलेट)',
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              for (final tip in advicePayload!.homeCare)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $tip', style: const TextStyle(fontSize: 12)),
                ),
              if (retrievalOutcome != null &&
                  retrievalOutcome!.chunks.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: retrievalOutcome!.chunks
                      .map(
                        (c) => Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '${c.id}: ${c.topic}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (red)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.red,
                    ),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Dial 108 directly from your phone for emergency ambulance.',
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.call_outlined),
                    label: const Text('Call 108'),
                  ),
                OutlinedButton.icon(
                  onPressed: _openReferralSlip,
                  icon: const Icon(Icons.description_outlined, size: 17),
                  label: Text(widget.tr(
                    'Referral Slip (A4)',
                    'रेफरल पर्ची (A4)',
                    'रेफरल चिठ्ठी (A4)',
                  )),
                ),
                if (isAsha)
                  OutlinedButton.icon(
                    onPressed: _saveVisit,
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: Text(widget.tr(
                      'Save Visit',
                      'विज़िट सहेजें',
                      'भेट जतन करा',
                    )),
                  ),
                IconButton.outlined(
                  tooltip: ttsService.statusLabel,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(ttsService.unavailableMessage(widget.language)),
                    ),
                  ),
                  icon: const Icon(Icons.volume_up_outlined, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                widget.tr(
                  'Clinical Logic Panel (Judge Demo)',
                  'क्लिनिकल लॉजिक पैनल (डेमो)',
                  'क्लिनिकल लॉजिक पॅनेल (डेमो)',
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: AppColors.primaryDark,
                ),
              ),
              children: [
                ClinicalLogicPanel(
                  tr: widget.tr,
                  originalText: notes.text,
                  confirmedKeys: selected,
                  measurements: _measurementSummary,
                  result: current,
                  parseElapsed: parsed?.elapsed,
                  retrievalOutcome: retrievalOutcome,
                  advicePayload: advicePayload,
                  llmService: llmService,
                  asrService: asrService,
                  ttsService: ttsService,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisits() => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.tr(
                    'Patient Visit Records',
                    'रोगी विज़िट रिकॉर्ड',
                    'रुग्ण भेट नोंदी',
                  ),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              if (visits.isNotEmpty)
                TextButton.icon(
                  onPressed: () async {
                    await widget.store.deleteAllVisits();
                    if (!mounted) return;
                    setState(visits.clear);
                  },
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: Text(widget.tr('Clear all', 'सब हटाएँ', 'सर्व पुसा')),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (loadingData)
            const Center(child: CircularProgressIndicator())
          else if (storageError != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Storage error: $storageError'),
              ),
            )
          else if (visits.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  widget.tr(
                    'No saved visits yet. Complete an assessment in ASHA mode to record a visit offline.',
                    'अभी कोई विज़िट सहेजी नहीं गई।',
                    'अद्याप कोणतीही भेट जतन केलेली नाही.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.secondaryText),
                ),
              ),
            )
          else
            ...visits.map(
              (v) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${v.reference} • ${v.category}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                            RiskBadge(tier: v.tier, tr: widget.tr, compact: true),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              onPressed: () async {
                                await widget.store.deleteVisit(v.id);
                                if (!mounted) return;
                                setState(() =>
                                    visits.removeWhere((item) => item.id == v.id));
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${v.measurements} • ${v.referralStatus}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        if (v.symptoms.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            v.symptoms.join(', '),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: () => _openVisitReferralSlip(v),
                            icon: const Icon(Icons.description_outlined,
                                size: 16),
                            label: Text(
                              widget.tr(
                                'Open Referral Slip',
                                'रेफरल पर्ची खोलें',
                                'रेफरल चिठ्ठी उघडा',
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );

  Widget _buildHelp() => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            widget.tr(
              'Safety & Medical Disclaimer',
              'सुरक्षा और चिकित्सा अस्वीकरण',
              'सुरक्षा आणि वैद्यकीय अस्वीकरण',
            ),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.redBg,
                child: Icon(Icons.call_outlined, color: AppColors.red),
              ),
              title: Text(
                '108 — National Emergency Ambulance',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                'In any emergency (heavy bleeding, convulsions, severe pain, difficulty breathing), seek immediate medical care.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                widget.tr(
                  'Matru-Vaani is a maternal and adolescent health assistance and referral aid prototype built for NariYukti TechHack 2027. Rules are draft candidates pending clinician review. It does not diagnose, prescribe, or replace qualified medical care. Local AI models (Whisper & GGUF LLM) are feature-flagged and not bundled in this build; all rule evaluation and retrieval run locally offline with zero cloud APIs.',
                  'मातृ-वाणी नारीयुक्ति टेकहैक 2027 के लिए बनाया गया प्रोटोटाइप है। यह निदान या उपचार का विकल्प नहीं है। सभी नियम और खोज बिना इंटरनेट के ऑफ़लाइन चलते हैं।',
                  'मातृ-वाणी हा नारीयुक्ती टेकहॅक 2027 साठी बनवलेला प्रोटोटाइप आहे. हे निदान किंवा उपचाराचा पर्याय नाही. सर्व नियम व माहिती इंटरनेटशिवाय ऑफलाइन चालतात.',
                ),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.primaryText,
                ),
              ),
            ),
          ),
        ],
      );
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 240,
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: AppColors.primary, size: 28),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 175,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}

class _SymptomOption {
  const _SymptomOption(this.key, this.icon, this.en, this.hi, this.mr);
  final String key;
  final IconData icon;
  final String en;
  final String hi;
  final String mr;

  String label(String Function(String, String, String) tr) => tr(en, hi, mr);
}

const List<_SymptomOption> _symptoms = <_SymptomOption>[
  _SymptomOption('bleeding', Icons.water_drop_outlined, 'Heavy bleeding',
      'अधिक रक्तस्राव', 'जास्त रक्तस्राव'),
  _SymptomOption('heavyMenstrualBleeding', Icons.invert_colors_outlined,
      'Heavy period', 'अधिक माहवारी', 'जास्त पाळी'),
  _SymptomOption('severeHeadache', Icons.psychology_alt_outlined,
      'Severe headache', 'तेज़ सिरदर्द', 'तीव्र डोकेदुखी'),
  _SymptomOption('blurredVision', Icons.visibility_outlined, 'Blurred vision',
      'धुंधली दृष्टि', 'अंधुक दिसणे'),
  _SymptomOption('swelling', Icons.front_hand_outlined, 'Face/hand swelling',
      'चेहरे/हाथ में सूजन', 'चेहरा/हात सुजणे'),
  _SymptomOption('fever', Icons.thermostat_outlined, 'Fever', 'बुखार', 'ताप'),
  _SymptomOption('fainting', Icons.personal_injury_outlined,
      'Fainting / convulsions', 'बेहोशी / दौरे', 'बेशुद्धी / झटके'),
  _SymptomOption('pain', Icons.healing_outlined, 'Severe abdominal pain',
      'तेज़ पेट दर्द', 'तीव्र पोटदुखी'),
  _SymptomOption('vomiting', Icons.sick_outlined, 'Persistent vomiting',
      'लगातार उल्टी', 'सतत उलट्या'),
  _SymptomOption('breathless', Icons.air_outlined, 'Difficulty breathing',
      'सांस लेने में कठिनाई', 'श्वास घेण्यास त्रास'),
  _SymptomOption('reducedFetalMovement', Icons.child_care_outlined,
      'Reduced baby movement', 'शिशु की हलचल कम', 'बाळाची हालचाल कमी'),
  _SymptomOption('fluidLeakage', Icons.opacity_outlined, 'Fluid leakage',
      'पानी छूटना', 'पाणी जाणे'),
  _SymptomOption('dizziness', Icons.motion_photos_on_outlined, 'Dizziness',
      'चक्कर आना', 'चक्कर येणे'),
  _SymptomOption('weakness', Icons.battery_alert_outlined, 'Weakness',
      'कमजोरी', 'अशक्तपणा'),
  _SymptomOption('burningUrine', Icons.local_fire_department_outlined,
      'Burning urine', 'पेशाब में जलन', 'लघवीत जळजळ'),
  _SymptomOption('paleSkin', Icons.face_retouching_natural_outlined,
      'Pale skin', 'पीलापन', 'फिकटपणा'),
  _SymptomOption('foulDischarge', Icons.warning_outlined, 'Foul discharge',
      'बदबूदार स्राव', 'दुर्गंधीयुक्त स्राव'),
  _SymptomOption('chestPain', Icons.monitor_heart_outlined, 'Chest pain',
      'सीने में दर्द', 'छातीत दुखणे'),
  _SymptomOption('painfulPeriod', Icons.event_busy_outlined, 'Painful period',
      'माहवारी में दर्द', 'पाळीतील वेदना'),
  _SymptomOption('irregularPeriod', Icons.calendar_today_outlined,
      'Irregular period', 'अनियमित माहवारी', 'अनियमित पाळी'),
];

String _symptomLabel(String key, String Function(String, String, String) tr) =>
    _symptoms
        .firstWhere((s) => s.key == key, orElse: () => _symptoms.first)
        .label(tr);
