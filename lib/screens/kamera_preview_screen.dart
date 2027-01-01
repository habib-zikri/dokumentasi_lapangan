import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';

/// Halaman pratinjau kamera langsung menggunakan package [camera].
class KameraPreviewScreen extends StatefulWidget {
  const KameraPreviewScreen({super.key});

  @override
  State<KameraPreviewScreen> createState() => _KameraPreviewScreenState();
}

class _KameraPreviewScreenState extends State<KameraPreviewScreen> {
  CameraController? _controller;
  bool _sedangMemuat = true;
  bool _sedangMengambil = false;
  String? _pesanError;
  bool _izinDitolakPermanen = false;

  @override
  void initState() {
    super.initState();
    _siapkanKamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _siapkanKamera() async {
    setState(() {
      _sedangMemuat = true;
      _pesanError = null;
      _izinDitolakPermanen = false;
    });

    final status = await mintaIzinKamera();
    if (!mounted) return;

    if (status == StatusIzin.ditolak) {
      setState(() {
        _sedangMemuat = false;
        _pesanError = 'Izin kamera ditolak. Berikan izin kamera untuk melihat pratinjau.';
      });
      return;
    }

    if (status == StatusIzin.ditolakPermanen) {
      setState(() {
        _sedangMemuat = false;
        _izinDitolakPermanen = true;
        _pesanError =
            'Izin kamera ditolak permanen. Aktifkan melalui Pengaturan aplikasi.';
      });
      return;
    }

    try {
      final daftarKamera = await availableCameras();
      if (daftarKamera.isEmpty) {
        if (!mounted) return;
        setState(() {
          _sedangMemuat = false;
          _pesanError = 'Tidak ada kamera yang tersedia pada perangkat ini.';
        });
        return;
      }

      // Utamakan kamera belakang
      final kameraBelakang = daftarKamera.firstWhere(
        (k) => k.lensDirection == CameraLensDirection.back,
        orElse: () => daftarKamera.first,
      );

      final controller = CameraController(
        kameraBelakang,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sedangMemuat = false;
        _pesanError = 'Gagal memuat kamera: $e';
      });
    }
  }

  Future<void> _ambilFoto() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _sedangMengambil) {
      return;
    }

    setState(() {
      _sedangMengambil = true;
    });

    try {
      final XFile hasil = await controller.takePicture();
      if (!mounted) return;

      final berhasil = await context
          .read<DokumentasiProvider>()
          .tambahFotoDariCache(hasil.path);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            berhasil
                ? 'Foto berhasil disimpan permanen'
                : 'Gagal menyimpan foto',
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sedangMengambil = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Pratinjau Kamera'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _buildIsi(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: (_controller != null && _controller!.value.isInitialized)
          ? FloatingActionButton.large(
              onPressed: _sedangMengambil ? null : _ambilFoto,
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepPurple,
              tooltip: 'Ambil Foto',
              child: _sedangMengambil
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.camera_alt),
            )
          : null,
    );
  }

  Widget _buildIsi() {
    if (_sedangMemuat) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }

    if (_pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography, color: Colors.white70, size: 64),
              const SizedBox(height: 16),
              Text(
                _pesanError!,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _izinDitolakPermanen
                    ? bukaPengaturanAplikasi
                    : _siapkanKamera,
                child: Text(
                  _izinDitolakPermanen ? 'Buka Pengaturan' : 'Coba Lagi',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: CameraPreview(_controller!),
    );
  }
}