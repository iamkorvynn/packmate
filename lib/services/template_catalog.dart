import '../models/item_priority.dart';
import '../models/packing_category.dart';
import '../models/packing_template.dart';

/// Built-in starter packing templates that users can optionally copy into a trip.
class TemplateCatalog {
  const TemplateCatalog._();

  static const List<PackingTemplate> templates = [
    PackingTemplate(
      id: 'weekend_trip',
      name: 'Weekend trip',
      description: 'Light essentials for a 2–3 day getaway.',
      items: [
        TemplateItem(
          name: 'T-shirts',
          category: PackingCategory.clothes,
          quantity: 3,
        ),
        TemplateItem(
          name: 'Underwear & socks',
          category: PackingCategory.clothes,
          quantity: 3,
        ),
        TemplateItem(
          name: 'Light jacket',
          category: PackingCategory.clothes,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'Toothbrush & toothpaste',
          category: PackingCategory.toiletries,
        ),
        TemplateItem(
          name: 'Deodorant',
          category: PackingCategory.toiletries,
        ),
        TemplateItem(
          name: 'Phone charger',
          category: PackingCategory.tech,
        ),
        TemplateItem(
          name: 'Power bank',
          category: PackingCategory.tech,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'ID / Driver license',
          category: PackingCategory.documents,
        ),
        TemplateItem(
          name: 'Reusable water bottle',
          category: PackingCategory.foodAndSnacks,
        ),
      ],
    ),
    PackingTemplate(
      id: 'beach_holiday',
      name: 'Beach holiday',
      description: 'Sun protection, swimwear, and coastal trip gear.',
      items: [
        TemplateItem(
          name: 'Swimwear',
          category: PackingCategory.clothes,
          quantity: 2,
        ),
        TemplateItem(
          name: 'Flip-flops',
          category: PackingCategory.clothes,
        ),
        TemplateItem(
          name: 'Sun hat',
          category: PackingCategory.clothes,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'Sunscreen SPF 50',
          category: PackingCategory.toiletries,
        ),
        TemplateItem(
          name: 'After-sun lotion',
          category: PackingCategory.toiletries,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'Sunglasses',
          category: PackingCategory.other,
        ),
        TemplateItem(
          name: 'Beach towel',
          category: PackingCategory.other,
        ),
        TemplateItem(
          name: 'Waterproof phone pouch',
          category: PackingCategory.tech,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'Electrolyte packets',
          category: PackingCategory.medicines,
          quantity: 4,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'Travel documents & bookings',
          category: PackingCategory.documents,
        ),
      ],
    ),
    PackingTemplate(
      id: 'business_trip',
      name: 'Business trip',
      description: 'Work attire, laptop gear, and travel documents.',
      items: [
        TemplateItem(
          name: 'Button-down shirts',
          category: PackingCategory.clothes,
          quantity: 3,
        ),
        TemplateItem(
          name: 'Blazer / Suit',
          category: PackingCategory.clothes,
        ),
        TemplateItem(
          name: 'Dress shoes',
          category: PackingCategory.clothes,
        ),
        TemplateItem(
          name: 'Laptop & charger',
          category: PackingCategory.tech,
        ),
        TemplateItem(
          name: 'Noise-canceling headphones',
          category: PackingCategory.tech,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'Universal power adapter',
          category: PackingCategory.tech,
        ),
        TemplateItem(
          name: 'Passport / ID',
          category: PackingCategory.documents,
        ),
        TemplateItem(
          name: 'Boarding pass & hotel confirmation',
          category: PackingCategory.documents,
        ),
        TemplateItem(
          name: 'Travel toiletries kit',
          category: PackingCategory.toiletries,
        ),
        TemplateItem(
          name: 'Notebook & pen',
          category: PackingCategory.other,
          priority: ItemPriority.niceToHave,
        ),
      ],
    ),
    PackingTemplate(
      id: 'road_trip',
      name: 'Road trip',
      description: 'Car essentials, snacks, first-aid, and navigation.',
      items: [
        TemplateItem(
          name: 'Driver license & registration',
          category: PackingCategory.documents,
        ),
        TemplateItem(
          name: 'Car phone mount & USB cable',
          category: PackingCategory.tech,
        ),
        TemplateItem(
          name: 'First-aid kit',
          category: PackingCategory.medicines,
        ),
        TemplateItem(
          name: 'Motion sickness tablets',
          category: PackingCategory.medicines,
          priority: ItemPriority.niceToHave,
        ),
        TemplateItem(
          name: 'Trail mix & snacks',
          category: PackingCategory.foodAndSnacks,
          quantity: 2,
        ),
        TemplateItem(
          name: 'Insulated water bottle',
          category: PackingCategory.foodAndSnacks,
        ),
        TemplateItem(
          name: 'Comfortable driving clothes',
          category: PackingCategory.clothes,
          quantity: 2,
        ),
        TemplateItem(
          name: 'Flashlight',
          category: PackingCategory.other,
          priority: ItemPriority.niceToHave,
        ),
      ],
    ),
  ];

  /// Looks up a template by [id], returning null if unknown.
  static PackingTemplate? findById(String id) {
    for (final template in templates) {
      if (template.id == id) return template;
    }
    return null;
  }
}
