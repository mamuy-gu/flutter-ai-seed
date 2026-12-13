import 'package:flutter_ai_seed/src/answers.dart';
import 'package:test/test.dart';

import 'support/seed_fixture.dart';

LineReader readerOf(List<String?> lines) {
  final queue = List<String?>.of(lines);
  return () => queue.isEmpty ? null : queue.removeAt(0);
}

void main() {
  late SeedFixture fixture;

  setUp(() => fixture = SeedFixture.create());
  tearDown(() => fixture.dispose());

  group('AnswerField.fromJson', () {
    test('reads every property', () {
      final field = AnswerField.fromJson({
        'key': 'NOTES',
        'prompt': 'Notes',
        'default': 'none',
        'required': true,
        'multiline': true,
      });

      expect(field.key, 'NOTES');
      expect(field.prompt, 'Notes');
      expect(field.defaultValue, 'none');
      expect(field.required, isTrue);
      expect(field.multiline, isTrue);
    });

    test('defaults missing optional properties', () {
      final field = AnswerField.fromJson({'key': 'A', 'prompt': 'A'});

      expect(field.defaultValue, '');
      expect(field.required, isFalse);
      expect(field.multiline, isFalse);
    });
  });

  group('loadSchema', () {
    test('loads fields in declaration order with their flags', () {
      final fields = loadSchema(fixture.root, fixture.preset);

      expect(fields.map((field) => field.key), ['NAME', 'EXTRA', 'NOTES']);

      final name = fields[0];
      expect(name.prompt, 'Name');
      expect(name.required, isTrue);
      expect(name.defaultValue, '');
      expect(name.multiline, isFalse);

      final extra = fields[1];
      expect(extra.defaultValue, 'none');
      expect(extra.required, isFalse);

      final notes = fields[2];
      expect(notes.multiline, isTrue);
      expect(notes.required, isFalse);
    });
  });

  group('gatherAnswers from a file', () {
    test('uses provided values for every field', () async {
      final file = fixture.writeAnswers({
        'NAME': 'Alice',
        'EXTRA': 'custom',
        'NOTES': 'line one',
      });

      final answers = await gatherAnswers(
        fixture.root,
        fixture.preset,
        answersFile: file.path,
      );

      expect(answers, {
        'NAME': 'Alice',
        'EXTRA': 'custom',
        'NOTES': 'line one',
      });
    });

    test(
      'falls back to defaults and empty strings for missing fields',
      () async {
        final file = fixture.writeAnswers({'NAME': 'Alice'});

        final answers = await gatherAnswers(
          fixture.root,
          fixture.preset,
          answersFile: file.path,
        );

        expect(answers, {'NAME': 'Alice', 'EXTRA': 'none', 'NOTES': ''});
      },
    );

    test('throws when a required field is missing', () async {
      final file = fixture.writeAnswers({'EXTRA': 'x'});

      await expectLater(
        gatherAnswers(fixture.root, fixture.preset, answersFile: file.path),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('Missing required answer "NAME"'),
          ),
        ),
      );
    });

    test('throws when the file is not a JSON object', () async {
      final file = fixture.writeRawAnswers('[1, 2, 3]');

      await expectLater(
        gatherAnswers(fixture.root, fixture.preset, answersFile: file.path),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('JSON object'),
          ),
        ),
      );
    });

    test('ignores unknown keys', () async {
      final file = fixture.writeAnswers({
        'NAME': 'Alice',
        'UNKNOWN': 'ignored',
      });

      final answers = await gatherAnswers(
        fixture.root,
        fixture.preset,
        answersFile: file.path,
      );

      expect(answers.keys, ['NAME', 'EXTRA', 'NOTES']);
      expect(answers.containsKey('UNKNOWN'), isFalse);
    });

    test('converts non-string values to strings', () async {
      final file = fixture.writeAnswers({'NAME': 42});

      final answers = await gatherAnswers(
        fixture.root,
        fixture.preset,
        answersFile: file.path,
      );

      expect(answers['NAME'], '42');
    });

    test('treats a null value as a missing field', () async {
      final file = fixture.writeAnswers({'NAME': 'Alice', 'NOTES': null});

      final answers = await gatherAnswers(
        fixture.root,
        fixture.preset,
        answersFile: file.path,
      );

      expect(answers['NOTES'], '');
    });
  });

  group('gatherAnswers interactively', () {
    test(
      'prompts for fields, uses defaults and reads multiline input',
      () async {
        final prompts = <String>[];

        final answers = await gatherAnswers(
          fixture.root,
          fixture.preset,
          readLine: readerOf(['Alice', '', 'first line', 'second line', '']),
          write: prompts.add,
        );

        expect(answers, {
          'NAME': 'Alice',
          'EXTRA': 'none',
          'NOTES': 'first line\nsecond line',
        });
        expect(prompts, ['Name: ', 'Extra [none]: ', 'Notes: ']);
      },
    );

    test('throws when a required field is left empty', () async {
      await expectLater(
        gatherAnswers(
          fixture.root,
          fixture.preset,
          readLine: readerOf(['']),
          write: (_) {},
        ),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            contains('A value is required for "NAME"'),
          ),
        ),
      );
    });

    test('treats end of input like an empty line', () async {
      await expectLater(
        gatherAnswers(
          fixture.root,
          fixture.preset,
          readLine: readerOf([]),
          write: (_) {},
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('stops multiline input at the first blank line', () async {
      final answers = await gatherAnswers(
        fixture.root,
        fixture.preset,
        readLine: readerOf(['Alice', 'x', '', 'ignored']),
        write: (_) {},
      );

      expect(answers['NOTES'], '');
    });
  });
}
