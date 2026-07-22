import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../config/api_config.dart';
import '../widgets/status_badge.dart';

class FuzzyScreen extends StatefulWidget {
  const FuzzyScreen({super.key});

  @override
  State<FuzzyScreen> createState() => _FuzzyScreenState();
}

class _FuzzyScreenState extends State<FuzzyScreen> {
  Map<String, dynamic>? _hasil;
  List<dynamic> _krs = [];
  List<dynamic> _absensi = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiService.get(ApiConfig.fuzzyEndpoint);
      if (mounted) {
        setState(() {
          _hasil = res['data']['hasil'];
          _krs = res['data']['krs'] ?? [];
          _absensi = res['data']['absensi'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        await AuthService.logout();
        if (mounted) Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF204a82)))
        : _hasil == null
            ? const Center(child: Text('Data fuzzy tidak tersedia', style: TextStyle(color: Color(0xFF94a3b8))))
            : RefreshIndicator(
                onRefresh: _loadData,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Prediksi Status Akademik Saya',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1b3f75)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Hasil perhitungan fuzzy berdasarkan kehadiran, tugas, dan SKS.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF94a3b8)),
                    ),
                    const SizedBox(height: 24),
                    _buildSkorBesar(),
                    const SizedBox(height: 24),
                    _buildInputCards(),
                    const SizedBox(height: 24),
                    _buildFuzzifikasiInferensi(),
                    const SizedBox(height: 24),
                    _buildKrsAndAbsensi(),
                  ],
                ),
              );
  }

  Widget _buildSkorBesar() {
    final skor = (_hasil!['skor'] ?? 0).toDouble();
    final kategori = _hasil!['kategori'] ?? '';

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Text(
            '${skor.toStringAsFixed(1)}',
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1b3f75),
            ),
          ),
          const Text(
            'Skor Fuzzy Anda (0-100)',
            style: TextStyle(fontSize: 12, color: Color(0xFF94a3b8), letterSpacing: 0.5),
          ),
          const SizedBox(height: 12),
          StatusBadge.fuzzy(kategori),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  Expanded(flex: 35, child: Container(color: const Color(0xFFF43F5E))),
                  Expanded(flex: 25, child: Container(color: const Color(0xFFF59E0B))),
                  Expanded(flex: 40, child: Container(color: const Color(0xFF10B981))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 (RISIKO)', style: TextStyle(fontSize: 10, color: Color(0xFF94a3b8))),
              Text('35', style: TextStyle(fontSize: 10, color: Color(0xFF94a3b8))),
              Text('60', style: TextStyle(fontSize: 10, color: Color(0xFF94a3b8))),
              Text('100 (BAIK)', style: TextStyle(fontSize: 10, color: Color(0xFF94a3b8))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputCards() {
    final input = _hasil!['input'] ?? {};
    final detail = input['detail'] ?? {};

    return Row(
      children: [
        _buildInputCard(
          Icons.person,
          const Color(0xFF10B981),
          '${input['kehadiran'] ?? 0}%',
          'Kehadiran',
          '${detail['total_hadir'] ?? 0} dari ${detail['total_pertemuan'] ?? 0}',
        ),
        const SizedBox(width: 12),
        _buildInputCard(
          Icons.assignment_turned_in,
          const Color(0xFF3B82F6),
          '${input['tugas'] ?? 0}%',
          'Tugas',
          '${detail['tugas_selesai'] ?? 0} dari ${detail['total_tugas'] ?? 0}',
        ),
        const SizedBox(width: 12),
        _buildInputCard(
          Icons.book,
          const Color(0xFF8B5CF6),
          '${input['sks'] ?? 0}',
          'SKS',
          'Beban SKS',
        ),
      ],
    );
  }

  Widget _buildInputCard(IconData icon, Color color, String value, String label, String detail) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1e293b)),
            ),
            Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94a3b8))),
            Text(detail, style: const TextStyle(fontSize: 10, color: Color(0xFF94a3b8))),
          ],
        ),
      ),
    );
  }

  Widget _buildFuzzifikasiInferensi() {
    final fuzz = _hasil!['fuzzifikasi'] ?? {};
    final inferensi = _hasil!['inferensi'] ?? {};

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Fuzzifikasi',
                style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1e293b), fontSize: 14),
              ),
              const Divider(),
              _buildFuzzRow('Kehadiran', fuzz['kehadiran'] ?? {}),
              const SizedBox(height: 12),
              _buildFuzzRow('Tugas', fuzz['tugas'] ?? {}),
              const SizedBox(height: 12),
              _buildFuzzRow('SKS', fuzz['sks'] ?? {}),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Inferensi (27 Aturan Mamdani)',
                style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1e293b), fontSize: 14),
              ),
              const Divider(),
              _buildInferensiBar('RISIKO', (inferensi['RISIKO'] ?? 0).toDouble(), const Color(0xFFF43F5E)),
              const SizedBox(height: 8),
              _buildInferensiBar('CUKUP', (inferensi['CUKUP'] ?? 0).toDouble(), const Color(0xFFF59E0B)),
              const SizedBox(height: 8),
              _buildInferensiBar('BAIK', (inferensi['BAIK'] ?? 0).toDouble(), const Color(0xFF10B981)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFuzzRow(String label, Map<String, dynamic> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF475569), fontSize: 12)),
        const SizedBox(height: 6),
        Row(
          children: data.entries.map((e) {
            final degree = (e.value ?? 0).toDouble();
            final isActive = degree > 0;
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  children: [
                    Text(
                      '${(degree * 100).round()}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: isActive ? const Color(0xFF204a82) : const Color(0xFF94a3b8),
                      ),
                    ),
                    Text(
                      e.key,
                      style: TextStyle(
                        fontSize: 9,
                        color: isActive ? const Color(0xFF204a82) : const Color(0xFF94a3b8),
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInferensiBar(String label, double value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF475569), fontSize: 12)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 20,
              child: Stack(
                children: [
                  Container(color: const Color(0xFFF1F5F9)),
                  FractionallySizedBox(
                    widthFactor: value > 0 ? value : 0.02,
                    child: Container(
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                      child: value > 0
                          ? Center(
                              child: Text(
                                '${(value * 100).round()}%',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKrsAndAbsensi() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kartu Rencana Studi (KRS)',
                style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1e293b), fontSize: 14),
              ),
              const SizedBox(height: 12),
              if (_krs.isEmpty)
                const Text('Belum ada KRS', style: TextStyle(color: Color(0xFF94a3b8), fontSize: 13))
              else
                ..._krs.map((k) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              k['matakuliah']?['nama_mk'] ?? '-',
                              style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF334155), fontSize: 13),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${k['matakuliah']?['sks'] ?? 0}',
                              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF204a82), fontSize: 13),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              k['dosen']?['nama_dosen'] ?? '-',
                              style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Riwayat Kehadiran',
                style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1e293b), fontSize: 14),
              ),
              const SizedBox(height: 12),
              if (_absensi.isEmpty)
                const Text('Belum ada riwayat absensi', style: TextStyle(color: Color(0xFF94a3b8), fontSize: 13))
              else
                ..._absensi.take(10).map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              a['jadwal_pembelajaran']?['kelas']?['matakuliah']?['nama_mk'] ?? '-',
                              style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF334155), fontSize: 13),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Ke-${a['jadwal_pembelajaran']?['pertemuan_ke'] ?? '-'}',
                              style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 13),
                            ),
                          ),
                          StatusBadge.absensi(a['status'] ?? ''),
                        ],
                      ),
                    )),
            ],
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFF1F5F9)),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 2)),
      ],
    );
  }
}
