import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;

  const StatusBadge({super.key, required this.text, required this.color});

  factory StatusBadge.jadwal(String status) {
    switch (status) {
      case 'Selesai':
        return StatusBadge(text: status, color: const Color(0xFF10B981));
      case 'Berlangsung':
        return StatusBadge(text: status, color: const Color(0xFFF59E0B));
      case 'Dibatalkan':
        return StatusBadge(text: status, color: const Color(0xFFF43F5E));
      default:
        return StatusBadge(text: status, color: const Color(0xFF3B82F6));
    }
  }

  factory StatusBadge.absensi(String status) {
    switch (status) {
      case 'Hadir':
        return StatusBadge(text: status, color: const Color(0xFF10B981));
      case 'Izin':
        return StatusBadge(text: status, color: const Color(0xFFF59E0B));
      case 'Sakit':
        return StatusBadge(text: status, color: const Color(0xFF3B82F6));
      case 'Alpha':
        return StatusBadge(text: status, color: const Color(0xFFF43F5E));
      default:
        return StatusBadge(text: status, color: Colors.grey);
    }
  }

  factory StatusBadge.jenis(String jenis) {
    switch (jenis) {
      case 'Materi':
        return StatusBadge(text: jenis, color: const Color(0xFF0EA5E9));
      case 'Tugas':
        return StatusBadge(text: jenis, color: const Color(0xFFF59E0B));
      case 'Absensi':
        return StatusBadge(text: jenis, color: const Color(0xFF10B981));
      default:
        return StatusBadge(text: jenis, color: const Color(0xFF3B82F6));
    }
  }

  factory StatusBadge.fuzzy(String kategori) {
    switch (kategori) {
      case 'BAIK':
        return StatusBadge(text: 'Status Akademik: $kategori', color: const Color(0xFF10B981));
      case 'CUKUP':
        return StatusBadge(text: 'Status Akademik: $kategori', color: const Color(0xFFF59E0B));
      case 'RISIKO':
        return StatusBadge(text: 'Status Akademik: $kategori', color: const Color(0xFFF43F5E));
      default:
        return StatusBadge(text: kategori, color: Colors.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
