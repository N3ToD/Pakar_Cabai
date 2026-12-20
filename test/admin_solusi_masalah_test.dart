import 'package:diagnosa_cabai_1/screen/admin/admin_solusi_masalah.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('admin can add, edit, and delete disease solutions', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AdminSolusiMasalahPage()));

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'Busuk Buah');
    await tester.enterText(fields.at(2), 'Buah memiliki bercak busuk.');
    await tester.enterText(fields.at(3), 'Petik buah yang terinfeksi.');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Busuk Buah'), findsOneWidget);
    expect(find.text('P-004'), findsOneWidget);

    await tester.ensureVisible(find.text('Ubah').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ubah').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Busuk Buah Cabai',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Busuk Buah Cabai'), findsOneWidget);
    expect(find.text('Busuk Buah'), findsNothing);

    await tester.ensureVisible(find.text('Hapus').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Busuk Buah Cabai'), findsNothing);
  });
}
