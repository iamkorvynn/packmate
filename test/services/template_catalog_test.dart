import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/services/template_catalog.dart';

void main() {
  group('TemplateCatalog', () {
    test('provides built-in starter templates with valid items', () {
      expect(TemplateCatalog.templates.length, greaterThanOrEqualTo(3));
      final ids = TemplateCatalog.templates.map((t) => t.id).toSet();
      expect(ids.length, TemplateCatalog.templates.length);
      expect(ids, containsAll(['weekend_trip', 'beach_holiday', 'business_trip']));

      for (final template in TemplateCatalog.templates) {
        expect(template.name.trim(), isNotEmpty);
        expect(template.items, isNotEmpty);
        for (final item in template.items) {
          expect(item.name.trim(), isNotEmpty);
          expect(item.quantity, greaterThanOrEqualTo(1));
        }
      }
    });

    test('findById returns matching template or null', () {
      expect(TemplateCatalog.findById('weekend_trip')?.name, 'Weekend trip');
      expect(TemplateCatalog.findById('does_not_exist'), isNull);
    });
  });
}
