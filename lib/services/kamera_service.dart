import 'package:image_picker/image_picker.dart';

/// Service akses kamera dan galeri perangkat.
///
/// Hasil tangkapan dikompresi dengan [maxWidth] dan [imageQuality]
/// agar berkas foto tidak terlalu besar sebelum disalin permanen.
/// Method mengembalikan path berkas foto, atau null apabila pengguna membatalkan.
class KameraService {
  final ImagePicker _picker = ImagePicker();
  static const double _lebarMaksimum = 1024;
  static const int _kualitasGambar = 60;

  /// Mengambil foto baru dari kamera perangkat (sudah terkompresi).
  Future<String?> ambilDariKamera() async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _lebarMaksimum,
      imageQuality: _kualitasGambar,
    );
    return hasil?.path;
  }

  /// Memilih foto yang sudah ada dari galeri perangkat (sudah terkompresi).
  Future<String?> pilihDariGaleri() async {
    final XFile? hasil = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _lebarMaksimum,
      imageQuality: _kualitasGambar,
    );
    return hasil?.path;
  }
}