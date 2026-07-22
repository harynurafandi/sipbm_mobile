class AbsensiModel {
  final int id;
  final int jadwalId;
  final String mahasiswaNim;
  final String status;
  final String? keterangan;
  final AbsensiJadwal? jadwalPembelajaran;

  AbsensiModel({
    required this.id,
    required this.jadwalId,
    required this.mahasiswaNim,
    required this.status,
    this.keterangan,
    this.jadwalPembelajaran,
  });

  factory AbsensiModel.fromJson(Map<String, dynamic> json) {
    return AbsensiModel(
      id: json['id'] ?? 0,
      jadwalId: json['jadwal_id'] ?? 0,
      mahasiswaNim: json['mahasiswa_nim'] ?? '',
      status: json['status'] ?? '',
      keterangan: json['keterangan'],
      jadwalPembelajaran: json['jadwal_pembelajaran'] != null
          ? AbsensiJadwal.fromJson(json['jadwal_pembelajaran'])
          : null,
    );
  }
}

class AbsensiJadwal {
  final int pertemuanKe;
  final String tanggal;
  final AbsensiKelas? kelas;

  AbsensiJadwal({required this.pertemuanKe, required this.tanggal, this.kelas});

  factory AbsensiJadwal.fromJson(Map<String, dynamic> json) {
    return AbsensiJadwal(
      pertemuanKe: json['pertemuan_ke'] ?? 0,
      tanggal: json['tanggal'] ?? '',
      kelas: json['kelas'] != null ? AbsensiKelas.fromJson(json['kelas']) : null,
    );
  }
}

class AbsensiKelas {
  final String kodeKelas;
  final AbsensiMatakuliah? matakuliah;
  final AbsensiDosen? dosen;

  AbsensiKelas({required this.kodeKelas, this.matakuliah, this.dosen});

  factory AbsensiKelas.fromJson(Map<String, dynamic> json) {
    return AbsensiKelas(
      kodeKelas: json['kode_kelas'] ?? '',
      matakuliah: json['matakuliah'] != null ? AbsensiMatakuliah.fromJson(json['matakuliah']) : null,
      dosen: json['dosen'] != null ? AbsensiDosen.fromJson(json['dosen']) : null,
    );
  }
}

class AbsensiMatakuliah {
  final String namaMk;
  AbsensiMatakuliah({required this.namaMk});
  factory AbsensiMatakuliah.fromJson(Map<String, dynamic> json) {
    return AbsensiMatakuliah(namaMk: json['nama_mk'] ?? '');
  }
}

class AbsensiDosen {
  final String namaDosen;
  AbsensiDosen({required this.namaDosen});
  factory AbsensiDosen.fromJson(Map<String, dynamic> json) {
    return AbsensiDosen(namaDosen: json['nama_dosen'] ?? '');
  }
}
