import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import '../models/foto_dokumentasi.dart';
import '../utils/format_ukuran.dart';
import '../utils/izin_perangkat.dart';

class DetailFotoScreen extends StatelessWidget {
  final FotoDokumentasi foto;
  final String pathFoto;

  const DetailFotoScreen({
    super.key,
    required this.foto,
    required this.pathFoto,
  });

  Future<void> _eksporKeGaleri(BuildContext context) async {
    final status = await mintaIzinGaleri();
    if (!context.mounted) return;

    if (status == StatusIzin.ditolak) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin galeri ditolak. Tidak dapat mengekspor foto.'),
        ),
      );
      return;
    }

    if (status == StatusIzin.ditolakPermanen) {
      final buka = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Izin Diperlukan'),
          content: const Text(
            'Izin galeri ditolak permanen. Aktifkan melalui Pengaturan aplikasi untuk mengekspor foto.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Nanti'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Buka Pengaturan'),
            ),
          ],
        ),
      );
      if (buka ?? false) await bukaPengaturanAplikasi();
      return;
    }

    try {
      final berkas = File(pathFoto);
      if (!await berkas.exists()) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berkas foto tidak ditemukan.')),
        );
        return;
      }

      await Gal.putImage(pathFoto, album: 'Dokumentasi Lapangan');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto berhasil diekspor ke galeri publik!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengekspor foto: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final berkas = File(pathFoto);
    return Scaffold(
      appBar: AppBar(
        title: Text(foto.judul),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Ekspor ke Galeri Publik',
            onPressed: () => _eksporKeGaleri(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InteractiveViewer(
              child: Image.file(
                berkas,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Text('Berkas foto tidak ditemukan di penyimpanan.'),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (foto.keterangan.isNotEmpty) Text(foto.keterangan),
                Text('Diambil: ${formatTanggal(foto.waktuAmbil)}'),
                const SizedBox(height: 8),
                Text(
                  'Path: $pathFoto',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}