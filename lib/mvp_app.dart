import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'engine/intake_parser.dart';
import 'engine/risk_engine.dart';
import 'data/local_store.dart';
import 'data/visit_record.dart';

const _plum = Color(0xFF60418E);
const _plumDark = Color(0xFF342148);
const _lilac = Color(0xFFF0EAF8);
const _paper = Color(0xFFF8F7FA);
const _ink = Color(0xFF292332);
const _muted = Color(0xFF766E80);
const _line = Color(0xFFE9E4EF);

void runMatruVaani(LocalStore store) => runApp(MatruVaaniApp(store: store));

class MatruVaaniApp extends StatefulWidget {
  const MatruVaaniApp({super.key, required this.store});
  final LocalStore store;

  @override
  State<MatruVaaniApp> createState() => _MatruVaaniAppState();
}

class _MatruVaaniAppState extends State<MatruVaaniApp> {
  String language = 'English';
  String? mode;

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
          scaffoldBackgroundColor: _paper,
          colorScheme: ColorScheme.fromSeed(seedColor: _plum),
          fontFamily: 'Roboto',
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _line)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _line)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _plum, width: 1.5)),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: _line)),
          ),
        ),
        home: mode == 'exit'
            ? const _QuickExitScreen()
            : mode == null
                ? WelcomeScreen(
                    language: language,
                    tr: tr,
                    onLanguage: (value) => setState(() => language = value),
                    onContinue: () => setState(() => mode = 'select'),
                  )
                : mode == 'select'
                    ? ModeScreen(
                        tr: tr,
                        onSelect: (value) => setState(() => mode = value),
                        onBack: () => setState(() => mode = null),
                      )
                    : AppShell(
                        store: widget.store,
                        tr: tr,
                        language: language,
                        mode: mode!,
                        onLanguage: (value) => setState(() => language = value),
                        onSwitchMode: () => setState(() => mode = 'select'),
                        onQuickExit: () => setState(() => mode = 'exit'),
                      ),
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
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
        body: SafeArea(
          child: LayoutBuilder(builder: (context, box) {
            final desktop = box.maxWidth >= 900;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.all(desktop ? 36 : 20),
                  child: desktop
                      ? Row(children: [
                          Expanded(flex: 6, child: _WelcomeHero(tr: tr)),
                          const SizedBox(width: 56),
                          Expanded(
                              flex: 4,
                              child: _WelcomeActions(
                                language: language,
                                tr: tr,
                                onLanguage: onLanguage,
                                onContinue: onContinue,
                              )),
                        ])
                      : Column(
                          children: [
                            Expanded(child: _WelcomeHero(tr: tr)),
                            _WelcomeActions(
                                language: language,
                                tr: tr,
                                onLanguage: onLanguage,
                                onContinue: onContinue),
                            const SizedBox(height: 20),
                          ],
                        ),
                ),
              ),
            );
          }),
        ),
      );
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.tr});
  final String Function(String, String, String) tr;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BrandMark(),
          const SizedBox(height: 42),
          Text(tr('Your health,', 'आपका स्वास्थ्य,', 'तुमचे आरोग्य,'),
              style: const TextStyle(
                  fontSize: 44,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  color: _ink)),
          Text(tr('your voice.', 'आपकी आवाज़।', 'तुमचा आवाज.'),
              style: const TextStyle(
                  fontSize: 44,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  color: _plum)),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: Text(
                tr(
                    'A calmer way to prepare for a health conversation. Choose what you are feeling, review it, and see the demo guidance.',
                    'स्वास्थ्य संबंधी बातचीत की तैयारी का सरल तरीका। अपने लक्षण चुनें, उनकी समीक्षा करें और डेमो मार्गदर्शन देखें।',
                    'आरोग्यविषयक संवादाची तयारी करण्याचा सोपा मार्ग. लक्षणे निवडा, तपासा आणि डेमो मार्गदर्शन पहा.'),
                style:
                    const TextStyle(fontSize: 17, height: 1.6, color: _muted)),
          ),
          const SizedBox(height: 34),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFEDE5F7), Color(0xFFF7F3FB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(children: [
              Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .8),
                      borderRadius: BorderRadius.circular(24)),
                  child: const Icon(Icons.record_voice_over_rounded,
                      size: 38, color: _plum)),
              const SizedBox(width: 18),
              Expanded(
                  child: Text(
                      tr('Private by design', 'निजता को ध्यान में रखकर',
                          'गोपनीयतेचा विचार करून'),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _plumDark))),
              const Icon(Icons.favorite_rounded,
                  color: Color(0xFFB27C9F), size: 24),
            ]),
          ),
        ],
      );
}

class _WelcomeActions extends StatelessWidget {
  const _WelcomeActions({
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
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('Welcome', 'स्वागत है', 'स्वागत आहे'),
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800, color: _ink)),
              const SizedBox(height: 8),
              Text(
                  tr(
                      'Choose your language to begin.',
                      'शुरू करने के लिए भाषा चुनें।',
                      'सुरू करण्यासाठी भाषा निवडा.'),
                  style: const TextStyle(color: _muted, fontSize: 15)),
              const SizedBox(height: 24),
              _FieldLabel(tr('App language', 'ऐप की भाषा', 'अॅपची भाषा')),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _LanguageChoice(
                    label: 'मराठी',
                    value: 'Marathi',
                    current: language,
                    onTap: onLanguage),
                _LanguageChoice(
                    label: 'हिंदी',
                    value: 'Hindi',
                    current: language,
                    onTap: onLanguage),
                _LanguageChoice(
                    label: 'English',
                    value: 'English',
                    current: language,
                    onTap: onLanguage),
              ]),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: onContinue,
                  style: FilledButton.styleFrom(
                      backgroundColor: _plum,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15))),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(tr('Continue', 'आगे बढ़ें', 'पुढे चला'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(width: 10),
                        const Icon(Icons.arrow_forward_rounded, size: 19),
                      ]),
                ),
              ),
              const SizedBox(height: 18),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline, color: _muted, size: 17),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr(
                        'Prototype health information only. Not a diagnosis or a substitute for professional care.',
                        'केवल प्रोटोटाइप स्वास्थ्य जानकारी। यह निदान या पेशेवर देखभाल का विकल्प नहीं है।',
                        'फक्त प्रोटोटाइप आरोग्य माहिती. हे निदान किंवा व्यावसायिक सेवेचा पर्याय नाही.'),
                    style: const TextStyle(
                        fontSize: 12, height: 1.45, color: _muted),
                  ),
                ),
              ]),
            ],
          ),
        ),
      );
}

class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice(
      {required this.label,
      required this.value,
      required this.current,
      required this.onTap});
  final String label, value, current;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) {
    final active = current == value;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => onTap(value),
      showCheckmark: false,
      selectedColor: _lilac,
      side: BorderSide(color: active ? _plum : _line),
      labelStyle:
          TextStyle(color: active ? _plum : _ink, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}

class ModeScreen extends StatelessWidget {
  const ModeScreen(
      {super.key,
      required this.tr,
      required this.onSelect,
      required this.onBack});
  final String Function(String, String, String) tr;
  final ValueChanged<String> onSelect;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: IconButton(
                onPressed: onBack, icon: const Icon(Icons.arrow_back)),
            title: const Text('Matru-Vaani')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        tr('Choose your space', 'अपना विकल्प चुनें',
                            'तुमचा पर्याय निवडा'),
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: _ink)),
                    const SizedBox(height: 8),
                    Text(
                        tr(
                            'You can switch modes at any time.',
                            'आप किसी भी समय मोड बदल सकती हैं।',
                            'तुम्ही कधीही मोड बदलू शकता.'),
                        style: const TextStyle(color: _muted, fontSize: 15)),
                    const SizedBox(height: 28),
                    Expanded(child: LayoutBuilder(builder: (context, box) {
                      final vertical = box.maxWidth < 650;
                      final cards = [
                        _ModeChoice(
                            icon: Icons.favorite_rounded,
                            title: tr('For myself', 'मेरे लिए', 'माझ्यासाठी'),
                            description: tr(
                                'A private space to record symptoms and review simple next steps.',
                                'लक्षण दर्ज करने और अगले कदम समझने का निजी स्थान।',
                                'लक्षणे नोंदवण्यासाठी आणि पुढील पावले समजून घेण्यासाठी खाजगी जागा.'),
                            tint: const Color(0xFFF3EAF5),
                            onTap: () => onSelect('Self-Use')),
                        _ModeChoice(
                            icon: Icons.health_and_safety_rounded,
                            title: tr('ASHA worker', 'आशा कार्यकर्ता',
                                'आशा कार्यकर्ता'),
                            description: tr(
                                'A guided assessment workspace with a patient reference and session visit list.',
                                'रोगी संदर्भ और सत्र की विज़िट सूची के साथ सहायता प्राप्त मूल्यांकन।',
                                'रुग्ण संदर्भ आणि सत्रातील भेट यादीसह मार्गदर्शित मूल्यांकन.'),
                            tint: const Color(0xFFE9F1EC),
                            onTap: () => onSelect('ASHA')),
                      ];
                      return Flex(
                          direction: vertical ? Axis.vertical : Axis.horizontal,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              Expanded(child: cards[i]),
                              if (i == 0)
                                SizedBox(
                                    width: vertical ? 0 : 18,
                                    height: vertical ? 18 : 0)
                            ]
                          ]);
                    })),
                    const SizedBox(height: 18),
                    Text(
                        tr(
                            'This prototype does not replace a clinician.',
                            'यह प्रोटोटाइप चिकित्सक का विकल्प नहीं है।',
                            'हा प्रोटोटाइप डॉक्टरांचा पर्याय नाही.'),
                        style: const TextStyle(color: _muted, fontSize: 13)),
                  ]),
            ),
          ),
        ),
      );
}

class _ModeChoice extends StatelessWidget {
  const _ModeChoice(
      {required this.icon,
      required this.title,
      required this.description,
      required this.tint,
      required this.onTap});
  final IconData icon;
  final String title, description;
  final Color tint;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _line)),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        color: tint, borderRadius: BorderRadius.circular(20)),
                    child: Icon(icon, color: _plum, size: 32)),
                const SizedBox(height: 24),
                Text(title,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: _ink)),
                const SizedBox(height: 10),
                Text(description,
                    style: const TextStyle(
                        fontSize: 16, height: 1.55, color: _muted)),
                const SizedBox(height: 26),
                const Row(children: [
                  Text('Open workspace',
                      style:
                          TextStyle(color: _plum, fontWeight: FontWeight.w700)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, color: _plum, size: 18)
                ]),
              ]),
        ),
      );
}

class AppShell extends StatefulWidget {
  const AppShell(
      {super.key,
      required this.tr,
      required this.store,
      required this.language,
      required this.mode,
      required this.onLanguage,
      required this.onSwitchMode,
      required this.onQuickExit});
  final String Function(String, String, String) tr;
  final LocalStore store;
  final String language, mode;
  final ValueChanged<String> onLanguage;
  final VoidCallback onSwitchMode, onQuickExit;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int page = 0;
  final Set<String> selected = {};
  final TextEditingController reference = TextEditingController();
  final TextEditingController systolic = TextEditingController();
  final TextEditingController diastolic = TextEditingController();
  final TextEditingController weeks = TextEditingController();
  final TextEditingController notes = TextEditingController();
  final List<VisitRecord> visits = [];
  RiskResult? result;
  ParsedIntake? parsed;
  Duration? ruleDuration;
  bool loadingVisits = true;
  String? databaseError;

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    try {
      final saved = await widget.store.listVisits();
      if (!mounted) return;
      setState(() {
        visits
          ..clear()
          ..addAll(saved);
        loadingVisits = false;
        databaseError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        loadingVisits = false;
        databaseError = error.toString();
      });
    }
  }

  Future<void> _deleteVisit(String id) async {
    await widget.store.deleteVisit(id);
    if (!mounted) return;
    setState(() => visits.removeWhere((visit) => visit.id == id));
  }

  Future<void> _deleteAllVisits() async {
    await widget.store.deleteAllVisits();
    if (!mounted) return;
    setState(visits.clear);
  }

  @override
  void dispose() {
    reference.dispose();
    systolic.dispose();
    diastolic.dispose();
    weeks.dispose();
    notes.dispose();
    super.dispose();
  }

  void assessNow() {
    final stopwatch = Stopwatch()..start();
    final assessment = assess(selected);
    stopwatch.stop();
    setState(() {
      result = assessment;
      ruleDuration = stopwatch.elapsed;
    });
  }

  void parseNotes() => setState(() => parsed = parseIntake(notes.text));

  void confirmMention(String key) => setState(() {
        selected.add(key);
        result = null;
      });

  void useParsedMeasurements() {
    final intake = parsed;
    if (intake == null) return;
    setState(() {
      if (intake.systolic != null) systolic.text = '${intake.systolic}';
      if (intake.diastolic != null) diastolic.text = '${intake.diastolic}';
      if (intake.pregnancyWeeks != null) {
        weeks.text = '${intake.pregnancyWeeks}';
      }
    });
  }

  String get measurementSummary {
    final values = <String>[];
    if (systolic.text.trim().isNotEmpty || diastolic.text.trim().isNotEmpty) {
      values.add(
          'BP ${systolic.text.trim().isEmpty ? '—' : systolic.text.trim()}/${diastolic.text.trim().isEmpty ? '—' : diastolic.text.trim()} mmHg');
    }
    if (weeks.text.trim().isNotEmpty) values.add('${weeks.text.trim()} weeks');
    return values.isEmpty ? 'Not entered' : values.join(' • ');
  }

  Future<void> saveVisit() async {
    final current = result;
    if (current == null) return;
    final date = DateTime.now();
    final record = VisitRecord(
      id: date.microsecondsSinceEpoch.toString(),
      reference: reference.text.trim().isEmpty
          ? 'No reference ID'
          : reference.text.trim(),
      date: date,
      tier: current.tier,
      symptoms: selected.map((key) => _symptomLabel(key, widget.tr)).toList(),
      measurements: measurementSummary,
      summary: current.guidance,
    );
    try {
      await widget.store.saveVisit(record);
      if (!mounted) return;
      setState(() {
        visits.insert(0, record);
        page = 2;
        databaseError = null;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Could not save visit on this device: $error')));
    }
  }

  void clearAssessment() => setState(() {
        selected.clear();
        result = null;
        ruleDuration = null;
        notes.clear();
        parsed = null;
        systolic.clear();
        diastolic.clear();
        weeks.clear();
        reference.clear();
        page = 1;
      });

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 1040;
        return Scaffold(
          body: Row(children: [
            if (wide)
              _DesktopSidebar(
                page: page,
                asha: widget.mode == 'ASHA',
                tr: widget.tr,
                onPage: (value) => setState(() => page = value),
                onMode: widget.onSwitchMode,
              ),
            Expanded(
              child: Column(children: [
                _TopBar(
                  tr: widget.tr,
                  language: widget.language,
                  asha: widget.mode == 'ASHA',
                  onLanguage: widget.onLanguage,
                  onMode: widget.onSwitchMode,
                  onExit: widget.onQuickExit,
                ),
                Expanded(child: _pageBody(wide)),
              ]),
            ),
          ]),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: page,
                  onDestinationSelected: (value) =>
                      setState(() => page = value),
                  destinations: [
                    NavigationDestination(
                        icon: const Icon(Icons.space_dashboard_outlined),
                        label: widget.tr('Home', 'होम', 'मुख्य')),
                    NavigationDestination(
                        icon: const Icon(Icons.add_circle_outline),
                        label: widget.tr('Assess', 'जाँच', 'तपासणी')),
                    NavigationDestination(
                        icon: const Icon(Icons.folder_open_outlined),
                        label: widget.tr('Visits', 'विज़िट', 'भेटी')),
                    NavigationDestination(
                        icon: const Icon(Icons.help_outline),
                        label: widget.tr('Help', 'मदद', 'मदत')),
                  ],
                ),
        );
      });

  Widget _pageBody(bool wide) {
    final tr = widget.tr;
    final content = switch (page) {
      1 => _AssessmentPage(
          tr: tr,
          asha: widget.mode == 'ASHA',
          selected: selected,
          result: result,
          measurements: measurementSummary,
          ruleDuration: ruleDuration,
          reference: reference,
          systolic: systolic,
          diastolic: diastolic,
          weeks: weeks,
          notes: notes,
          parsed: parsed,
          onToggle: (key, active) => setState(() {
            if (active) {
              selected.add(key);
            } else {
              selected.remove(key);
            }
            result = null;
            ruleDuration = null;
          }),
          onNotesChanged: () => setState(() {
            parsed = null;
            result = null;
            ruleDuration = null;
          }),
          onParseText: parseNotes,
          onConfirmMention: confirmMention,
          onUseParsedMeasurements: useParsedMeasurements,
          onAssess: assessNow,
          onClear: clearAssessment,
          onSaveVisit: saveVisit,
        ),
      2 => _VisitsPage(
          tr: tr,
          visits: visits,
          loading: loadingVisits,
          error: databaseError,
          storageLabel: widget.store.storageLabel,
          persistent: widget.store.persistent,
          onDeleteVisit: _deleteVisit,
          onDeleteAll: _deleteAllVisits,
        ),
      3 => _HelpPage(
          tr: tr,
          storageLabel: widget.store.storageLabel,
          persistent: widget.store.persistent,
        ),
      _ => _DashboardPage(
          tr: tr,
          asha: widget.mode == 'ASHA',
          visits: visits,
          storageLabel: widget.store.storageLabel,
          persistent: widget.store.persistent,
          onAssess: () => setState(() => page = 1),
          onVisits: () => setState(() => page = 2),
          onHelp: () => setState(() => page = 3),
        ),
    };
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1440),
        child: content,
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar(
      {required this.page,
      required this.asha,
      required this.tr,
      required this.onPage,
      required this.onMode});
  final int page;
  final bool asha;
  final String Function(String, String, String) tr;
  final ValueChanged<int> onPage;
  final VoidCallback onMode;
  @override
  Widget build(BuildContext context) => Container(
        width: 248,
        decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(right: BorderSide(color: _line))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 24, 14, 18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _BrandMark(compact: true),
            const SizedBox(height: 38),
            Text(tr('WORKSPACE', 'कार्यस्थान', 'कार्यस्थळ'),
                style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                    color: _muted)),
            const SizedBox(height: 10),
            _NavItem(
                icon: Icons.space_dashboard_outlined,
                label: tr('Overview', 'अवलोकन', 'आढावा'),
                active: page == 0,
                onTap: () => onPage(0)),
            _NavItem(
                icon: Icons.add_circle_outline,
                label: tr('New assessment', 'नई जाँच', 'नवीन तपासणी'),
                active: page == 1,
                onTap: () => onPage(1)),
            _NavItem(
                icon: Icons.folder_open_outlined,
                label: tr('Visit records', 'विज़िट रिकॉर्ड', 'भेट नोंदी'),
                active: page == 2,
                onTap: () => onPage(2)),
            _NavItem(
                icon: Icons.menu_book_outlined,
                label: tr(
                    'Help & safety', 'सहायता और सुरक्षा', 'मदत आणि सुरक्षितता'),
                active: page == 3,
                onTap: () => onPage(3)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: _paper, borderRadius: BorderRadius.circular(16)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.offline_bolt_outlined, size: 17, color: _plum),
                      SizedBox(width: 7),
                      Text('DEMO MODE',
                          style: TextStyle(
                              fontSize: 10,
                              letterSpacing: .7,
                              fontWeight: FontWeight.w800,
                              color: _plum))
                    ]),
                    const SizedBox(height: 8),
                    Text(
                        tr(
                            'Manual assessment works locally. Voice and AI models are not connected.',
                            'मैन्युअल जाँच स्थानीय रूप से काम करती है। आवाज़ और AI मॉडल जुड़े नहीं हैं।',
                            'मॅन्युअल तपासणी स्थानिकरीत्या चालते. आवाज आणि AI मॉडेल जोडलेले नाहीत.'),
                        style: const TextStyle(
                            fontSize: 12, height: 1.45, color: _muted)),
                  ]),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
                onPressed: onMode,
                icon: const Icon(Icons.swap_horiz),
                label: Text(asha
                    ? tr('Switch to Self-Use', 'स्वयं उपयोग पर जाएँ',
                        'स्वतःसाठी बदला')
                    : tr('Switch mode', 'मोड बदलें', 'मोड बदला'))),
          ]),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.active,
      required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: ListTile(
          onTap: onTap,
          selected: active,
          selectedTileColor: _lilac,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          leading: Icon(icon, size: 21, color: active ? _plum : _muted),
          title: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? _plum : _muted)),
          dense: true,
          minLeadingWidth: 18,
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar(
      {required this.tr,
      required this.language,
      required this.asha,
      required this.onLanguage,
      required this.onMode,
      required this.onExit});
  final String Function(String, String, String) tr;
  final String language;
  final bool asha;
  final ValueChanged<String> onLanguage;
  final VoidCallback onMode, onExit;
  @override
  Widget build(BuildContext context) => Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: _line))),
        child: Row(children: [
          if (MediaQuery.sizeOf(context).width < 1040) ...[
            const _BrandMark(compact: true),
            const Spacer(),
          ] else ...[
            Text(
                asha
                    ? tr('ASHA workspace', 'आशा कार्यस्थान', 'आशा कार्यस्थळ')
                    : tr('Self-Use space', 'निजी स्वास्थ्य स्थान',
                        'स्वतःसाठी आरोग्य'),
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: _ink)),
            const Spacer(),
          ],
          _LanguageMenu(language: language, onChanged: onLanguage),
          const SizedBox(width: 10),
          Tooltip(
              message: tr('Switch mode', 'मोड बदलें', 'मोड बदला'),
              child: IconButton(
                  onPressed: onMode,
                  icon: const Icon(Icons.swap_horiz_rounded, color: _muted))),
          const SizedBox(width: 4),
          Tooltip(
              message:
                  tr('Quick exit', 'त्वरित बाहर निकलें', 'त्वरित बाहेर पडा'),
              child: IconButton(
                  onPressed: onExit,
                  icon: const Icon(Icons.close_rounded,
                      color: Color(0xFF9A526C)))),
        ]),
      );
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({required this.language, required this.onChanged});
  final String language;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
        tooltip: 'Language',
        onSelected: onChanged,
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'Marathi', child: Text('मराठी')),
          PopupMenuItem(value: 'Hindi', child: Text('हिंदी')),
          PopupMenuItem(value: 'English', child: Text('English'))
        ],
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
                color: _paper, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.language, size: 18, color: _plum),
              const SizedBox(width: 7),
              Text(
                  switch (language) {
                    'Marathi' => 'मराठी',
                    'Hindi' => 'हिंदी',
                    _ => 'English'
                  },
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              const Icon(Icons.expand_more, size: 18)
            ])),
      );
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage(
      {required this.tr,
      required this.asha,
      required this.visits,
      required this.storageLabel,
      required this.persistent,
      required this.onAssess,
      required this.onVisits,
      required this.onHelp});
  final String Function(String, String, String) tr;
  final bool asha;
  final List<VisitRecord> visits;
  final String storageLabel;
  final bool persistent;
  final VoidCallback onAssess, onVisits, onHelp;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 850;
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 34 : 18),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        asha
                            ? tr(
                                'Good day, health worker',
                                'नमस्ते, स्वास्थ्य कार्यकर्ता',
                                'नमस्कार, आरोग्य सेविका')
                            : tr(
                                'Good day. Let’s start with you.',
                                'नमस्ते। शुरुआत आपकी बात से करें।',
                                'नमस्कार. तुमच्यापासून सुरुवात करूया.'),
                        style: TextStyle(
                            fontSize: wide ? 29 : 24,
                            fontWeight: FontWeight.w800,
                            color: _ink)),
                    const SizedBox(height: 8),
                    Text(
                        tr(
                            'A simple place to prepare for a health conversation.',
                            'स्वास्थ्य संबंधी बातचीत की तैयारी के लिए एक सरल स्थान।',
                            'आरोग्यविषयक संवादाची तयारी करण्यासाठी एक सोपी जागा.'),
                        style: const TextStyle(color: _muted, fontSize: 15)),
                  ])),
              if (wide) const _DemoBadge(),
            ]),
            const SizedBox(height: 26),
            _StartBanner(tr: tr, asha: asha, onTap: onAssess),
            const SizedBox(height: 22),
            if (wide)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    flex: 6,
                    child: _OverviewCard(
                        tr: tr,
                        asha: asha,
                        visits: visits,
                        onVisits: onVisits,
                        onHelp: onHelp)),
                const SizedBox(width: 18),
                Expanded(
                    flex: 5,
                    child: _PrivacyCard(
                        tr: tr,
                        storageLabel: storageLabel,
                        persistent: persistent)),
              ])
            else ...[
              _OverviewCard(
                  tr: tr,
                  asha: asha,
                  visits: visits,
                  onVisits: onVisits,
                  onHelp: onHelp),
              const SizedBox(height: 14),
              _PrivacyCard(
                  tr: tr, storageLabel: storageLabel, persistent: persistent),
            ],
          ]),
        );
      });
}

class _StartBanner extends StatelessWidget {
  const _StartBanner(
      {required this.tr, required this.asha, required this.onTap});
  final String Function(String, String, String) tr;
  final bool asha;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [_plumDark, _plum],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(24)),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                    asha
                        ? tr(
                            'Start a guided assessment',
                            'मार्गदर्शित जाँच शुरू करें',
                            'मार्गदर्शित तपासणी सुरू करा')
                        : tr(
                            'Tell us how you feel',
                            'बताइए, आप कैसा महसूस कर रही हैं',
                            'तुम्हाला कसे वाटते ते सांगा'),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                    tr(
                        'Choose symptoms manually. Review your selections before seeing demo rules.',
                        'लक्षण मैन्युअल रूप से चुनें। डेमो नियम देखने से पहले चयन की समीक्षा करें।',
                        'लक्षणे स्वतः निवडा. डेमो नियम पाहण्यापूर्वी निवडी तपासा.'),
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: .82),
                        height: 1.45)),
                const SizedBox(height: 18),
                FilledButton.icon(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _plumDark),
                    icon: const Icon(Icons.add_rounded),
                    label:
                        Text(tr('New assessment', 'नई जाँच', 'नवीन तपासणी'))),
              ])),
          if (MediaQuery.sizeOf(context).width >= 720) ...[
            const SizedBox(width: 28),
            Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    shape: BoxShape.circle),
                child: const Icon(Icons.volunteer_activism_rounded,
                    size: 48, color: Colors.white)),
          ],
        ]),
      );
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard(
      {required this.tr,
      required this.asha,
      required this.visits,
      required this.onVisits,
      required this.onHelp});
  final String Function(String, String, String) tr;
  final bool asha;
  final List<VisitRecord> visits;
  final VoidCallback onVisits, onHelp;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(21),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Your workspace', 'आपका स्थान', 'तुमचे कार्यक्षेत्र'),
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 15),
            _ActionRow(
                icon: Icons.folder_open_outlined,
                title: asha
                    ? tr('Session visits', 'सत्र विज़िट', 'सत्रातील भेटी')
                    : tr('Your privacy', 'आपकी निजता', 'तुमची गोपनीयता'),
                detail: asha
                    ? tr(
                        '${visits.length} visit(s) saved on this device',
                        'इस डिवाइस पर ${visits.length} विज़िट सहेजी गईं',
                        'या उपकरणावर ${visits.length} भेटी जतन')
                    : tr(
                        'No health history is stored by Self-Use mode.',
                        'स्वयं उपयोग मोड स्वास्थ्य इतिहास सहेजता नहीं है।',
                        'स्वतःसाठी मोड आरोग्य इतिहास साठवत नाही.'),
                onTap: asha ? onVisits : onHelp),
            const Divider(height: 24),
            _ActionRow(
                icon: Icons.shield_outlined,
                title: tr('Demo rules', 'डेमो नियम', 'डेमो नियम'),
                detail: tr(
                    'Illustrative only; not clinician-reviewed.',
                    'केवल उदाहरण; चिकित्सक द्वारा समीक्षा नहीं।',
                    'फक्त उदाहरण; डॉक्टरांनी तपासलेले नाहीत.'),
                onTap: onHelp),
          ])));
}

class _ActionRow extends StatelessWidget {
  const _ActionRow(
      {required this.icon,
      required this.title,
      required this.detail,
      required this.onTap});
  final IconData icon;
  final String title, detail;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: _lilac, borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, size: 21, color: _plum)),
            const SizedBox(width: 13),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: _ink)),
                  const SizedBox(height: 3),
                  Text(detail,
                      style: const TextStyle(fontSize: 12, color: _muted))
                ])),
            const Icon(Icons.chevron_right, color: _muted)
          ])));
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard(
      {required this.tr, required this.storageLabel, required this.persistent});
  final String Function(String, String, String) tr;
  final String storageLabel;
  final bool persistent;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(21),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.lock_outline_rounded, color: _plum),
              const SizedBox(width: 9),
              Text(
                  tr('What this demo does', 'इस डेमो की जानकारी',
                      'या डेमोबद्दल'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800, color: _ink))
            ]),
            const SizedBox(height: 12),
            Text(
                tr(
                    'Manual symptom selection and demo rules run locally. ASHA visits use $storageLabel${persistent ? '' : ' (temporary)'}. They are not encrypted. Voice recognition, local AI, and verified facilities are not connected.',
                    'मैन्युअल लक्षण चयन और डेमो नियम स्थानीय रूप से चलते हैं। आशा विज़िट $storageLabel में हैं${persistent ? '' : ' (अस्थायी)'}। वे एन्क्रिप्ट नहीं हैं। आवाज़ पहचान, स्थानीय AI और सत्यापित केंद्र जुड़े नहीं हैं।',
                    'मॅन्युअल लक्षण निवड आणि डेमो नियम स्थानिकरीत्या चालतात. आशा भेटी $storageLabel मध्ये आहेत${persistent ? '' : ' (तात्पुरत्या)'}; त्या एन्क्रिप्ट नाहीत. आवाज ओळख, स्थानिक AI व पडताळलेली केंद्रे जोडलेली नाहीत.'),
                style:
                    const TextStyle(color: _muted, height: 1.55, fontSize: 13)),
          ])));
}

class _AssessmentPage extends StatelessWidget {
  const _AssessmentPage(
      {required this.tr,
      required this.asha,
      required this.selected,
      required this.result,
      required this.measurements,
      required this.ruleDuration,
      required this.reference,
      required this.systolic,
      required this.diastolic,
      required this.weeks,
      required this.notes,
      required this.parsed,
      required this.onToggle,
      required this.onNotesChanged,
      required this.onParseText,
      required this.onConfirmMention,
      required this.onUseParsedMeasurements,
      required this.onAssess,
      required this.onClear,
      required this.onSaveVisit});
  final String Function(String, String, String) tr;
  final bool asha;
  final Set<String> selected;
  final RiskResult? result;
  final String measurements;
  final Duration? ruleDuration;
  final TextEditingController reference, systolic, diastolic, weeks, notes;
  final ParsedIntake? parsed;
  final void Function(String, bool) onToggle;
  final VoidCallback onNotesChanged, onParseText, onUseParsedMeasurements;
  final ValueChanged<String> onConfirmMention;
  final VoidCallback onAssess, onClear, onSaveVisit;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 900;
        final form = _AssessmentForm(
            tr: tr,
            asha: asha,
            selected: selected,
            reference: reference,
            systolic: systolic,
            diastolic: diastolic,
            weeks: weeks,
            notes: notes,
            parsed: parsed,
            onToggle: onToggle,
            onNotesChanged: onNotesChanged,
            onParseText: onParseText,
            onConfirmMention: onConfirmMention,
            onUseParsedMeasurements: onUseParsedMeasurements,
            onAssess: onAssess,
            onClear: onClear);
        final resultPanel = result == null
            ? _BeforeResultCard(tr: tr)
            : _ResultPanel(
                tr: tr,
                result: result!,
                selected: selected,
                measurements: measurements,
                originalText: notes.text,
                ruleDuration: ruleDuration,
                asha: asha,
                onSaveVisit: onSaveVisit);
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 30 : 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _PageHeading(
                title: tr('New assessment', 'नई जाँच', 'नवीन तपासणी'),
                subtitle: tr(
                    'Select what is known. Missing information stays unknown.',
                    'जो जानकारी उपलब्ध है उसे चुनें। अनुपलब्ध जानकारी अज्ञात रहेगी।',
                    'माहित असलेली माहिती निवडा. नसलेली माहिती अज्ञात राहील.')),
            const SizedBox(height: 22),
            if (wide)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 7, child: form),
                const SizedBox(width: 18),
                Expanded(flex: 4, child: resultPanel)
              ])
            else ...[form, const SizedBox(height: 16), resultPanel],
          ]),
        );
      });
}

class _AssessmentForm extends StatelessWidget {
  const _AssessmentForm(
      {required this.tr,
      required this.asha,
      required this.selected,
      required this.reference,
      required this.systolic,
      required this.diastolic,
      required this.weeks,
      required this.notes,
      required this.parsed,
      required this.onToggle,
      required this.onNotesChanged,
      required this.onParseText,
      required this.onConfirmMention,
      required this.onUseParsedMeasurements,
      required this.onAssess,
      required this.onClear});
  final String Function(String, String, String) tr;
  final bool asha;
  final Set<String> selected;
  final TextEditingController reference, systolic, diastolic, weeks, notes;
  final ParsedIntake? parsed;
  final void Function(String, bool) onToggle;
  final VoidCallback onNotesChanged, onParseText, onUseParsedMeasurements;
  final ValueChanged<String> onConfirmMention;
  final VoidCallback onAssess, onClear;
  @override
  Widget build(BuildContext context) => Column(children: [
        if (asha) ...[
          _FormCard(
              title: tr('Visit details', 'विज़िट विवरण', 'भेट तपशील'),
              icon: Icons.badge_outlined,
              child: TextField(
                  controller: reference,
                  onChanged: (_) => onNotesChanged(),
                  decoration: InputDecoration(
                      labelText: tr(
                          'Patient reference ID (optional)',
                          'रोगी संदर्भ ID (वैकल्पिक)',
                          'रुग्ण संदर्भ ID (ऐच्छिक)'),
                      prefixIcon: const Icon(Icons.tag_outlined)))),
          const SizedBox(height: 14),
        ],
        _FormCard(
            title: tr('Symptoms', 'लक्षण', 'लक्षणे'),
            icon: Icons.healing_outlined,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  tr(
                      'Tap every symptom the person reports.',
                      'रोगी द्वारा बताए गए सभी लक्षण चुनें।',
                      'व्यक्तीने सांगितलेली सर्व लक्षणे निवडा.'),
                  style: const TextStyle(color: _muted, fontSize: 13)),
              const SizedBox(height: 14),
              Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _symptoms
                      .map((s) => FilterChip(
                          avatar: Icon(s.icon,
                              size: 18,
                              color: selected.contains(s.key) ? _plum : _muted),
                          label: Text(s.label(tr)),
                          selected: selected.contains(s.key),
                          onSelected: (value) => onToggle(s.key, value),
                          showCheckmark: false,
                          selectedColor: _lilac,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                              color: selected.contains(s.key) ? _plum : _line),
                          labelStyle: TextStyle(
                              fontSize: 13,
                              color: selected.contains(s.key) ? _plum : _ink,
                              fontWeight: selected.contains(s.key)
                                  ? FontWeight.w700
                                  : FontWeight.w500)))
                      .toList()),
              const SizedBox(height: 13),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                    color: _paper, borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  const Icon(Icons.mic_none_rounded, size: 18, color: _muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        tr(
                            'Voice input is planned; the offline speech model is not connected in this demo.',
                            'आवाज़ इनपुट प्रस्तावित है; इस डेमो में ऑफलाइन वाक् मॉडल जुड़ा नहीं है।',
                            'आवाज इनपुट नियोजित आहे; या डेमोमध्ये ऑफलाइन आवाज मॉडेल जोडलेले नाही.'),
                        style: const TextStyle(fontSize: 11, color: _muted)),
                  ),
                ]),
              ),
            ])),
        const SizedBox(height: 14),
        _FormCard(
            title: tr('Measurements', 'माप', 'मोजमाप'),
            icon: Icons.monitor_heart_outlined,
            trailing: tr('Optional', 'वैकल्पिक', 'ऐच्छिक'),
            child: LayoutBuilder(builder: (context, box) {
              final small = box.maxWidth < 520;
              final fields = [
                _NumberField(
                    controller: systolic,
                    label: tr('Systolic BP', 'सिस्टोलिक BP', 'सिस्टोलिक BP'),
                    suffix: 'mmHg',
                    onChanged: (_) => onNotesChanged()),
                _NumberField(
                    controller: diastolic,
                    label: tr('Diastolic BP', 'डायस्टोलिक BP', 'डायस्टोलिक BP'),
                    suffix: 'mmHg',
                    onChanged: (_) => onNotesChanged()),
                _NumberField(
                    controller: weeks,
                    label: tr('Pregnancy', 'गर्भावस्था', 'गर्भावस्था'),
                    suffix: tr('weeks', 'सप्ताह', 'आठवडे'),
                    onChanged: (_) => onNotesChanged()),
              ];
              return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: fields
                      .map((field) => SizedBox(
                          width: small ? box.maxWidth : (box.maxWidth - 24) / 3,
                          child: field))
                      .toList());
            })),
        const SizedBox(height: 14),
        _FormCard(
            title: tr('Additional notes', 'अतिरिक्त जानकारी', 'अतिरिक्त नोंदी'),
            icon: Icons.notes_rounded,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(
                  controller: notes,
                  onChanged: (_) => onNotesChanged(),
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                      hintText: tr(
                          'Paste a transcript or add notes',
                          'ट्रांसक्रिप्ट लिखें या नोट जोड़ें',
                          'उच्चार मजकूर किंवा नोंद लिहा'))),
              const SizedBox(height: 8),
              Text(
                  tr(
                      'Text is only scanned for suggestions after you press Extract. Confirm each suggestion before assessment.',
                      'एक्सट्रैक्ट दबाने के बाद ही टेक्स्ट से सुझाव खोजे जाते हैं। जाँच से पहले हर सुझाव की पुष्टि करें।',
                      'Extract दाबल्यानंतरच मजकुरातून सूचना शोधल्या जातात. तपासणीपूर्वी प्रत्येक सूचना निश्चित करा.'),
                  style: const TextStyle(fontSize: 11, color: _muted)),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: onParseText,
                  icon: const Icon(Icons.manage_search_rounded, size: 18),
                  label: Text(
                      tr('Extract suggestions', 'सुझाव खोजें', 'सूचना शोधा')),
                ),
              ),
              if (parsed != null) ...[
                const SizedBox(height: 8),
                _ParsedSuggestions(
                  parsed: parsed!,
                  tr: tr,
                  selected: selected,
                  onConfirmMention: onConfirmMention,
                  onUseMeasurements: onUseParsedMeasurements,
                ),
              ],
            ])),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: FilledButton.icon(
                  onPressed: onAssess,
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(
                      tr(
                          'Review and check demo rules',
                          'समीक्षा करें और डेमो नियम देखें',
                          'तपासून डेमो नियम पहा'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  style: FilledButton.styleFrom(
                      backgroundColor: _plum,
                      padding: const EdgeInsets.symmetric(vertical: 15)))),
          const SizedBox(width: 10),
          OutlinedButton(
              onPressed: onClear,
              style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 17),
                  side: const BorderSide(color: _line)),
              child: Text(tr('Clear', 'साफ़ करें', 'पुसून टाका')))
        ]),
      ]);
}

class _FormCard extends StatelessWidget {
  const _FormCard(
      {required this.title,
      required this.icon,
      required this.child,
      this.trailing});
  final String title;
  final IconData icon;
  final Widget child;
  final String? trailing;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(19),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, color: _plum, size: 20),
              const SizedBox(width: 9),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: _ink))),
              if (trailing != null)
                Text(trailing!,
                    style: const TextStyle(color: _muted, fontSize: 12))
            ]),
            const SizedBox(height: 15),
            child
          ])));
}

class _NumberField extends StatelessWidget {
  const _NumberField(
      {required this.controller,
      required this.label,
      required this.suffix,
      this.onChanged});
  final TextEditingController controller;
  final String label, suffix;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, suffixText: suffix));
}

class _ParsedSuggestions extends StatelessWidget {
  const _ParsedSuggestions({
    required this.parsed,
    required this.tr,
    required this.selected,
    required this.onConfirmMention,
    required this.onUseMeasurements,
  });

  final ParsedIntake parsed;
  final String Function(String, String, String) tr;
  final Set<String> selected;
  final ValueChanged<String> onConfirmMention;
  final VoidCallback onUseMeasurements;

  @override
  Widget build(BuildContext context) {
    final hasAny = parsed.mentions.isNotEmpty || parsed.hasMeasurements;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F2FA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6DCEE)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            tr('Review extracted suggestions', 'निकाले गए सुझाव जाँचें',
                'काढलेल्या सूचना तपासा'),
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w800, color: _plumDark)),
        const SizedBox(height: 5),
        if (!hasAny)
          Text(
              tr(
                  'No known symptom or measurement pattern found. You can still choose symptoms manually.',
                  'पहचाना हुआ लक्षण या माप नहीं मिला। आप लक्षण मैन्युअल रूप से चुन सकती हैं।',
                  'ओळखलेले लक्षण किंवा मोजमाप सापडले नाही. तरीही लक्षणे स्वतः निवडू शकता.'),
              style: const TextStyle(fontSize: 12, color: _muted))
        else ...[
          if (parsed.mentions.isNotEmpty)
            Wrap(
                spacing: 7,
                runSpacing: 5,
                children: parsed.mentions.map((mention) {
                  final added = selected.contains(mention.key);
                  final label = _symptomLabel(mention.key, tr);
                  return ActionChip(
                    avatar: Icon(
                        mention.negated
                            ? Icons.remove_circle_outline
                            : added
                                ? Icons.check_circle_outline
                                : Icons.add_circle_outline,
                        size: 17,
                        color: mention.negated ? _muted : _plum),
                    label: Text(
                        mention.contradictory
                            ? '$label • ${tr('conflicting; clarify', 'विरोधी जानकारी; स्पष्ट करें', 'विरोधी माहिती; स्पष्ट करा')}'
                            : mention.negated
                                ? '$label • ${tr('negated; not added', 'नकारा गया; नहीं जोड़ा', 'नकारले; जोडले नाही')}'
                                : added
                                    ? '$label • ${tr('confirmed', 'पुष्टि हुई', 'निश्चित')}'
                                    : '$label • ${tr('review', 'जाँचें', 'तपासा')}',
                        style: const TextStyle(fontSize: 11)),
                    onPressed: mention.negated || mention.contradictory || added
                        ? null
                        : () => onConfirmMention(mention.key),
                    backgroundColor: Colors.white,
                  );
                }).toList()),
          if (parsed.systolic != null || parsed.pregnancyWeeks != null) ...[
            const SizedBox(height: 8),
            Text(
                [
                  if (parsed.systolic != null)
                    'BP ${parsed.systolic}/${parsed.diastolic} mmHg',
                  if (parsed.pregnancyWeeks != null)
                    '${parsed.pregnancyWeeks} ${tr('weeks', 'सप्ताह', 'आठवडे')}',
                ].join(' • '),
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: _ink)),
            Text(
                tr(
                    'Check these values before using them.',
                    'इन मानों का उपयोग करने से पहले जाँचें।',
                    'हे आकडे वापरण्यापूर्वी तपासा.'),
                style: const TextStyle(fontSize: 11, color: _muted)),
            TextButton.icon(
                onPressed: onUseMeasurements,
                icon: const Icon(Icons.download_done_outlined, size: 17),
                label: Text(tr('Copy values to fields', 'मान फ़ील्ड में भरें',
                    'मोजमापे भरा'))),
          ],
        ],
      ]),
    );
  }
}

class _BeforeResultCard extends StatelessWidget {
  const _BeforeResultCard({required this.tr});
  final String Function(String, String, String) tr;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(22),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: _lilac, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.fact_check_outlined, color: _plum)),
            const SizedBox(height: 16),
            Text(
                tr('Your review appears here', 'आपकी समीक्षा यहाँ दिखेगी',
                    'तुमची तपासणी येथे दिसेल'),
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 8),
            Text(
                tr(
                    'Select symptoms and measurements, then review the demo result.',
                    'लक्षण और माप चुनें, फिर डेमो परिणाम देखें।',
                    'लक्षणे आणि मोजमाप निवडा, मग डेमो निकाल पहा.'),
                style: const TextStyle(color: _muted, height: 1.5)),
            const SizedBox(height: 16),
            const _DemoBadge()
          ])));
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel(
      {required this.tr,
      required this.result,
      required this.selected,
      required this.measurements,
      required this.originalText,
      required this.ruleDuration,
      required this.asha,
      required this.onSaveVisit});
  final String Function(String, String, String) tr;
  final RiskResult result;
  final Set<String> selected;
  final String measurements;
  final String originalText;
  final Duration? ruleDuration;
  final bool asha;
  final VoidCallback onSaveVisit;
  @override
  Widget build(BuildContext context) {
    final red = result.tier == Tier.red;
    final color = red ? const Color(0xFFB73543) : const Color(0xFF936012);
    final background = red ? const Color(0xFFFFF0F0) : const Color(0xFFFFF7E9);
    final title = red
        ? tr('DEMO RED FLAG', 'डेमो लाल संकेत', 'डेमो लाल संकेत')
        : result.tier == Tier.unknown
            ? tr('More information needed', 'अधिक जानकारी चाहिए',
                'अधिक माहिती आवश्यक')
            : tr('Assessment advised', 'जाँच की सलाह', 'तपासणीचा सल्ला');
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(21),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(11)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(red ? Icons.emergency_outlined : Icons.info_outline,
                        size: 18, color: color),
                    const SizedBox(width: 7),
                    Text(title,
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 13))
                  ])),
              const SizedBox(height: 16),
              Text(result.guidance,
                  style:
                      const TextStyle(fontSize: 15, height: 1.5, color: _ink)),
              const SizedBox(height: 18),
              Text(tr('Selected symptoms', 'चुने हुए लक्षण', 'निवडलेली लक्षणे'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: _muted)),
              const SizedBox(height: 8),
              if (selected.isEmpty)
                Text(
                    tr('No symptom selected', 'कोई लक्षण नहीं चुना',
                        'लक्षण निवडलेले नाही'),
                    style: const TextStyle(fontSize: 13, color: _muted))
              else
                Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: selected
                        .map((key) => Chip(
                            label: Text(_symptomLabel(key, tr),
                                style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: _paper,
                            side: BorderSide.none,
                            padding: EdgeInsets.zero))
                        .toList()),
              const Divider(height: 26),
              Text(
                  '${tr('Demo rule IDs', 'डेमो नियम ID', 'डेमो नियम ID')}: ${result.reasons.join(', ')}',
                  style: const TextStyle(fontSize: 11, color: _muted)),
              const SizedBox(height: 6),
              Text(
                  '${tr('Measurements recorded', 'दर्ज माप', 'नोंदलेली मोजमापे')}: $measurements',
                  style: const TextStyle(fontSize: 11, color: _muted)),
              Text(
                  tr(
                      'Measurements are displayed only; demo rules do not evaluate them.',
                      'माप केवल दिखाए जाते हैं; डेमो नियम उनका मूल्यांकन नहीं करते।',
                      'मोजमाप फक्त दाखवले आहेत; डेमो नियम त्यांचे मूल्यांकन करत नाहीत.'),
                  style: const TextStyle(fontSize: 10, color: _muted)),
              const SizedBox(height: 10),
              Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E9),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text(
                      tr(
                          'These example rules are not clinician-reviewed and are not a clinical risk assessment. Missing information is never considered normal.',
                          'इन उदाहरण नियमों की चिकित्सक द्वारा समीक्षा नहीं हुई है और ये नैदानिक जोखिम आकलन नहीं हैं। अनुपलब्ध जानकारी को सामान्य नहीं माना जाता।',
                          'या उदाहरण नियमांची डॉक्टरांनी तपासणी केलेली नाही आणि हे वैद्यकीय जोखीम मूल्यांकन नाही. अपूर्ण माहिती सामान्य मानली जात नाही.'),
                      style: const TextStyle(
                          fontSize: 11,
                          height: 1.45,
                          color: Color(0xFF765822)))),
              const SizedBox(height: 8),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 8),
                title: Text(
                    tr(
                        'Clinical logic • demo details',
                        'क्लिनिकल लॉजिक • डेमो विवरण',
                        'क्लिनिकल लॉजिक • डेमो तपशील'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: _plumDark)),
                children: [
                  _LogicLine(
                      label: tr('Original text', 'मूल पाठ', 'मूळ मजकूर'),
                      value: originalText.trim().isEmpty
                          ? tr('None entered', 'कुछ नहीं लिखा',
                              'काही लिहिले नाही')
                          : originalText.trim()),
                  _LogicLine(
                      label: tr('Confirmed symptom keys', 'पुष्टि किए लक्षण',
                          'निश्चित लक्षण कळा'),
                      value: selected.isEmpty
                          ? tr('None', 'कोई नहीं', 'काही नाही')
                          : selected.join(', ')),
                  _LogicLine(
                      label: tr('Recorded measurements', 'दर्ज माप',
                          'नोंदलेली मोजमापे'),
                      value: measurements),
                  _LogicLine(
                      label: tr('Matched demo rule IDs', 'मिले डेमो नियम ID',
                          'जुळलेले डेमो नियम ID'),
                      value: result.reasons.join(', ')),
                  _LogicLine(
                      label: tr('Rule engine', 'नियम इंजन', 'नियम इंजिन'),
                      value: tr('Deterministic demo rules', 'नियत डेमो नियम',
                          'नियत डेमो नियम')),
                  _LogicLine(
                      label: tr('LLM invoked', 'LLM चलाया गया', 'LLM चालवले'),
                      value: red
                          ? tr(
                              'No • RED path bypasses model',
                              'नहीं • RED में मॉडल छोड़ दिया',
                              'नाही • RED मध्ये मॉडेल वगळले')
                          : tr(
                              'No • local model unavailable',
                              'नहीं • स्थानीय मॉडल उपलब्ध नहीं',
                              'नाही • स्थानिक मॉडेल उपलब्ध नाही')),
                  _LogicLine(
                      label: tr('Guideline chunk', 'गाइडलाइन अंश',
                          'मार्गदर्शक मजकूर'),
                      value: tr('Not used', 'उपयोग नहीं हुआ', 'वापरले नाही')),
                  _LogicLine(
                      label: tr('Rule time', 'नियम समय', 'नियम वेळ'),
                      value: ruleDuration == null
                          ? tr('Not measured yet', 'अभी मापा नहीं',
                              'अद्याप मोजले नाही')
                          : '${ruleDuration!.inMicroseconds} μs'),
                ],
              ),
              const SizedBox(height: 15),
              if (red)
                FilledButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Demo only; contact emergency services directly.')),
                  ),
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('108'),
                ),
              if (asha) ...[
                if (red) const SizedBox(height: 8),
                OutlinedButton.icon(
                    onPressed: onSaveVisit,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(tr(
                        'Save to visit records',
                        'विज़िट रिकॉर्ड में सहेजें',
                        'भेट नोंदींमध्ये जतन करा'))),
              ],
              const SizedBox(height: 7),
              TextButton.icon(
                  onPressed: () async {
                    final text =
                        '$title\n${result.guidance}\n${tr('Selected symptoms', 'चुने हुए लक्षण', 'निवडलेली लक्षणे')}: ${selected.map((key) => _symptomLabel(key, tr)).join(', ')}\n${tr('Prototype only; not a diagnosis.', 'केवल प्रोटोटाइप; निदान नहीं।', 'फक्त प्रोटोटाइप; निदान नाही.')}';
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(tr('Summary copied', 'सारांश कॉपी हुआ',
                              'सारांश कॉपी झाला'))));
                    }
                  },
                  icon: const Icon(Icons.copy_outlined, size: 17),
                  label: Text(tr(
                      'Copy summary', 'सारांश कॉपी करें', 'सारांश कॉपी करा'))),
            ])));
  }
}

class _VisitsPage extends StatelessWidget {
  const _VisitsPage({
    required this.tr,
    required this.visits,
    required this.loading,
    required this.error,
    required this.storageLabel,
    required this.persistent,
    required this.onDeleteVisit,
    required this.onDeleteAll,
  });
  final String Function(String, String, String) tr;
  final List<VisitRecord> visits;
  final bool loading;
  final String? error;
  final String storageLabel;
  final bool persistent;
  final Future<void> Function(String) onDeleteVisit;
  final Future<void> Function() onDeleteAll;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: _PageHeading(
                title: tr('Visit records', 'विज़िट रिकॉर्ड', 'भेट नोंदी'),
                subtitle: tr(
                    persistent
                        ? 'Saved in $storageLabel. Delete records when no longer needed.'
                        : 'Using $storageLabel; records disappear when the app closes.',
                    persistent
                        ? '$storageLabel में सहेजे गए। आवश्यकता न रहने पर रिकॉर्ड हटाएँ।'
                        : '$storageLabel उपयोग हो रहा है; ऐप बंद होने पर रिकॉर्ड मिट जाएँगे।',
                    persistent
                        ? '$storageLabel मध्ये जतन. गरज संपल्यावर नोंदी हटवा.'
                        : '$storageLabel वापरले जात आहे; अॅप बंद झाल्यावर नोंदी मिटतील.')),
          ),
          if (visits.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(tr('Delete all records?', 'सभी रिकॉर्ड हटाएँ?',
                        'सर्व नोंदी हटवायच्या?')),
                    content: Text(tr(
                        'This permanently removes all locally saved ASHA visits from this device.',
                        'इससे डिवाइस पर सहेजी गई सभी आशा विज़िट मिट जाएँगी।',
                        'यामुळे या उपकरणावरील सर्व आशा भेट नोंदी कायमच्या हटतील.')),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(tr('Cancel', 'रद्द करें', 'रद्द करा'))),
                      FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child:
                              Text(tr('Delete all', 'सभी हटाएँ', 'सर्व हटवा'))),
                    ],
                  ),
                );
                if (confirmed == true) await onDeleteAll();
              },
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(tr('Clear all', 'सभी हटाएँ', 'सर्व पुसा')),
            ),
        ]),
        const SizedBox(height: 20),
        if (error != null)
          Card(
            color: const Color(0xFFFFF0F0),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                  tr(
                      'Local database could not be opened. Visits are not being saved.',
                      'स्थानीय डेटाबेस नहीं खुला। विज़िट सहेजी नहीं जा रही हैं।',
                      'स्थानिक डेटाबेस उघडता आले नाही. भेटी जतन होत नाहीत.'),
                  style: const TextStyle(color: Color(0xFF9E3441))),
            ),
          )
        else if (loading)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(28),
                  child: CircularProgressIndicator()))
        else if (visits.isEmpty)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Row(children: [
                    Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                            color: _lilac,
                            borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.folder_open_outlined,
                            color: _plum)),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Text(
                            tr(
                                'No visits have been saved in this session.',
                                'इस सत्र में कोई विज़िट सहेजी नहीं गई है।',
                                'या सत्रात कोणतीही भेट जतन केलेली नाही.'),
                            style: const TextStyle(color: _muted)))
                  ])))
        else
          ...visits.map((visit) => _VisitCard(
              visit: visit, tr: tr, onDelete: () => onDeleteVisit(visit.id))),
      ]));
}

class _VisitCard extends StatelessWidget {
  const _VisitCard(
      {required this.visit, required this.tr, required this.onDelete});
  final VisitRecord visit;
  final String Function(String, String, String) tr;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final stamp =
        '${visit.date.day.toString().padLeft(2, '0')}/${visit.date.month.toString().padLeft(2, '0')}/${visit.date.year}  ${visit.date.hour.toString().padLeft(2, '0')}:${visit.date.minute.toString().padLeft(2, '0')}';
    return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.badge_outlined, color: _plum),
                const SizedBox(width: 9),
                Expanded(
                    child: Text(visit.reference,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, color: _ink))),
                Text(stamp,
                    style: const TextStyle(fontSize: 11, color: _muted)),
                IconButton(
                    tooltip: tr('Delete record', 'रिकॉर्ड हटाएँ', 'नोंद हटवा'),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline,
                        size: 19, color: _muted))
              ]),
              const SizedBox(height: 10),
              Text(
                  '${tr('Session result', 'सत्र परिणाम', 'सत्र निकाल')}: ${visit.tier.name.toUpperCase()} • ${visit.symptoms.join(', ')}',
                  style: const TextStyle(fontSize: 13, color: _muted)),
              const SizedBox(height: 5),
              Text(
                  '${tr('Recorded measurements', 'दर्ज माप', 'नोंदलेली मोजमापे')}: ${visit.measurements}',
                  style: const TextStyle(fontSize: 12, color: _muted)),
              const SizedBox(height: 8),
              Text(visit.summary,
                  style: const TextStyle(color: _ink, height: 1.4))
            ])));
  }
}

class _HelpPage extends StatelessWidget {
  const _HelpPage(
      {required this.tr, required this.storageLabel, required this.persistent});
  final String Function(String, String, String) tr;
  final String storageLabel;
  final bool persistent;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _PageHeading(
            title:
                tr('Help & safety', 'सहायता और सुरक्षा', 'मदत आणि सुरक्षितता'),
            subtitle: tr(
                'What the prototype can and cannot do.',
                'प्रोटोटाइप क्या कर सकता है और क्या नहीं।',
                'प्रोटोटाइप काय करू शकतो आणि काय नाही.')),
        const SizedBox(height: 20),
        _HelpTile(
            icon: Icons.rule_outlined,
            title: tr('Demo rules are illustrative',
                'डेमो नियम केवल उदाहरण हैं', 'डेमो नियम फक्त उदाहरण आहेत'),
            body: tr(
                'The current deterministic examples are not reviewed or approved by a clinician. They must not be used to make care decisions.',
                'वर्तमान नियमों की चिकित्सक ने समीक्षा या मंज़ूरी नहीं की है। इनसे स्वास्थ्य निर्णय न लें।',
                'सध्याच्या नियमांची डॉक्टरांनी तपासणी किंवा मान्यता केलेली नाही. आरोग्य निर्णयांसाठी त्यांचा वापर करू नका.')),
        _HelpTile(
            icon: Icons.mic_none_rounded,
            title: tr('Voice and AI are not connected',
                'आवाज़ और AI जुड़े नहीं हैं', 'आवाज आणि AI जोडलेले नाहीत'),
            body: tr(
                'The microphone, speech recognition, local language model, and spoken responses are not implemented in this demo. Use the symptom choices.',
                'इस डेमो में माइक्रोफ़ोन, वाक् पहचान, स्थानीय भाषा मॉडल और बोली प्रतिक्रिया लागू नहीं हैं। लक्षण विकल्पों का उपयोग करें।',
                'या डेमोमध्ये मायक्रोफोन, आवाज ओळख, स्थानिक भाषा मॉडेल आणि बोलकी उत्तरे लागू नाहीत. लक्षण पर्याय वापरा.')),
        _HelpTile(
            icon: Icons.local_hospital_outlined,
            title: tr('Facility and emergency actions',
                'केंद्र और आपातकालीन कार्रवाई', 'केंद्र आणि आपत्कालीन कृती'),
            body: tr(
                'No facility directory is included. The 108 button is a demo prompt and does not place a call. For emergencies, contact local emergency services directly.',
                'केंद्र सूची शामिल नहीं है। 108 बटन केवल डेमो संदेश है, कॉल नहीं करता। आपात स्थिति में सीधे स्थानीय सेवा से संपर्क करें।',
                'केंद्र यादी समाविष्ट नाही. 108 बटण डेमो सूचना आहे; कॉल करत नाही. आपत्कालीन स्थितीत स्थानिक सेवेशी थेट संपर्क करा.')),
        _HelpTile(
            icon: Icons.lock_outline,
            title: tr('Privacy in this demo', 'इस डेमो में निजता',
                'या डेमोमधील गोपनीयता'),
            body: tr(
                'Self-Use does not save a history. ASHA visits use $storageLabel${persistent ? '' : ' (temporary)'} and can be deleted. Stored visit data is not encrypted in this prototype.',
                'स्वयं उपयोग इतिहास नहीं सहेजता। आशा विज़िट $storageLabel${persistent ? '' : ' (अस्थायी)'} में रखी जाती हैं और हटाई जा सकती हैं। इस प्रोटोटाइप में डेटा एन्क्रिप्ट नहीं है।',
                'स्वतःसाठी इतिहास साठवत नाही. आशा भेटी $storageLabel${persistent ? '' : ' (तात्पुरत्या)'} मध्ये जतन होतात व हटवता येतात. या प्रोटोटाइपमध्ये डेटा एन्क्रिप्ट केलेला नाही.')),
        const SizedBox(height: 14),
        const _DemoBadge(),
      ]));
}

class _HelpTile extends StatelessWidget {
  const _HelpTile(
      {required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title, body;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
          padding: const EdgeInsets.all(19),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: _lilac, borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, color: _plum, size: 21)),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, color: _ink)),
                  const SizedBox(height: 6),
                  Text(body,
                      style: const TextStyle(
                          color: _muted, fontSize: 13, height: 1.5))
                ]))
          ])));
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle});
  final String title, subtitle;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 27, fontWeight: FontWeight.w800, color: _ink)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(fontSize: 14, color: _muted))
      ]);
}

class _LogicLine extends StatelessWidget {
  const _LogicLine({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 132,
              child: Text(label,
                  style: const TextStyle(fontSize: 11, color: _muted))),
          Expanded(
              child: SelectableText(value,
                  style: const TextStyle(fontSize: 11, color: _ink))),
        ]),
      );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w700, color: _ink));
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: compact ? 37 : 48,
            height: compact ? 37 : 48,
            decoration: BoxDecoration(
                color: _plum,
                borderRadius: BorderRadius.circular(compact ? 12 : 16)),
            child: Icon(Icons.spa_rounded,
                color: Colors.white, size: compact ? 22 : 28)),
        const SizedBox(width: 11),
        Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Matru-Vaani',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800, color: _ink)),
              if (!compact)
                const Text('WOMEN’S HEALTH • OFFLINE FIRST',
                    style: TextStyle(
                        fontSize: 9,
                        letterSpacing: .8,
                        fontWeight: FontWeight.w700,
                        color: _muted))
            ])
      ]);
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFFF0EAF8),
          borderRadius: BorderRadius.circular(20)),
      child: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.science_outlined, size: 15, color: _plum),
        SizedBox(width: 6),
        Text('PROTOTYPE • NOT CLINICALLY VALIDATED',
            style: TextStyle(
                fontSize: 9,
                letterSpacing: .35,
                fontWeight: FontWeight.w800,
                color: _plum))
      ]));
}

class _QuickExitScreen extends StatelessWidget {
  const _QuickExitScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: Color(0xFFF8F7FA),
        body: Center(
          child: Text('Welcome', style: TextStyle(color: _muted, fontSize: 22)),
        ),
      );
}

class _SymptomOption {
  const _SymptomOption(this.key, this.icon, this.en, this.hi, this.mr);
  final String key;
  final IconData icon;
  final String en, hi, mr;
  String label(String Function(String, String, String) tr) => tr(en, hi, mr);
}

const _symptoms = <_SymptomOption>[
  _SymptomOption('bleeding', Icons.water_drop_outlined, 'Heavy bleeding',
      'अधिक रक्तस्राव', 'जास्त रक्तस्राव'),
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
  _SymptomOption('none', Icons.check_circle_outline, 'No listed symptom',
      'इनमें से कोई लक्षण नहीं', 'यापैकी कोणतेही लक्षण नाही'),
];

String _symptomLabel(String key, String Function(String, String, String) tr) =>
    _symptoms
        .firstWhere((symptom) => symptom.key == key,
            orElse: () => _symptoms.last)
        .label(tr);
