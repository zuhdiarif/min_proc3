import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://fakestoreapi.com/',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (log) => debugPrint('[DIO] $log')
      )
    );
  }

  Future<List<ProductModel>> getProducts() async{
    final response = await _dio.get('/products');
    final List<dynamic> rawList = response.data;
    return rawList.map((json) => ProductModel.fromJson(json)).toList();
  }

  Future<ProductModel> getProductById(int id) async{
    final response = await _dio.get('/product/$id');
    return ProductModel.fromJson(response.data);
  }

  Dio get client => _dio;
}