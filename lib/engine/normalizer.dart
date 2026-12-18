/// Pure-Dart text normalization for multilingual maternal health intake.
/// Independent of Flutter widgets.

String normalizeDigits(String value) {
  const devanagari = '०१२३४५६७८९';
  const latin = '0123456789';
  final output = StringBuffer();
  for (final rune in value.runes) {
    final character = String.fromCharCode(rune);
    final index = devanagari.indexOf(character);
    output.write(index < 0 ? character : latin[index]);
  }
  return output.toString();
}

String normalizeText(String source) {
  final lowered = normalizeDigits(source.toLowerCase());
  // Preserve sentence boundaries (. ! ? ; \n ,) for negation scoping,
  // normalize Devanagari danda (।) to period, and collapse whitespace.
  final withDanda = lowered.replaceAll('।', '.');
  final cleaned = withDanda.replaceAll(RegExp(r'["“”‘’()\[\]{}]'), ' ');
  return cleaned.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
}
