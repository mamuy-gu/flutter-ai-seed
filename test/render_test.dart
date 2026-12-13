import 'package:flutter_ai_seed/src/render.dart';
import 'package:test/test.dart';

void main() {
  group('renderTemplate', () {
    test('replaces a single placeholder', () {
      expect(
        renderTemplate('Hello {{NAME}}!', {'NAME': 'World'}),
        'Hello World!',
      );
    });

    test('replaces every occurrence of a placeholder', () {
      expect(renderTemplate('{{A}}-{{A}}-{{A}}', {'A': 'x'}), 'x-x-x');
    });

    test('leaves unknown placeholders untouched', () {
      expect(
        renderTemplate('{{KNOWN}} {{UNKNOWN}}', {'KNOWN': 'yes'}),
        'yes {{UNKNOWN}}',
      );
    });

    test('replaces a placeholder with an empty value', () {
      expect(renderTemplate('a{{EMPTY}}b', {'EMPTY': ''}), 'ab');
    });

    test('does not treat a longer key as a prefix match', () {
      expect(
        renderTemplate('{{FOO}} {{FOOBAR}}', {'FOO': '1', 'FOOBAR': '2'}),
        '1 2',
      );
    });

    test('leaves the template unchanged when answers are empty', () {
      expect(renderTemplate('Hello {{NAME}}', {}), 'Hello {{NAME}}');
    });
  });

  group('unresolvedPlaceholders', () {
    test('returns unique names sorted alphabetically', () {
      expect(unresolvedPlaceholders('{{B}} {{A}} {{B}} {{C}}'), [
        'A',
        'B',
        'C',
      ]);
    });

    test('ignores lowercase, spaces and mixed-case placeholders', () {
      expect(
        unresolvedPlaceholders('{{a}} {{ A }} {{A B}} {{Mixed}}'),
        isEmpty,
      );
    });

    test('returns an empty list when everything is rendered', () {
      expect(unresolvedPlaceholders('All done: 42'), isEmpty);
    });

    test('finds placeholders with digits and underscores', () {
      expect(unresolvedPlaceholders('{{CI_STEP_2}} and {{X1}}'), [
        'CI_STEP_2',
        'X1',
      ]);
    });
  });
}
