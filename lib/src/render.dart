/// Renders `{{KEY}}` placeholders from an answers map.
String renderTemplate(String template, Map<String, String> answers) {
  var out = template;
  for (final entry in answers.entries) {
    out = out.replaceAll('{{${entry.key}}}', entry.value);
  }
  return out;
}

/// Returns the placeholder names left unresolved after rendering.
List<String> unresolvedPlaceholders(String rendered) {
  return RegExp(r'\{\{([A-Z][A-Z0-9_]*)\}\}')
      .allMatches(rendered)
      .map((m) => m.group(1)!)
      .toSet()
      .toList()
    ..sort();
}
