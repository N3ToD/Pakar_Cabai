import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:diagnosa_cabai_1/constants/app_colors.dart';
import 'package:diagnosa_cabai_1/constants/api_config.dart';

class HistoryDiagnosaScreen extends StatefulWidget {
  const HistoryDiagnosaScreen({super.key});

  @override
  State<HistoryDiagnosaScreen> createState() => _HistoryDiagnosaScreenState();
}

class _HistoryDiagnosaScreenState extends State<HistoryDiagnosaScreen> {
  List<_HistoryDateGroup> _historyByDate = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('id_user');
      if (userId == null || userId <= 0) {
        throw Exception('Sesi pengguna tidak ditemukan.');
      }

      final response = await http
          .get(apiUri('user_data.php?user_id=$userId'))
          .timeout(const Duration(seconds: 20));
      final decoded = jsonDecode(response.body);
      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['status'] != 'success') {
        throw Exception(
          decoded is Map ? decoded['message'] : 'Gagal memuat riwayat.',
        );
      }

      final history = <_HistoryDateGroup>[];
      if (decoded['history'] is List) {
        for (final dateItem in decoded['history'] as List) {
          if (dateItem is! Map) continue;
          final blocks = <_HistoryBlock>[];
          if (dateItem['blocks'] is List) {
            for (final blockItem in dateItem['blocks'] as List) {
              if (blockItem is! Map) continue;
              final records = <_HistoryRecord>[];
              if (blockItem['records'] is List) {
                for (final recordItem in blockItem['records'] as List) {
                  if (recordItem is! Map) continue;
                  records.add(
                    _HistoryRecord(
                      time: recordItem['time']?.toString() ?? '-',
                      result: recordItem['result']?.toString() ?? '-',
                      confidence:
                          (recordItem['confidence'] as num?)?.toInt() ?? 0,
                    ),
                  );
                }
              }
              blocks.add(
                _HistoryBlock(
                  name: blockItem['name']?.toString() ?? '-',
                  records: records,
                ),
              );
            }
          }
          history.add(
            _HistoryDateGroup(
              date: dateItem['date']?.toString() ?? '-',
              blocks: blocks,
            ),
          );
        }
      }

      if (!mounted) return;
      setState(() {
        _historyByDate = history;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Riwayat Diagnosa'),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadHistory,
              child: _historyByDate.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      children: const [_EmptyHistoryNotice()],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      itemCount: _historyByDate.length,
                      itemBuilder: (context, index) =>
                          _DateHistorySection(group: _historyByDate[index]),
                    ),
            ),
    );
  }
}

class _EmptyHistoryNotice extends StatelessWidget {
  const _EmptyHistoryNotice();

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
              'Belum ada riwayat diagnosa. Hasil diagnosa yang sudah diselesaikan akan tampil di sini.',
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
