import 'package:flutter/material.dart';

import 'package:diagnosa_cabai_1/constants/app_colors.dart';

class HistoryDiagnosaScreen extends StatelessWidget {
  const HistoryDiagnosaScreen({super.key});

  static const _historyByDate = [
    _HistoryDateGroup(
      date: '6 Desember 2026',
      blocks: [
        _HistoryBlock(
          name: 'Blok A-01',
          records: [
            _HistoryRecord(
              time: '09.15',
              result: 'Antraknosa (Busuk Buah)',
              confidence: 85,
            ),
          ],
        ),
        _HistoryBlock(
          name: 'Blok B-02',
          records: [
            _HistoryRecord(
              time: '08.40',
              result: 'Bercak Daun Cercospora',
              confidence: 72,
            ),
          ],
        ),
      ],
    ),
    _HistoryDateGroup(
      date: '5 Desember 2026',
      blocks: [
        _HistoryBlock(
          name: 'Blok A-01',
          records: [
            _HistoryRecord(
              time: '14.20',
              result: 'Antraknosa (Busuk Buah)',
              confidence: 91,
            ),
          ],
        ),
        _HistoryBlock(
          name: 'Blok C-03',
          records: [
            _HistoryRecord(
              time: '10.05',
              result: 'Layu Fusarium',
              confidence: 78,
            ),
          ],
        ),
      ],
    ),
    _HistoryDateGroup(
      date: '3 Desember 2026',
      blocks: [
        _HistoryBlock(
          name: 'Blok B-02',
          records: [
            _HistoryRecord(
              time: '11.30',
              result: 'Bercak Daun Cercospora',
              confidence: 80,
            ),
          ],
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Riwayat Diagnosa'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        itemCount: _historyByDate.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const _StaticDataNotice();
          }

          return _DateHistorySection(group: _historyByDate[index - 1]);
        },
      ),
    );
  }
}

class _StaticDataNotice extends StatelessWidget {
  const _StaticDataNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColors.primaryColor, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Data berikut masih contoh. Riwayat akan terisi dari hasil diagnosis setelah penyimpanan data diterapkan.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateHistorySection extends StatelessWidget {
  final _HistoryDateGroup group;

  const _DateHistorySection({required this.group});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                group.date,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final block in group.blocks) ...[
            _BlockHistorySection(block: block),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _BlockHistorySection extends StatelessWidget {
  final _HistoryBlock block;

  const _BlockHistorySection({required this.block});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              color: AppColors.lightTextColor,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              block.name,
              style: const TextStyle(
                color: AppColors.darkTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final record in block.records)
          _DiagnosisRecordCard(record: record),
      ],
    );
  }
}

class _DiagnosisRecordCard extends StatelessWidget {
  final _HistoryRecord record;

  const _DiagnosisRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.eco_outlined,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.result,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppColors.lightTextColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      record.time,
                      style: const TextStyle(
                        color: AppColors.lightTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${record.confidence}%',
                style: const TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Text(
                'kepastian',
                style: TextStyle(color: AppColors.lightTextColor, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryDateGroup {
  final String date;
  final List<_HistoryBlock> blocks;

  const _HistoryDateGroup({required this.date, required this.blocks});
}

class _HistoryBlock {
  final String name;
  final List<_HistoryRecord> records;

  const _HistoryBlock({required this.name, required this.records});
}

class _HistoryRecord {
  final String time;
  final String result;
  final int confidence;

  const _HistoryRecord({
    required this.time,
    required this.result,
    required this.confidence,
  });
}
