import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../service/api_service.dart';

enum FetchStatus { loading, success, error }

class ProductProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  FetchStatus _status = FetchStatus.loading;
  List<ProductModel> _products = [];
  String _errorMessage = '';
  bool _isOffline = false;
  String _offlineMessage = '';

  FetchStatus get status => _status;
  List<ProductModel> get products => _products;
  String get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;
  String get offlineMessage => _offlineMessage;

  Future<void> fetchProducts() async {
    _status = FetchStatus.loading;
    _isOffline = false;
    _offlineMessage = '';
    _errorMessage = '';
    notifyListeners();

    try {
      _products = await _apiService.getProducts();
      _status = FetchStatus.success;
    } on DioException catch (e) {
      _status = FetchStatus.error;
      _isOffline = true;

      switch (e.type) {
        case DioExceptionType.connectionError:
          _offlineMessage = 'Tidak ada koneksi internet. Periksa jaringan Anda.';
          _errorMessage = 'Tidak bisa connect ke server';
          break;
        case DioExceptionType.connectionTimeout:
          _offlineMessage = 'Koneksi terlalu lama. Sinyal lemah atau server lambat.';
          _errorMessage = 'Koneksi timeout';
          break;
        case DioExceptionType.receiveTimeout:
          _offlineMessage = 'Data tidak diterima sepenuhnya. Koneksi putus di tengah jalan.';
          _errorMessage = 'Gagal menerima data dari server';
          break;
        case DioExceptionType.badResponse:
          _isOffline = false;
          _errorMessage = 'Server error: ${e.response?.statusCode ?? 'Unknown'}';
          break;
        case DioExceptionType.cancel:
          _isOffline = false;
          _errorMessage = 'Request dibatalkan';
          break;
        default:
          _offlineMessage = 'Terjadi kesalahan jaringan';
          _errorMessage = 'Terjadi kesalahan: ${e.message}';
          break;
      }
    } catch (e) {
      _status = FetchStatus.error;
      _errorMessage = 'Terjadi kesalahan tidak terduga';
    }

    notifyListeners();
  }
}