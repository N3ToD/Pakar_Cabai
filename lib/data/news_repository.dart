import 'package:flutter/foundation.dart';

class NewsItem {
  const NewsItem({
    required this.title,
    required this.body,
    required this.category,
    required this.source,
    required this.date,
    required this.imageUrl,
    this.photoCaption = '',
    this.hot = false,
  });

  final String title;
  final String body;
  final String category;
  final String source;
  final String date;
  final String imageUrl;
  final String photoCaption;
  final bool hot;
}

const _initialNews = [
  NewsItem(
    title:
        'Harga Cabai Rawit Merah Naik, Petani Diminta Waspadai Cuaca Ekstrem',
    body: '''
Kenaikan harga cabai rawit merah menjadi perhatian petani dan konsumen. Perubahan cuaca dapat memengaruhi hasil panen serta kelancaran pasokan ke pasar, sehingga petani perlu menjaga kondisi tanaman dan memantau perkembangan harga di wilayahnya.

### Kondisi harga dan pasokan
Harga cabai rawit merah dapat berbeda antarwilayah dan berubah mengikuti jumlah pasokan, kualitas panen, serta permintaan pasar. Pasokan yang berkurang dari sentra produksi dapat membuat harga di pasar tujuan lebih mudah berfluktuasi. Petani sebaiknya membandingkan informasi dari beberapa pasar setempat sebelum menentukan waktu dan jalur penjualan.

### Dampak cuaca ekstrem
Hujan lebat dan kelembapan tinggi dapat meningkatkan risiko penyakit pada tanaman dan buah. Kondisi tersebut juga bisa menghambat pemetikan, menurunkan mutu hasil panen, serta memperlambat pengiriman ketika akses jalan terganggu. Dampaknya terhadap produksi dan harga berbeda-beda menurut kondisi kebun dan daerah.

### Imbauan untuk petani
- Periksa drainase kebun dan hindari genangan di sekitar perakaran.
- Pantau gejala penyakit secara rutin; pisahkan buah yang rusak atau terinfeksi.
- Petik dan sortir hasil panen dengan hati-hati agar kualitas tetap terjaga.
- Bandingkan harga dari pasar lokal atau sumber informasi resmi sebelum menjual.
- Catat hasil panen dan harga jual untuk membantu perencanaan musim berikutnya.
''',
    category: 'Peringatan',
    source: 'Info Pertanian',
    date: '7 Des 2026',
    imageUrl:
        'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=800',
    photoCaption:
        'Cabai rawit merah di pasar. Ilustrasi; harga aktual berbeda menurut wilayah.',
    hot: true,
  ),
  NewsItem(
    title: 'Cara Mencegah Antraknosa pada Tanaman Cabai di Musim Hujan',
    body:
        'Periksa tanaman secara rutin, petik buah yang terinfeksi, dan jaga '
        'sirkulasi udara agar kelembapan kebun tetap terkendali.',
    category: 'Tips Budidaya',
    source: 'Tani Maju',
    date: '5 Des 2026',
    imageUrl:
        'https://images.unsplash.com/photo-1583119022894-919a68a3d0e3?w=800',
  ),
  NewsItem(
    title: 'Tips Budidaya Cabai Keriting Agar Panen Melimpah',
    body:
        'Gunakan bibit sehat, berikan nutrisi sesuai fase pertumbuhan, dan '
        'lakukan perawatan tanaman secara teratur.',
    category: 'Tips Budidaya',
    source: 'Agro Media',
    date: '3 Des 2026',
    imageUrl:
        'https://images.unsplash.com/photo-1602237514002-c2d8ae2da393?q=80&w=1374&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D',
  ),
];

class NewsRepository {
  NewsRepository({List<NewsItem>? initialItems})
    : items = ValueNotifier<List<NewsItem>>(
        List.unmodifiable(initialItems ?? _initialNews),
      );

  static final instance = NewsRepository();

  final ValueNotifier<List<NewsItem>> items;

  void add(NewsItem item) {
    items.value = List.unmodifiable([item, ...items.value]);
  }

  void update(NewsItem current, NewsItem updated) {
    final nextItems = List<NewsItem>.of(items.value);
    final index = nextItems.indexOf(current);
    if (index == -1) {
      throw StateError('Berita yang akan diubah sudah tidak tersedia.');
    }
    nextItems[index] = updated;
    items.value = List.unmodifiable(nextItems);
  }

  void remove(NewsItem item) {
    final nextItems = List<NewsItem>.of(items.value);
    if (!nextItems.remove(item)) {
      throw StateError('Berita yang akan dihapus sudah tidak tersedia.');
    }
    items.value = List.unmodifiable(nextItems);
  }
}
