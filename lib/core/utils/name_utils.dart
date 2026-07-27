/// Converts any name string to Title Case.
/// Used on all name inputs from forms and on display normalization.
String toTitleCase(String name) {
  return name
      .trim()
      .split(RegExp(r'\s+'))
      .map((word) {
        if (word.isEmpty) return word;
        return word[0].toUpperCase() + word.substring(1).toLowerCase();
      })
      .join(' ');
}
