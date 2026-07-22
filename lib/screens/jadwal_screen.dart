import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../config/api_config.dart';
import '../models/jadwal_model.dart';
import '../widgets/status_badge.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  List<JadwalModel> _jadwals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiService.get(ApiConfig.jadwalEndpoint);
      if (mounted) {
        setState(() {
          _jadwals = (res['data'] as List).map((j) => JadwalModel.fromJson(j)).toList();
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
        : RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Agenda Kelas & Jadwal Kuliah',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1b3f75)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Daftar jadwal perkuliahan untuk kelas yang Anda ikuti.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF94a3b8)),
                ),
                const SizedBox(height: 20),
                _buildStats(),
                const SizedBox(height: 20),
                _buildTable(),
              ],
            ),
          );
  }

  Widget _buildStats() {
    final totalKelas = _jadwals.map((j) => j.kelasId).toSet().length;
    final selesai = _jadwals.where((j) => j.status == 'Selesai').length;

    return Row(
      children: [
        _buildStatCard(Icons.book, const Color(0xFF204a82), '$totalKelas', 'Kelas Diikuti'),
        const SizedBox(width: 12),
        _buildStatCard(Icons.calendar_month, const Color(0xFF6366F1), '${_jadwals.length}', 'Total Pertemuan'),
        const SizedBox(width: 12),
        _buildStatCard(Icons.check_circle, const Color(0xFF10B981), '$selesai', 'Selesai'),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1e293b))),
                Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94a3b8), letterSpacing: 0.3)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    if (_jadwals.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(Icons.event_busy, size: 48, color: Color(0xFFcbd5e1)),
            SizedBox(height: 12),
            Text('Belum ada jadwal perkuliahan', style: TextStyle(color: Color(0xFF94a3b8))),
          ],
        ),
      );
    }

    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: _jadwals.map((j) => _buildJadwalItem(j)).toList(),
      ),
    );
  }

  Widget _buildJadwalItem(JadwalModel j) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 160,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    j.kelas?.kodeKelas ?? '-',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF204a82), fontSize: 14),
                  ),
                  Text(
                    j.kelas?.matakuliah?.namaMk ?? '-',
                    style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 100,
              child: Text(
                j.kelas?.dosen?.namaDosen ?? '-',
                style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Ke-${j.pertemuanKe}',
              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF334155), fontSize: 13),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${j.tanggal}',
                    style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                  ),
                  Text(
                    '${j.jamMulai.substring(0, 5)} - ${j.jamSelesai.substring(0, 5)}',
                    style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                j.ruangan,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge.jadwal(j.status),
          ],
        ),
      ),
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
