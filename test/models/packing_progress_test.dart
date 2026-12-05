import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/packing_progress.dart';

void main() {
  group('PackingProgress', () {
    test('handles empty progress without division by zero', () {
      expect(PackingProgress.empty.fraction, 0.0);
      expect(PackingProgress.empty.percent, 0);
      expect(PackingProgress.empty.isEmpty, isTrue);
      expect(PackingProgress.empty.isComplete, isFalse);
      expect(PackingProgress.empty.needsPacking, isTrue);
    });

    test('computes partial and complete progress accurately', () {
      const partial = PackingProgress(packedCount: 2, totalCount: 3);
      expect(partial.fraction, closeTo(0.6667, 0.001));
      expect(partial.percent, 67);
      expect(partial.isComplete, isFalse);
      expect(partial.needsPacking, isTrue);

      const complete = PackingProgress(packedCount: 5, totalCount: 5);
      expect(complete.fraction, 1.0);
      expect(complete.percent, 100);
      expect(complete.isComplete, isTrue);
      expect(complete.needsPacking, isFalse);
    });
  });
}
