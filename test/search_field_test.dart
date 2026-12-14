import 'package:flutter_test/flutter_test.dart';
import 'package:klasikmotor_3011/theme/app_theme.dart';
import 'package:klasikmotor_3011/widgets/search_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<String>> pumpSearchField(WidgetTester tester) async {
    final changes = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SearchField(onChanged: changes.add)),
      ),
    );
    return changes;
  }

  testWidgets('tombol hapus hanya muncul saat ada teks', (tester) async {
    await pumpSearchField(tester);
    expect(find.byTooltip('Hapus pencarian'), findsNothing);

    await tester.enterText(find.byType(TextField), 'norton');
    await tester.pump();
    expect(find.byTooltip('Hapus pencarian'), findsOneWidget);
  });

  testWidgets('tombol hapus mengosongkan teks dan memberi tahu induk', (
    tester,
  ) async {
    final changes = await pumpSearchField(tester);

    await tester.enterText(find.byType(TextField), 'norton');
    await tester.pump();
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump();

    expect(find.text('norton'), findsNothing);
    expect(changes, ['norton', '']);
    expect(find.byTooltip('Hapus pencarian'), findsNothing);
  });
}
