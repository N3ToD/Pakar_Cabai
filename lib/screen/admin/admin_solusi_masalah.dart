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

class AdminSolusiMasalahCard extends StatelessWidget {
  const AdminSolusiMasalahCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminGuideCard(
      icon: Icons.explore_outlined,
      title: 'Solusi Masalah',
      subtitle: 'Cari penyakit',
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const AdminSolusiMasalahPage()),
      ),
    );
  }
}

// =============================================================================
// Model
// =============================================================================

enum Severity { ringan, sedang, berat }

extension on Severity {
  String get label => switch (this) {
    Severity.ringan => 'Ringan',
    Severity.sedang => 'Sedang',
    Severity.berat => 'Berat',
  };

  Color get color => switch (this) {
    Severity.ringan => const Color(0xFF1E9E6A),
    Severity.sedang => const Color(0xFFC77700),
    Severity.berat => _red,
  };

  Color get background => switch (this) {
    Severity.ringan => const Color(0xFFE3F6EE),
    Severity.sedang => const Color(0xFFFFF4E5),
    Severity.berat => const Color(0xFFFDEBEB),
  };
}

class DiseaseInfo {
  const DiseaseInfo({
    required this.code,
    required this.name,
    required this.severity,
    required this.description,
    required this.solutions,
    this.active = true,
  });

  final String code;
  final String name;
  final Severity severity;
  final String description;
  final List<String> solutions;
  final bool active;
}

// =============================================================================
// Halaman Solusi Masalah
// =============================================================================

class AdminSolusiMasalahPage extends StatefulWidget {
  const AdminSolusiMasalahPage({super.key});

  @override
  State<AdminSolusiMasalahPage> createState() => _AdminSolusiMasalahPageState();
}

class _AdminSolusiMasalahPageState extends State<AdminSolusiMasalahPage> {
  // Data contoh. Nanti ganti dengan data dari database/backend.
  // Langkah penanganan di bawah hanya contoh, silakan sesuaikan dengan
  // materi/pakar Anda.
  final List<DiseaseInfo> _diseases = [
    const DiseaseInfo(
      code: 'P-003',
      name: 'Keriting Daun',
      severity: Severity.sedang,
      description:
          'Daun muda menggulung, mengerut, berukuran kecil, dan '
          'pertumbuhan tanaman menjadi kerdil.',
      solutions: [
        'Cabut dan musnahkan tanaman yang bergejala agar tidak menular.',
        'Kendalikan serangga penular seperti kutu kebul dan thrips.',
        'Gunakan bibit sehat dan jaga kebersihan gulma di sekitar kebun.',
      ],
    ),
    const DiseaseInfo(
      code: 'P-002',
      name: 'Layu Fusarium',
      severity: Severity.sedang,
      description:
          'Daun bagian bawah menguning, tanaman layu pada siang hari, '
          'dan jaringan pembuluh batang berwarna cokelat.',
      solutions: [
        'Cabut tanaman terinfeksi beserta tanah di sekitar akarnya.',
        'Perbaiki drainase agar tanah tidak tergenang.',
        'Lakukan pergiliran tanaman dan hindari melukai akar saat merawat.',
      ],
    ),
    const DiseaseInfo(
      code: 'P-001',
      name: 'Antraknosa',
      severity: Severity.berat,
      description:
          'Bercak cokelat kehitaman berbentuk cekung pada buah yang '
          'kemudian meluas dan membuat buah membusuk.',
      solutions: [
        'Petik dan musnahkan buah yang terinfeksi.',
        'Jaga jarak tanam agar sirkulasi udara baik dan daun cepat kering.',
        'Gunakan fungisida sesuai anjuran pada musim hujan.',
      ],
    ),
  ];

  final _searchController = TextEditingController();
  Severity? _selected; // null = Semua
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DiseaseInfo> get _filtered {
    final q = _query.trim().toLowerCase();
    return _diseases.where((d) {
      final severityOk = _selected == null || d.severity == _selected;
      final textOk =
          q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.code.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q);
      return severityOk && textOk;
    }).toList();
  }

  String get _nextCode {
    var highest = 0;
    for (final disease in _diseases) {
      final number = int.tryParse(disease.code.split('-').last);
      if (number != null && number > highest) highest = number;
    }
    return 'P-${(highest + 1).toString().padLeft(3, '0')}';
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add() async {
    final result = await showDialog<DiseaseInfo>(
      context: context,
      builder: (context) => _DiseaseFormDialog(code: _nextCode),
    );
    if (result == null || !mounted) return;
    setState(() => _diseases.insert(0, result));
    _toast('Solusi penyakit ditambahkan');
  }

  Future<void> _edit(DiseaseInfo disease) async {
    final result = await showDialog<DiseaseInfo>(
      context: context,
      builder: (context) => _DiseaseFormDialog(initial: disease),
    );
    if (result == null || !mounted) return;
    final index = _diseases.indexOf(disease);
    if (index == -1) return;
    setState(() => _diseases[index] = result);
    _toast('Solusi penyakit diperbarui');
  }

  Future<void> _delete(DiseaseInfo disease) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus solusi'),
        content: Text('Hapus data "${disease.name}"?'),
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
    setState(() => _diseases.remove(disease));
    _toast('Solusi penyakit dihapus');
  }

  void _showSolution(DiseaseInfo disease) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    disease.code,
                    style: const TextStyle(fontSize: 11, color: _red),
                  ),
                  _SeverityBadge(severity: disease.severity),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                disease.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Gejala',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                disease.description,
                style: const TextStyle(fontSize: 12, color: _grey, height: 1.4),
              ),
              const SizedBox(height: 16),
              const Text(
                'Langkah penanganan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _navy,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < disease.solutions.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEDEFFA),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _navy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          disease.solutions[i],
                          style: const TextStyle(
                            fontSize: 12,
                            color: _navy,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _navy),
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
                const _InfoBanner(),
                const SizedBox(height: 14),
                _searchField(),
                const SizedBox(height: 12),
                _filterRow(),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Penyakit cabai',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _navy,
                      ),
                    ),
                    Text(
                      '${items.length} ditemukan',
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
                        'Penyakit tidak ditemukan.',
                        style: TextStyle(fontSize: 12, color: _grey),
                      ),
                    ),
                  )
                else
                  for (final disease in items)
                    _DiseaseCard(
                      disease: disease,
                      onTapSolution: () => _showSolution(disease),
                      onEdit: () => _edit(disease),
                      onDelete: () => _delete(disease),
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
                'KENALI PENYAKIT',
                style: TextStyle(fontSize: 9, letterSpacing: 1.5, color: _red),
              ),
              SizedBox(height: 2),
              Text(
                'Solusi Masalah',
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
        hintText: 'Cari penyakit atau gejala...',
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

  Widget _filterRow() {
    final filters = <(Severity?, String)>[
      (null, 'Semua'),
      for (final s in Severity.values) (s, s.label),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in filters)
          _FilterChip(
            label: filter.$2,
            selected: _selected == filter.$1,
            onTap: () => setState(() => _selected = filter.$1),
          ),
      ],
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

class _InfoBanner extends StatelessWidget {
  const _InfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEDEFFA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.explore_outlined, size: 20, color: _navy),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Temukan penyakit dari gejala yang terlihat.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Baca penyebab dan langkah penanganan untuk setiap masalah.',
                  style: TextStyle(fontSize: 10, color: Colors.white70),
                ),
              ],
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

class _SeverityBadge extends StatelessWidget {
  const _SeverityBadge({required this.severity});

  final Severity severity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: severity.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: severity.color.withAlpha(90)),
      ),
      child: Text(
        severity.label.toUpperCase(),
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: severity.color,
        ),
      ),
    );
  }
}

class _DiseaseCard extends StatelessWidget {
  const _DiseaseCard({
    required this.disease,
    required this.onTapSolution,
    required this.onEdit,
    required this.onDelete,
  });

  final DiseaseInfo disease;
  final VoidCallback onTapSolution;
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
            Stack(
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
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xB31B2250),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      disease.code,
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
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
                          _SeverityBadge(severity: disease.severity),
                          Text(
                            disease.active ? 'Aktif' : 'Nonaktif',
                            style: const TextStyle(fontSize: 8, color: _grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        disease.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        disease.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: _grey,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: onTapSolution,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Lihat solusi →',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _red,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 1, color: _border),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Row(
                children: [
                  _DiseaseActionButton(
                    label: 'Ubah',
                    background: const Color(0xFFEDEFFA),
                    foreground: _navy,
                    onPressed: onEdit,
                  ),
                  const SizedBox(width: 8),
                  _DiseaseActionButton(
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

class _DiseaseActionButton extends StatelessWidget {
  const _DiseaseActionButton({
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

class _DiseaseFormDialog extends StatefulWidget {
  const _DiseaseFormDialog({this.initial, this.code});

  final DiseaseInfo? initial;
  final String? code;

  @override
  State<_DiseaseFormDialog> createState() => _DiseaseFormDialogState();
}

class _DiseaseFormDialogState extends State<_DiseaseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _solutionsController;
  late Severity _severity;
  late bool _active;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(
      text: widget.initial?.code ?? widget.code ?? '',
    );
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.initial?.description ?? '',
    );
    _solutionsController = TextEditingController(
      text: widget.initial?.solutions.join('\n') ?? '',
    );
    _severity = widget.initial?.severity ?? Severity.ringan;
    _active = widget.initial?.active ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _solutionsController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Wajib diisi' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final solutions = _solutionsController.text
        .split('\n')
        .map((solution) => solution.trim())
        .where((solution) => solution.isNotEmpty)
        .toList();
    Navigator.pop(
      context,
      DiseaseInfo(
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        severity: _severity,
        description: _descriptionController.text.trim(),
        solutions: solutions,
        active: _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(isEdit ? 'Ubah Solusi Penyakit' : 'Tambah Solusi Penyakit'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _codeController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Kode penyakit',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama penyakit',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Gejala / deskripsi',
                  border: OutlineInputBorder(),
                ),
                minLines: 2,
                maxLines: 4,
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _solutionsController,
                decoration: const InputDecoration(
                  labelText: 'Langkah penanganan',
                  hintText: 'Tulis satu langkah per baris',
                  border: OutlineInputBorder(),
                ),
                minLines: 3,
                maxLines: 6,
                validator: _required,
              ),
              const SizedBox(height: 14),
              const Text('Tingkat keparahan', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final severity in Severity.values)
                    ChoiceChip(
                      label: Text(severity.label),
                      selected: _severity == severity,
                      onSelected: (_) => setState(() => _severity = severity),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Status aktif'),
                value: _active,
                activeThumbColor: _navy,
                onChanged: (value) => setState(() => _active = value),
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
