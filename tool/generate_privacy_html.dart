// Generates web/privacy.html from assets/legal/privacy_policy.md, so the
// policy is also served as a plain static page (the Play Console privacy
// policy URL) next to the in-app /privacy screen.
//
//   dart run tool/generate_privacy_html.dart          # write
//   dart run tool/generate_privacy_html.dart --check  # CI: fail if stale
import 'dart:io';

void main(List<String> args) {
  final markdown = File('assets/legal/privacy_policy.md').readAsStringSync();
  final html = render(markdown);
  final out = File('web/privacy.html');
  if (args.contains('--check')) {
    if (!out.existsSync() || out.readAsStringSync() != html) {
      stderr.writeln(
        'web/privacy.html is out of date. '
        'Run: dart run tool/generate_privacy_html.dart',
      );
      exitCode = 1;
    }
    return;
  }
  out.writeAsStringSync(html);
  stdout.writeln('Wrote ${out.path}');
}

/// Converts the Markdown subset the policy uses (headings, bullets,
/// paragraphs, bare URLs) to a standalone page.
String render(String markdown) {
  final body = StringBuffer();
  var title = 'Privacy Policy';
  var inList = false;
  void closeList() {
    if (inList) body.writeln('</ul>');
    inList = false;
  }

  for (final raw in markdown.split('\n')) {
    final line = raw.trimRight();
    if (line.isEmpty) {
      closeList();
    } else if (line.startsWith('# ')) {
      closeList();
      title = line.substring(2);
      body.writeln('<h1>${_inline(title)}</h1>');
    } else if (line.startsWith('## ')) {
      closeList();
      body.writeln('<h2>${_inline(line.substring(3))}</h2>');
    } else if (line.startsWith('- ')) {
      if (!inList) body.writeln('<ul>');
      inList = true;
      body.writeln('<li>${_inline(line.substring(2))}</li>');
    } else {
      closeList();
      body.writeln('<p>${_inline(line)}</p>');
    }
  }
  closeList();

  return '''
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_escape(title)}</title>
<style>
  body { margin: 0; background: #F7F3EC; color: #231C18;
    font: 16px/1.55 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; }
  main { max-width: 720px; margin: 0 auto; padding: 32px 16px 64px; }
  h1 { font-size: 1.75rem; margin: 0 0 16px; }
  h2 { font-size: 1.2rem; margin: 32px 0 8px; }
  p, li { color: #5A514B; }
  a { color: #2F5D50; }
</style>
</head>
<body>
<main>
$body</main>
</body>
</html>
''';
}

String _inline(String text) => _escape(text).replaceAllMapped(
  RegExp(r'https?://[^\s<]+[^\s<.,)]'),
  (m) => '<a href="${m[0]}">${m[0]}</a>',
);

String _escape(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
