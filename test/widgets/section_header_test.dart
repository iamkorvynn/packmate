import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/section_header.dart';

void main() {
  group('SectionHeader', () {
    testWidgets('displays title and optional trailing widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SectionHeader(
              title: 'Packing Categories',
              trailing: TextButton(
                onPressed: () {},
                child: const Text('View all'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Packing Categories'), findsOneWidget);
      expect(find.text('View all'), findsOneWidget);
    });
  });
}
