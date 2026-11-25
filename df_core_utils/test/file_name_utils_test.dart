import 'package:flutter_test/flutter_test.dart';
import 'package:df_core_utils/df_core_utils.dart';

void main() {
  group('file names from the outside world', () {
    test('safeFileName strips directories, control characters, dots and reserved names', () {
      expect(safeFileName('../../.bashrc'), 'bashrc');
      expect(safeFileName(r'C:\Users\x\evil.exe'), 'evil.exe');
      expect(safeFileName('a<b>:c|d?.txt'), 'a_b__c_d_.txt');
      expect(safeFileName('nul.txt'), '_nul.txt');
      expect(safeFileName('   '), 'attachment');
      expect(safeFileName(null, fallback: 'x'), 'x');
      expect(safeFileName('report.'), 'report');
      final long = safeFileName('${'a' * 300}.pdf');
      expect(long.length, 120);
      expect(long, endsWith('.pdf'));
    });

    test('runnable types are recognised case-insensitively', () {
      expect(isRunnableFileName('Setup.EXE'), isTrue);
      expect(isRunnableFileName('.exe'), isTrue);
      expect(isRunnableFileName('run.sh'), isTrue);
      expect(isRunnableFileName('test.JAR'), isTrue);
      expect(isRunnableFileName('.JAR'), isTrue);
      expect(isRunnableFileName('budget.xlsm'), isTrue);
      expect(isRunnableFileName('macro.docm'), isTrue);
      expect(isRunnableFileName('.docm'), isTrue);
      expect(isRunnableFileName('photo.jpg'), isFalse);
      expect(isRunnableFileName('invoice.pdf'), isFalse);
      expect(isRunnableFileName('notes.txt'), isFalse);
      expect(isRunnableFileName('.txt'), isFalse);
      expect(isRunnableFileName('noext'), isFalse);
      expect(isRunnableFileName(''), isFalse);
      expect(isRunnableFileName('trailing.'), isFalse);
    });

    test('dfRunnableExtensions contains common executable extensions', () {
      expect(dfRunnableExtensions, contains('exe'));
      expect(dfRunnableExtensions, contains('jar'));
      expect(dfRunnableExtensions, contains('docm'));
      expect(dfRunnableExtensions, contains('sh'));
      expect(dfRunnableExtensions.contains('txt'), isFalse);
      expect(dfRunnableExtensions.contains('pdf'), isFalse);
    });
  });
}
