import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../data/news_content.dart';
import '../../data/news_repository.dart';
import '../news_detail_page.dart';

const _navy = Color(0xFF1B2250);
const _red = Color(0xFFE02B2B);
const _grey = Color(0xFF8A8F9C);
const _border = Color(0xFFE3E5F0);

class AdminBeritaPage extends StatelessWidget {
  const AdminBeritaPage({super.key});

  NewsRepository get _repository => NewsRepository.instance;

  String _todayLabel() {
    const months = [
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
    final today = DateTime.now();
    return '${today.day} ${months[today.month - 1]} ${today.year}';
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add(BuildContext context) async {
    final item = await showDialog<NewsItem>(
      context: context,
      builder: (context) => _NewsFormDialog(dateLabel: _todayLabel()),
    );
    if (item == null || !context.mounted) return;
    _repository.add(item);
    _toast(context, 'Berita ditambahkan');
  }

  Future<void> _edit(BuildContext context, NewsItem current) async {
    final updated = await showDialog<NewsItem>(
      context: context,
      builder: (context) =>
          _NewsFormDialog(dateLabel: _todayLabel(), initial: current),
    );
    if (updated == null || !context.mounted) return;
    _repository.update(current, updated);
    _toast(context, 'Berita diperbarui');
  }

  Future<void> _delete(BuildContext context, NewsItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus berita'),
        content: Text('Hapus "${item.title}"?'),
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
    if (confirmed != true || !context.mounted) return;
    _repository.remove(item);
    _toast(context, 'Berita dihapus');
  }

  void _preview(BuildContext context, NewsItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NewsDetailPage(article: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<NewsItem>>(
      valueListenable: _repository.items,
      builder: (context, items, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Berita Cabai',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _add(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah'),
                style: FilledButton.styleFrom(
                  backgroundColor: _red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Belum ada berita.',
                  style: TextStyle(fontSize: 12, color: _grey),
                ),
              ),
            )
          else
            for (final item in items)
              _BeritaCard(
                item: item,
                onEdit: () => _edit(context, item),
                onDelete: () => _delete(context, item),
                onPreview: () => _preview(context, item),
              ),
        ],
      ),
    );
  }
}

class _BeritaCard extends StatelessWidget {
  const _BeritaCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onPreview,
  });

  final NewsItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 76,
                      height: 76,
                      child: item.imageUrl.trim().isEmpty
                          ? Image.asset(
                              'assets/img/cabai_bg.jpeg',
                              fit: BoxFit.cover,
                            )
                          : Image.network(
                              item.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stack) =>
                                  Image.asset(
                                    'assets/img/cabai_bg.jpeg',
                                    fit: BoxFit.cover,
                                  ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: _red,
                                ),
                              ),
                            ),
                            if (item.hot)
                              const Text(
                                'HOT',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: _red,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _navy,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.source} • ${item.date}',
                          style: const TextStyle(fontSize: 9, color: _grey),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          newsBodyPlainText(item.body),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: _grey,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _border),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  _ActionButton(
                    label: 'Pratinjau',
                    background: const Color(0xFFE7F3E8),
                    foreground: const Color(0xFF22722B),
                    onPressed: onPreview,
                  ),
                  const SizedBox(width: 8),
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

class _NewsFormDialog extends StatefulWidget {
  const _NewsFormDialog({required this.dateLabel, this.initial});

  final String dateLabel;
  final NewsItem? initial;

  @override
  State<_NewsFormDialog> createState() => _NewsFormDialogState();
}

class _NewsFormDialogState extends State<_NewsFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final QuillController _bodyController;
  late final TextEditingController _categoryController;
  late final TextEditingController _sourceController;
  late final TextEditingController _dateController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _photoCaptionController;
  late bool _hot;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initial?.title ?? '');
    _bodyController = QuillController.basic()
      ..document = newsDocumentFromBody(widget.initial?.body ?? '');
    _categoryController = TextEditingController(
      text: widget.initial?.category ?? '',
    );
    _sourceController = TextEditingController(
      text: widget.initial?.source ?? 'Pakar Cabai',
    );
    _dateController = TextEditingController(
      text: widget.initial?.date ?? widget.dateLabel,
    );
    _imageUrlController = TextEditingController(
      text: widget.initial?.imageUrl ?? '',
    );
    _photoCaptionController = TextEditingController(
      text: widget.initial?.photoCaption ?? '',
    );
    _hot = widget.initial?.hot ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _categoryController.dispose();
    _sourceController.dispose();
    _dateController.dispose();
    _imageUrlController.dispose();
    _photoCaptionController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Wajib diisi' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      NewsItem(
        title: _titleController.text.trim(),
        body: newsBodyFromDocument(_bodyController.document),
        category: _categoryController.text.trim(),
        source: _sourceController.text.trim(),
        date: _dateController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        photoCaption: _photoCaptionController.text.trim(),
        hot: _hot,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(isEdit ? 'Ubah Berita' : 'Tambah Berita'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul berita',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              const SizedBox(height: 12),
              FormField<String>(
                validator: (_) =>
                    _bodyController.document.toPlainText().trim().isEmpty
                    ? 'Isi berita wajib diisi'
                    : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Isi berita',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: _border),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: QuillSimpleToolbar(
                        controller: _bodyController,
                        config: const QuillSimpleToolbarConfig(
                          showFontFamily: false,
                          showSmallButton: false,
                          showLineHeightButton: false,
                          showBackgroundColorButton: false,
                          showListCheck: false,
                          showCodeBlock: false,
                          showSearchButton: false,
                          showSubscript: false,
                          showSuperscript: false,
                          showAlignmentButtons: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 250,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: field.hasError ? _red : _border,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: QuillEditor.basic(
                        controller: _bodyController,
                        config: const QuillEditorConfig(
                          padding: EdgeInsets.all(12),
                          placeholder: 'Tulis isi berita di sini...',
                        ),
                      ),
                    ),
                    if (field.hasError) ...[
                      const SizedBox(height: 5),
                      Text(
                        field.errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    const Text(
                      'Gunakan toolbar untuk format teks, heading, daftar, tautan, dan warna.',
                      style: TextStyle(fontSize: 10, color: _grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  hintText: 'Contoh: Tips Budidaya',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sourceController,
                decoration: const InputDecoration(
                  labelText: 'Sumber berita',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  hintText: 'Contoh: 8 Des 2026',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL gambar (opsional)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _photoCaptionController,
                decoration: const InputDecoration(
                  labelText: 'Keterangan foto (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tandai HOT'),
                value: _hot,
                activeThumbColor: _navy,
                onChanged: (value) => setState(() => _hot = value),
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
