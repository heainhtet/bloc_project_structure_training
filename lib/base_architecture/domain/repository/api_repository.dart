import 'dart:convert';
import 'dart:developer';
import 'package:clean_practice/base_architecture/core/api_response.dart';
import 'package:clean_practice/base_architecture/core/empty_response.dart';
import 'package:clean_practice/base_architecture/core/master_object.dart';
import 'package:clean_practice/base_architecture/data/local_datasource/token_manager.dart';
import 'package:clean_practice/base_architecture/data/network_datasource/network_client.dart';
import 'package:http/http.dart' as http;


  class ApiRepository<T extends MasterObject<T>> {
  final NetworkClient networkClient;
  final TokenManager tokenManager;

  final String _baseUrl = 'https://fakestoreapi.com/';

  ApiRepository({required this.networkClient, required this.tokenManager});

  Future<Map<String, String>> getHeader({bool jsonContent = true}) async {
    final Map<String, String> headers = {};

    if (jsonContent) {
      headers['Content-Type'] = 'application/json';
      //final token = await tokenManager.getToken();
      // if (token != null && token.isNotEmpty) {
      //   headers['Authorization'] = 'Bearer $token';
      // } else {
      //   print('Warning: No authentication token found or token is empty.');
      // }
    }

    return headers;
  }

  ApiResponse<R> handleResponse<R>(
      http.Response response, R Function(dynamic) parser,
      {bool isList = false}) {
    try {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isNotEmpty) {
          final dynamic decodedJson = json.decode(response.body);
          return ApiResponse<R>(
              success: true,
              data: parser(decodedJson),
              statusCode: response.statusCode);
        } else {
          return ApiResponse(
              success: true,
              data: parser({}), // T is EmptyResponse or a nullable type
              statusCode: response.statusCode);
        }
      } else {
        String errorMessage = 'An unknown error occurred';
        try {
          final Map<String, dynamic> errorJson = json.decode(response.body);
          errorMessage = errorJson['message'] ??
              errorJson['error'] ??
              errorJson['status_message'] ??
              errorMessage;
        } catch (_) {
          errorMessage = 'Failed with status code: ${response.statusCode}';
        }
        return ApiResponse(
            success: false,
            message: errorMessage,
            statusCode: response.statusCode);
      }
    } on FormatException catch (e) {
      return ApiResponse(
          success: false,
          message: 'Data format error: $e',
          statusCode: response.statusCode);
    } on http.ClientException catch (e) {
      return ApiResponse(
          success: false,
          message: 'Network request failed: ${e.message}',
          statusCode: 503);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected parsing error occurred: $e',
        statusCode: 500,
      );
    }
  }

  Future<ApiResponse<T>> get<T>(
    String endPoint,
    T Function(dynamic) parser, {
    Map<String, dynamic>? queryParams,
    bool isList = false,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endPoint')
          .replace(queryParameters: queryParams);
      final response = await networkClient.get(uri);
      log("response : ${response}");
      return handleResponse(response, parser, isList: isList);
    } catch (e) {
      return ApiResponse(success: false, message: "Network error: $e");
    }
  }

  Future<ApiResponse<TResponse>> post<TRequest, TResponse>(
    String endpoint,
    TRequest data,
    TResponse Function(dynamic) parser,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      log("api endpoint : ${uri.toString()}");
      log("new product * ${data}");
      final response = await networkClient.post(
        uri,
        headers: await getHeader(),
        body: json.encode((data as dynamic).toJson()),
      );
      log("new product * success ${response.body}");

      return handleResponse(response, parser);
    } catch (e) {
      return ApiResponse(success: false, message: "Network error: $e");
    }
  }

  Future<ApiResponse<TResponse>> put<TRequest, TResponse>(
    String endpoint,
    int id,
    TRequest data,
    TResponse Function(dynamic) parser,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpoint/$id');
      final response = await networkClient.put(
        uri,
        headers: await getHeader(),
        body: json.encode((data as dynamic).toJson()),
      );
      return handleResponse(response, parser);
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error: $e');
    }
  }

  Future<ApiResponse<EmptyResponse>> delete(String endpoint, int id) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpoint/$id');
      final response =
          await networkClient.delete(uri, headers: await getHeader());
      return handleResponse(response, (_) => EmptyResponse());
    } catch (e) {
      return ApiResponse(success: false, message: 'Network error: $e');
    }
  }

  void dispose() {
    networkClient.dispose();
  }
}