class MahasiswaModel {
  final String nim;
  final String nama;
  final String? tempatLahir;
  final String? tanggalLahir;
  final String? jenisKelamin;
  final String? agama;
  final String? noTelepon;
  final String? email;
  final String? asalSekolah;
  final String? namaWali;
  final String? fakultas;
  final String? prodi;
  final int? tahunMasuk;
  final String? statusMahasiswa;
  final String? alamat;

  MahasiswaModel({
    required this.nim,
    required this.nama,
    this.tempatLahir,
    this.tanggalLahir,
    this.jenisKelamin,
    this.agama,
    this.noTelepon,
    this.email,
    this.asalSekolah,
    this.namaWali,
    this.fakultas,
    this.prodi,
    this.tahunMasuk,
    this.statusMahasiswa,
    this.alamat,
  });

  factory MahasiswaModel.fromJson(Map<String, dynamic> json) {
    return MahasiswaModel(
      nim: json['nim'] ?? '',
      nama: json['nama'] ?? '',
      tempatLahir: json['tempat_lahir'],
      tanggalLahir: json['tanggal_lahir'],
      jenisKelamin: json['jenis_kelamin'],
      agama: json['agama'],
      noTelepon: json['no_telepon'],
      email: json['email'],
      asalSekolah: json['asal_sekolah'],
      namaWali: json['nama_wali'],
      fakultas: json['fakultas'],
      prodi: json['prodi'],
      tahunMasuk: json['tahun_masuk'],
      statusMahasiswa: json['status_mahasiswa'],
      alamat: json['alamat'],
    );
  }
}
