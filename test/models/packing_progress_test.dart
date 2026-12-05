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

    test('clamps fraction when packedCount exceeds totalCount or is negative', () {
      const over = PackingProgress(packedCount: 7, totalCount: 5);
      expect(over.fraction, 1.0);
      expect(over.percent, 100);
      expect(over.isComplete, isTrue);

      const under = PackingProgress(packedCount: -2, totalCount: 5);
      expect(under.fraction, 0.0);
      expect(under.percent, 0);
      expect(under.isComplete, isFalse);
      expect(under.needsPacking, isTrue);
    });

    test('handles zero packed out of positive total', () {
      const nonePacked = PackingProgress(packedCount: 0, totalCount: 4);
      expect(nonePacked.fraction, 0.0);
      expect(nonePacked.percent, 0);
      expect(nonePacked.isEmpty, isFalse);
      expect(nonePacked.isComplete, isFalse);
      expect(nonePacked.needsPacking, isTrue);
    });

    test('supports value equality and hashCode', () {
      const a = PackingProgress(packedCount: 3, totalCount: 6);
      const b = PackingProgress(packedCount: 3, totalCount: 6);
      const c = PackingProgress(packedCount: 4, totalCount: 6);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
      expect(const PackingProgress(packedCount: 0, totalCount: 0), PackingProgress.empty);
    });

    test('handles negative totalCount without division or negative percent', () {
      const invalid = PackingProgress(packedCount: 2, totalCount: -4);
      expect(invalid.fraction, 0.0);
      expect(invalid.percent, 0);
      expect(invalid.isComplete, isFalse);
      expect(invalid.needsPacking, isTrue);
    });

    test('computes half-up percentage rounding for large item counts', () {
      const progress = PackingProgress(packedCount: 1, totalCount: 200);
      expect(progress.fraction, closeTo(0.005, 0.0001));
      expect(progress.percent, 1);
      expect(progress.isEmpty, isFalse);
    });
  });
}
