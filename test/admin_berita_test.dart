import 'package:diagnosa_cabai_1/data/news_content.dart';
import 'package:diagnosa_cabai_1/data/news_repository.dart';
import 'package:diagnosa_cabai_1/screen/admin/admin_berita.dart';
import 'package:diagnosa_cabai_1/screen/homepage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    FlutterQuillLocalizations.delegate,
  ],
  home: home,
);

void main() {
  final repository = NewsRepository.instance;
  late List<NewsItem> originalItems;

  setUp(() {
    originalItems = List<NewsItem>.of(repository.items.value);
  });

  tearDown(() {
    for (final item in List<NewsItem>.of(repository.items.value)) {
      repository.remove(item);
    }
    for (final item in originalItems.reversed) {
      repository.add(item);
    }
  });

  testWidgets('featured news opens its complete article page', (tester) async {
    const title =
        'Harga Cabai Rawit Merah Naik, Petani Diminta Waspadai Cuaca Ekstrem';

    await tester.pumpWidget(_app(const HomePage(isLoggedIn: true)));
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();

    expect(find.text('Peringatan'), findsOneWidget);
    expect(find.text('HOT'), findsOneWidget);
    expect(find.text(title), findsOneWidget);
    expect(find.text('Info Pertanian • 7 Des 2026'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Cabai rawit merah di pasar. Ilustrasi'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.textContaining('Cabai rawit merah di pasar. Ilustrasi'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Berita terkait'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    final articleBody = tester
        .widget<QuillEditor>(find.byType(QuillEditor).last)
        .controller
        .document
        .toPlainText();
    expect(articleBody, contains('Kondisi harga dan pasokan'));
    expect(articleBody, contains('Dampak cuaca ekstrem'));
    expect(articleBody, contains('Imbauan untuk petani'));
    expect(find.text('Berita terkait'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Headline News'), findsOneWidget);
  });

  testWidgets('admin can preview a news item from the management list', (
    tester,
  ) async {
    const title =
        'Harga Cabai Rawit Merah Naik, Petani Diminta Waspadai Cuaca Ekstrem';

    await tester.pumpWidget(_app(const Scaffold(body: AdminBeritaPage())));
    await tester.ensureVisible(find.text('Pratinjau').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pratinjau').first);
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);
    expect(find.text('Peringatan'), findsOneWidget);
    expect(find.text('HOT'), findsOneWidget);
  });

  testWidgets('admin CRUD updates the user headline news', (tester) async {
    const addedTitle = 'Berita Uji Cabai';
    const updatedTitle = 'Berita Uji Cabai Diperbarui';

    await tester.pumpWidget(_app(const Scaffold(body: AdminBeritaPage())));
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    final formFields = find.byType(TextFormField);
    await tester.enterText(formFields.at(0), addedTitle);
    await tester.ensureVisible(find.byType(QuillEditor));
    await tester.pumpAndSettle();
    tester
        .widget<QuillEditor>(find.byType(QuillEditor).first)
        .controller
        .document = Document.fromJson([
      {
        'insert': 'Ringkasan berita uji.',
        'attributes': {'bold': true},
      },
      {'insert': '\n'},
    ]);
    await tester.pump();
    await tester.enterText(formFields.at(1), 'Informasi');
    await tester.enterText(formFields.at(2), 'Pakar Cabai');
    await tester.enterText(formFields.at(3), '8 Des 2026');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(repository.items.value.first.title, addedTitle);
    final savedDocument = newsDocumentFromBody(
      repository.items.value.first.body,
    );
    expect(
      savedDocument.toDelta().toJson().any((operation) {
        final attributes = operation['attributes'];
        return attributes != null && attributes['bold'] == true;
      }),
      isTrue,
    );

    await tester.pumpWidget(_app(const HomePage(isLoggedIn: true)));
    await tester.pump();
    expect(find.text(addedTitle), findsOneWidget);

    await tester.pumpWidget(_app(const Scaffold(body: AdminBeritaPage())));
    await tester.ensureVisible(find.text('Ubah').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ubah').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), updatedTitle);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_app(const HomePage(isLoggedIn: true)));
    await tester.pump();
    expect(find.text(updatedTitle), findsOneWidget);
    expect(find.text(addedTitle), findsNothing);

    await tester.pumpWidget(_app(const Scaffold(body: AdminBeritaPage())));
    await tester.ensureVisible(find.text('Hapus').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_app(const HomePage(isLoggedIn: true)));
    await tester.pump();
    expect(find.text(updatedTitle), findsNothing);
  });
}
