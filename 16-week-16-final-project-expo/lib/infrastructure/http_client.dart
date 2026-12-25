import 'package:dio/dio.dart';

/// Klien HTTP untuk panggilan keluar (Gemini) dengan batas waktu eksplisit.
Dio createGeminiHttpClient() => Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ),
);
