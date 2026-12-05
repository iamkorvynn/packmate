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

    test('finds all four built-in templates by id with non-empty descriptions', () {
      for (final id in ['weekend_trip', 'beach_holiday', 'business_trip', 'road_trip']) {
        final found = TemplateCatalog.findById(id);
        expect(found, isNotNull);
        expect(found!.description.trim(), isNotEmpty);
        expect(found.categories, isNotEmpty);
      }
    });

    test('templates have unique names and cover diverse packing categories', () {
      final names = TemplateCatalog.templates.map((t) => t.name).toSet();
      expect(names.length, TemplateCatalog.templates.length);
      final allCategories = TemplateCatalog.templates
          .expand((t) => t.categories)
          .toSet();
      expect(allCategories.length, greaterThanOrEqualTo(5));
    });

    test('converted template items start unpacked with valid trip and list ids', () {
      final beach = TemplateCatalog.findById('beach_holiday')!;
      final converted = beach.items
          .map((item) => item.toPackingItem(listId: 3, tripId: 7))
          .toList();
      expect(converted, isNotEmpty);
      expect(converted.every((i) => !i.isPacked), isTrue);
      expect(converted.every((i) => i.listId == 3 && i.tripId == 7), isTrue);
    });

    test('beach_holiday and business_trip include expected domain-specific items', () {
      final beach = TemplateCatalog.findById('beach_holiday')!;
      final business = TemplateCatalog.findById('business_trip')!;

      expect(
        beach.items.any((i) => i.name.toLowerCase().contains('sunscreen')),
        isTrue,
      );
      expect(
        business.items.any((i) => i.name.toLowerCase().contains('laptop')),
        isTrue,
      );
    });

    test('findById is exact-match and returns null for empty or padded ids', () {
      expect(TemplateCatalog.findById(''), isNull);
      expect(TemplateCatalog.findById(' weekend_trip '), isNull);
      expect(TemplateCatalog.findById('WEEKEND_TRIP'), isNull);
    });
  });
}
