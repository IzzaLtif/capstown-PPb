import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

enum DeviceFeatureStatus {
  success,
  permissionDenied,
  permissionDeniedForever,
  serviceDisabled,
  cancelled,
  unsupported,
  error,
}

class DeviceLocationResult {
  const DeviceLocationResult({
    required this.status,
    required this.message,
    this.latitude,
    this.longitude,
  });

  final DeviceFeatureStatus status;
  final String message;
  final double? latitude;
  final double? longitude;

  bool get isSuccess => status == DeviceFeatureStatus.success;

  String get formattedCoordinates {
    if (latitude == null || longitude == null) return '';
    return '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}';
  }
}

class DeviceMediaResult {
  const DeviceMediaResult({
    required this.status,
    required this.message,
    this.fileName,
    this.filePath,
  });

  final DeviceFeatureStatus status;
  final String message;
  final String? fileName;
  final String? filePath;

  bool get isSuccess => status == DeviceFeatureStatus.success;
}

class DeviceFeatureService {
  DeviceFeatureService({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  Future<DeviceLocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const DeviceLocationResult(
          status: DeviceFeatureStatus.serviceDisabled,
          message:
              'Layanan lokasi (GPS) mati. Aktifkan lokasi di perangkat atau isi alamat manual.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const DeviceLocationResult(
            status: DeviceFeatureStatus.permissionDenied,
            message:
                'Izin lokasi ditolak. Aplikasi tetap berjalan — silakan ketik alamat pengiriman secara manual.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const DeviceLocationResult(
          status: DeviceFeatureStatus.permissionDeniedForever,
          message:
              'Izin lokasi ditolak permanen. Buka Pengaturan perangkat jika ingin mengaktifkannya kembali.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final label =
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      return DeviceLocationResult(
        status: DeviceFeatureStatus.success,
        latitude: position.latitude,
        longitude: position.longitude,
        message: 'Lokasi berhasil diambil: $label',
      );
    } on MissingPluginException {
      return const DeviceLocationResult(
        status: DeviceFeatureStatus.unsupported,
        message:
            'Fitur lokasi tidak didukung pada perangkat ini. Silakan isi alamat secara manual.',
      );
    } on UnsupportedError {
      return const DeviceLocationResult(
        status: DeviceFeatureStatus.unsupported,
        message:
            'Fitur lokasi tidak didukung pada perangkat ini. Silakan isi alamat secara manual.',
      );
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('denied')) {
        return const DeviceLocationResult(
          status: DeviceFeatureStatus.permissionDenied,
          message:
              'Izin lokasi ditolak oleh sistem. Anda tetap dapat mengisi alamat secara manual.',
        );
      }
      return DeviceLocationResult(
        status: DeviceFeatureStatus.error,
        message: 'Gagal mengambil lokasi: ${e.message ?? e.code}',
      );
    } catch (e) {
      return DeviceLocationResult(
        status: DeviceFeatureStatus.error,
        message: 'Lokasi belum tersedia saat ini. Silakan isi alamat manual.',
      );
    }
  }

  Future<DeviceMediaResult> pickOrderAttachment({
    required ImageSource source,
  }) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );

      if (picked == null) {
        return const DeviceMediaResult(
          status: DeviceFeatureStatus.cancelled,
          message: 'Pemilihan foto dibatalkan.',
        );
      }

      return DeviceMediaResult(
        status: DeviceFeatureStatus.success,
        fileName: picked.name.isNotEmpty ? picked.name : 'lampiran_pesanan.jpg',
        filePath: picked.path,
        message: 'Lampiran foto siap dikirim: ${picked.name}',
      );
    } on MissingPluginException {
      return const DeviceMediaResult(
        status: DeviceFeatureStatus.unsupported,
        message:
            'Kamera/galeri tidak didukung pada perangkat ini. Pesanan tetap dapat dibuat tanpa lampiran.',
      );
    } on UnsupportedError {
      return const DeviceMediaResult(
        status: DeviceFeatureStatus.unsupported,
        message:
            'Kamera tidak didukung pada perangkat ini. Coba pilih dari galeri atau lanjutkan tanpa foto.',
      );
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('access_denied') ||
          code.contains('permission') ||
          code.contains('denied')) {
        return DeviceMediaResult(
          status: DeviceFeatureStatus.permissionDenied,
          message: source == ImageSource.camera
              ? 'Izin kamera ditolak. Anda dapat memilih dari galeri atau checkout tanpa lampiran.'
              : 'Izin galeri ditolak. Anda tetap dapat checkout tanpa lampiran foto.',
        );
      }
      if (code.contains('camera') || code.contains('unavailable')) {
        return const DeviceMediaResult(
          status: DeviceFeatureStatus.unsupported,
          message:
              'Kamera tidak tersedia pada perangkat ini. Gunakan galeri atau lanjutkan tanpa foto.',
        );
      }
      return DeviceMediaResult(
        status: DeviceFeatureStatus.error,
        message: 'Gagal mengambil gambar: ${e.message ?? e.code}',
      );
    } catch (_) {
      return const DeviceMediaResult(
        status: DeviceFeatureStatus.error,
        message:
            'Tidak dapat membuka kamera/galeri saat ini. Anda tetap dapat melanjutkan checkout.',
      );
    }
  }
}
