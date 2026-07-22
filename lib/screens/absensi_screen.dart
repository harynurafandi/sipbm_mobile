import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../config/api_config.dart';
import '../models/absensi_model.dart';
import '../widgets/status_badge.dart';

class AbsensiScreen extends StatefulWidget {
  const AbsensiScreen({super.key});

  @override
  State<AbsensiScreen> createState() => _AbsensiScreenState();
}

class _AbsensiScreenState extends State<AbsensiScreen> {
  List<AbsensiModel> _absensis = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final res = await ApiService.get(ApiConfig.absensiEndpoint);
      if (mounted) {
        setState(() {
          _absensis = (res['data'] as List).map((a) => AbsensiModel.fromJson(a)).toList();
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
                  'Rekap Kehadiran Kuliah',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1b3f75)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Daftar rekap riwayat kehadiran presensi kelas perkuliahan.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF94a3b8)),
                ),
                const SizedBox(height: 20),
                _buildStats(),
                const SizedBox(height: 20),
                _buildList(),
              ],
            ),
          );
  }

  Widget _buildStats() {
    final hadir = _absensis.where((a) => a.status == 'Hadir').length;
    final izinSakit = _absensis.where((a) => a.status == 'Izin' || a.status == 'Sakit').length;
    final alpha = _absensis.where((a) => a.status == 'Alpha').length;

    return Row(
      children: [
        _buildStatCard(Icons.access_time, const Color(0xFF204a82), '${_absensis.length}', 'Total'),
        const SizedBox(width: 10),
        _buildStatCard(Icons.check_circle, const Color(0xFF10B981), '$hadir', 'Hadir'),
        const SizedBox(width: 10),
        _buildStatCard(Icons.info, const Color(0xFFF59E0B), '$izinSakit', 'Izin/Sakit'),
        const SizedBox(width: 10),
        _buildStatCard(Icons.cancel, const Color(0xFFF43F5E), '$alpha', 'Alpha'),
      ],
    );
  }

  Widget _buildStatCard(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1e293b))),
            Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF94a3b8), letterSpacing: 0.3)),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_absensis.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(Icons.history, size: 48, color: Color(0xFFcbd5e1)),
            SizedBox(height: 12),
            Text('Belum ada riwayat absensi', style: TextStyle(color: Color(0xFF94a3b8))),
          ],
        ),
      );
    }

    return Column(
      children: _absensis.map((a) => _buildAbsensiItem(a)).toList(),
    );
  }

  Widget _buildAbsensiItem(AbsensiModel a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.jadwalPembelajaran?.kelas?.kodeKelas ?? '-',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF204a82), fontSize: 14),
                ),
                Text(
                  a.jadwalPembelajaran?.kelas?.matakuliah?.namaMk ?? '-',
                  style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                ),
                Text(
                  a.jadwalPembelajaran?.kelas?.dosen?.namaDosen ?? '-',
                  style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 11),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              'Ke-${a.jadwalPembelajaran?.pertemuanKe ?? '-'}',
              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF334155), fontSize: 13),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              a.jadwalPembelajaran?.tanggal ?? '-',
              style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
            ),
          ),
          StatusBadge.absensi(a.status),
        ],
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
