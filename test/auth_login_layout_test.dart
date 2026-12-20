import 'package:diagnosa_cabai_1/auth/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('user and admin use separate legacy login screens', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginScreen(isRegister: false)),
    );

    expect(
      find.text('Silahkan Login untuk melanjutkan ke menu utama'),
      findsOneWidget,
    );
    expect(find.text('Username'), findsNWidgets(2));
    expect(find.text('Admin Login'), findsOneWidget);
    expect(find.text('or Sign In With'), findsOneWidget);

    await tester.tap(find.text('Admin Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Silahkan Login untuk melanjutkan ke menu Admin'),
      findsOneWidget,
    );
    expect(find.text('User/Petani'), findsOneWidget);

    expect(find.text('Registrasi Admin'), findsOneWidget);
    await tester.ensureVisible(find.text('Registrasi Admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrasi Admin'));
    await tester.pumpAndSettle();

    expect(
      find.text('Daftarkan admin pertama untuk database perusahaan ini'),
      findsOneWidget,
    );
    expect(find.text('Username admin yang sudah ada'), findsNothing);
    expect(find.text('Nama lengkap'), findsOneWidget);
  });
}
