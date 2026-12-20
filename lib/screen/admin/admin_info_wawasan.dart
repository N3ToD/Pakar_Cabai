import 'package:flutter/material.dart';

import 'admin_guide_card.dart';

const _navy = Color(0xFF1B2250);
const _red = Color(0xFFE02B2B);
const _grey = Color(0xFF8A8F9C);
const _bg = Color(0xFFF3F4FA);
const _border = Color(0xFFE3E5F0);
const _image = 'assets/img/cabai_bg.jpeg';

// =============================================================================
// Kartu di Beranda (tidak diubah)
// =============================================================================

class AdminInfoWawasanCard extends StatelessWidget {
  const AdminInfoWawasanCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminGuideCard(
      icon: Icons.layers_outlined,
      title: 'Info & Wawasan',
      subtitle: 'Kelola budidaya',
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const AdminInfoWawasanPage()),
      ),
    );
  }
}

// =============================================================================
// Model
// =============================================================================

enum ArticleType { kiat, peringatan, informasi }

extension on ArticleType {
  String get badge => switch (this) {
    ArticleType.kiat => 'TIPS BUDIDAYA',
    ArticleType.peringatan => 'PERINGATAN',
    ArticleType.informasi => 'INFORMASI',
  };
}

class InfoArticle {
  const InfoArticle({
    required this.type,
    required this.title,
    required this.body,
    required this.date,
    this.featured = false,
  });

  final ArticleType type;
  final String title;
  final String body;
  final String date;
  final bool featured;
}

// =============================================================================
// Halaman Info & Wawasan
// =============================================================================

class AdminInfoWawasanPage extends StatefulWidget {
  const AdminInfoWawasanPage({super.key});

  @override
  State<AdminInfoWawasanPage> createState() => _AdminInfoWawasanPageState();
}

class _AdminInfoWawasanPageState extends State<AdminInfoWawasanPage> {
  // Data contoh. Nanti ganti dengan data dari database/backend.
  final List<InfoArticle> _articles = [
    InfoArticle(
      type: ArticleType.kiat,
      title: 'Tiga Langkah Menjaga Kebun Tetap Sehat',
      body:
          'Pastikan drainase baik, gunakan bibit sehat, dan bersihkan sisa '
          'tanaman untuk menekan risiko penyakit cabai.',
      date: '12 Nov 2026',
    ),
    InfoArticle(
      type: ArticleType.peringatan,
      title: 'Waspadai Antraknosa Saat Musim Hujan',
      body:
          'Kelembapan tinggi mempercepat penyebaran antraknosa. Periksa buah '
          'cabai secara rutin dan segera pisahkan buah yang terinfeksi.',
      date: '10 Nov 2026',
      featured: true,
    ),
  ];

  // null = Semua
  static const _filters = <(ArticleType?, String)>[
    (null, 'Semua'),
    (ArticleType.kiat, 'Kiat'),
    (ArticleType.peringatan, 'Peringatan'),
    (ArticleType.informasi, 'Informasi'),
  ];

  final _searchController = TextEditingController();
  ArticleType? _selectedType;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<InfoArticle> get _filtered {
    final q = _query.trim().toLowerCase();
    return _articles.where((a) {
      final typeOk = _selectedType == null || a.type == _selectedType;
      final textOk =
          q.isEmpty ||
          a.title.toLowerCase().contains(q) ||
          a.body.toLowerCase().contains(q);
      return typeOk && textOk;
    }).toList();
  }

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _formatDate(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add() async {
    final result = await showDialog<InfoArticle>(
      context: context,
      builder: (context) =>
          _ArticleFormDialog(dateLabel: _formatDate(DateTime.now())),
    );
    if (result == null || !mounted) return;
    setState(() => _articles.insert(0, result));
    _toast('Artikel ditambahkan');
  }

  Future<void> _edit(InfoArticle article) async {
    final result = await showDialog<InfoArticle>(
      context: context,
      builder: (context) => _ArticleFormDialog(
        initial: article,
        dateLabel: _formatDate(DateTime.now()),
      ),
    );
    if (result == null || !mounted) return;
    final index = _articles.indexOf(article);
    if (index == -1) return;
    setState(() => _articles[index] = result);
    _toast('Artikel diperbarui');
  }

  Future<void> _delete(InfoArticle article) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus artikel'),
        content: Text('Hapus "${article.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _articles.remove(article));
    _toast('Artikel dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          const _PageHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _titleRow(context),
                const SizedBox(height: 16),
                _searchField(),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in _filters)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChip(
                            label: filter.$2,
                            selected: _selectedType == filter.$1,
                            onTap: () =>
                                setState(() => _selectedType = filter.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Artikel terbaru',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _navy,
                      ),
                    ),
                    Text(
                      '${items.length} artikel',
                      style: const TextStyle(fontSize: 10, color: _grey),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'Tidak ada artikel yang cocok.',
                        style: TextStyle(fontSize: 12, color: _grey),
                      ),
                    ),
                  )
                else
                  for (final article in items)
                    _ArticleCard(
                      article: article,
                      onEdit: () => _edit(article),
                      onDelete: () => _delete(article),
                    ),
              ],
            ),
          ),
        ],
      ),
      // Menekan salah satu tab kembali ke dashboard.
      bottomNavigationBar: _BottomBar(onTap: (_) => Navigator.pop(context)),
    );
  }

  Widget _titleRow(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(side: BorderSide(color: _border)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.pop(context),
            child: const SizedBox(
              width: 38,
              height: 38,
              child: Icon(Icons.chevron_left, color: _navy),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PUSAT PENGETAHUAN',
                style: TextStyle(fontSize: 9, letterSpacing: 1.5, color: _red),
              ),
              SizedBox(height: 2),
              Text(
                'Info & Wawasan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _add,
          style: FilledButton.styleFrom(
            backgroundColor: _red,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            minimumSize: const Size(0, 36),
            textStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('Tambah'),
        ),
      ],
    );
  }

  Widget _searchField() {
    const radius = BorderRadius.all(Radius.circular(16));

    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      style: const TextStyle(fontSize: 12, color: _navy),
      decoration: InputDecoration(
        hintText: 'Cari informasi cabai...',
        hintStyle: const TextStyle(fontSize: 12, color: _grey),
        prefixIcon: const Icon(Icons.search, size: 20, color: _grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: _border),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: _border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: _navy),
        ),
      ),
    );
  }
}

// =============================================================================
// Komponen
// =============================================================================

class _PageHeader extends StatelessWidget {
  const _PageHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: _navy,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 14,
        20,
        16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DASHBOARD',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Pakar Cabai',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _red, width: 2),
            ),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.green.shade700,
              backgroundImage: const AssetImage(_image),
              onBackgroundImageError: (error, stack) {},
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _navy : Colors.white,
      shape: StadiumBorder(side: BorderSide(color: selected ? _navy : _border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : _navy,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({
    required this.article,
    required this.onEdit,
    required this.onDelete,
  });

  final InfoArticle article;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const _imageWidth = 96.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tinggi bagian atas ditentukan oleh teks; gambar mengisi sisi kiri.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 160),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: _imageWidth,
                    child: Image.asset(
                      _image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) =>
                          ColoredBox(color: Colors.green.shade700),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _imageWidth + 12,
                      12,
                      12,
                      12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDEBEB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                article.type.badge,
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                  color: _red,
                                ),
                              ),
                            ),
                            if (article.featured)
                              const Text(
                                'PILIHAN',
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600,
                                  color: _red,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          article.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _navy,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          article.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: _grey,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          article.date,
                          style: const TextStyle(fontSize: 9, color: _grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _border),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Row(
                children: [
                  _ActionButton(
                    label: 'Ubah',
                    background: const Color(0xFFEDEFFA),
                    foreground: _navy,
                    onPressed: onEdit,
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    label: 'Hapus',
                    background: const Color(0xFFFDEBEB),
                    foreground: _red,
                    onPressed: onDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 11),
      ),
      child: Text(label),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onTap});

  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_outlined, 'Beranda'),
    (Icons.add, 'Diagnosis'),
    (Icons.list_alt, 'Log'),
    (Icons.newspaper, 'Berita'),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_items[i].$1, size: 22, color: _grey),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].$2,
                          style: const TextStyle(fontSize: 10, color: _grey),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Dialog form tambah / ubah artikel
// =============================================================================

extension on ArticleType {
  String get label => switch (this) {
    ArticleType.kiat => 'Kiat',
    ArticleType.peringatan => 'Peringatan',
    ArticleType.informasi => 'Informasi',
  };
}

class _ArticleFormDialog extends StatefulWidget {
  const _ArticleFormDialog({required this.dateLabel, this.initial});

  final String dateLabel;
  final InfoArticle? initial;

  @override
  State<_ArticleFormDialog> createState() => _ArticleFormDialogState();
}

class _ArticleFormDialogState extends State<_ArticleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late ArticleType _type;
  late bool _featured;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initial?.title ?? '');
    _bodyController = TextEditingController(text: widget.initial?.body ?? '');
    _type = widget.initial?.type ?? ArticleType.kiat;
    _featured = widget.initial?.featured ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Wajib diisi' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      InfoArticle(
        type: _type,
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        // Saat ubah, tanggal asli dipertahankan.
        date: widget.initial?.date ?? widget.dateLabel,
        featured: _featured,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(isEdit ? 'Ubah Artikel' : 'Tambah Artikel'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bodyController,
                decoration: const InputDecoration(
                  labelText: 'Isi ringkas',
                  border: OutlineInputBorder(),
                ),
                minLines: 3,
                maxLines: 5,
                validator: _required,
              ),
              const SizedBox(height: 14),
              const Text('Kategori', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final type in ArticleType.values)
                    ChoiceChip(
                      label: Text(type.label),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tandai sebagai pilihan'),
                value: _featured,
                activeThumbColor: _navy,
                onChanged: (value) => setState(() => _featured = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _navy),
          onPressed: _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
