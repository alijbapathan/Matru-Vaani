# Matru-Vaani prototype

Matru-Vaani is an offline-first maternal and adolescent health assistance prototype. The current build is intended for a hackathon demonstration, not clinical use.

## Run the demo

From PowerShell in this folder:

```powershell
flutter pub get
flutter run -d web-server --web-port 8080
```

Open `http://localhost:8080`. Keep the PowerShell window open while using the demo. For a Windows desktop run, use `flutter run -d windows`. For Android, connect a phone with USB debugging or start an emulator, then use `flutter devices` and `flutter run -d <device-id>`.

## Implemented in this prototype

- Responsive welcome, mode selection, dashboard, assessment, session visits, and safety/help screens.
- Desktop sidebar and two-column assessment layout; compact navigation and stacked forms on smaller screens.
- English, Hindi, and Marathi labels for the primary interactions.
- Manual symptom selection, optional measurement entry, review results, Quick Exit, persistent ASHA visit records, and copyable referral summaries.
- Confirmation-first phrase suggestions for supported English, Hindi, and Marathi symptom terms; common negation phrases; Devanagari digit normalization; and BP/week number extraction. Suggestions are not fed into the rules until confirmed.
- Deterministic demo rules in `lib/engine/risk_engine.dart`, separated from the widgets.
- An expandable clinical-logic view with confirmed keys, matched demo rule IDs, actual rule-check duration, and explicit LLM/model status.
- Local storage adapter: SQLite on Android/Windows; browser local storage for the Chrome demo. ASHA records can be listed and deleted.

## Prototype boundaries and remaining work

- Rule patterns are illustrative and have not been clinician-reviewed. They are not a clinical risk assessment. Do not use results to make care decisions.
- Demo rules use manually selected/confirmed symptom chips only. They do not evaluate blood pressure or pregnancy weeks; parsed measurements are displayed as recorded values only.
- Voice recognition, local Whisper, local language model, guideline retrieval, and offline speech output are not integrated.
- ASHA visits persist on the device; the database is not encrypted yet. Do not enter identifying or real patient data. Self-Use does not save health history.
- Guideline and verified-facility tables are empty until approved source data is supplied. Retrieval and facility repositories do not fabricate records.
- Referral summaries can be copied, but PDF generation is not integrated. No facility directory is included, and the 108 action does not place a call.
- Before any clinical pilot: obtain qualified clinician review, official guideline references, an approved rule/test set, and privacy/security review. Then implement encrypted local storage, offline model packaging, approved guideline/facility data, referral PDFs, Android device testing, and release signing.

The app is an information and referral aid prototype. It does not diagnose, prescribe, or replace qualified medical care.
