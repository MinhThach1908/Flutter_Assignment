import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/dish.dart';
import '../models/category.dart';

class ApiService {
  // Thay đổi base URL tùy theo môi trường
  // Cho Android Emulator: http://10.0.2.2:1337/api
  // Cho iOS Simulator: http://localhost:1337/api  
  // Cho Physical Device: http://YOUR_COMPUTER_IP:1337/api
  static const String baseUrl = 'http://10.0.2.2:1337/api'; // Cho Android Emulator
  
  // Dishes CRUD
  static Future<List<Dish>> getDishes({String? search, int? categoryId}) async {
    String url = '$baseUrl/dishes?populate=*';
    
    if (search != null && search.isNotEmpty) {
      url += '&filters[name][\$containsi]=$search';
    }
    
    if (categoryId != null) {
      url += '&filters[category][id][\$eq]=$categoryId';
    }
    
    try {
      final response = await http.get(Uri.parse(url));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Kiểm tra nếu data['data'] tồn tại
        if (data['data'] != null) {
          return (data['data'] as List)
              .map((dish) => Dish.fromJson(dish))
              .toList();
        } else {
          print('No data field in response');
          return [];
        }
      } else {
        throw Exception('Failed to load dishes. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getDishes: $e');
      throw Exception('Failed to load dishes: $e');
    }
  }

  static Future<Dish> createDish(Dish dish, File? imageFile) async {
    // Upload image first if provided
    String? imageId;
    if (imageFile != null) {
      imageId = await uploadImage(imageFile);
    }

    final dishData = dish.toJson();
    if (imageId != null) {
      dishData['image'] = imageId;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/dishes'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'data': dishData}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body);
      return Dish.fromJson(data['data']);
    } else {
      throw Exception('Failed to create dish');
    }
  }

  static Future<Dish> updateDish(String documentId, Dish dish, File? imageFile) async {
    String? imageId;
    if (imageFile != null) {
      imageId = await uploadImage(imageFile);
    }

    final dishData = dish.toJson();
    if (imageId != null) {
      dishData['image'] = imageId;
    }

    final response = await http.put(
      Uri.parse('$baseUrl/dishes/$documentId'), // Sử dụng documentId
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'data': dishData}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Dish.fromJson(data['data']);
    } else {
      throw Exception('Failed to update dish');
    }
  }

  static Future<void> deleteDish(String documentId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/dishes/$documentId'), // Sử dụng documentId
    );
    
    if (response.statusCode == 200) {
      throw Exception('Failed to delete dish');
    }
  }

  // Categories
  static Future<List<DishCategory>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));
      print('Categories response status: ${response.statusCode}');
      print('Categories response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Kiểm tra nếu data['data'] tồn tại
        if (data['data'] != null) {
          return (data['data'] as List)
              .map((category) => DishCategory.fromJson(category))
              .toList();
        } else {
          print('No data field in categories response');
          return [];
        }
      } else {
        throw Exception('Failed to load categories. Status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getCategories: $e');
      throw Exception('Failed to load categories: $e');
    }
  }

static Future<String?> uploadImage(File imageFile) async {
    try {
      print('=== STRAPI 5 UPLOAD DEBUG ===');
      print('File path: ${imageFile.path}');
      print('Upload URL: $baseUrl/upload');
      
      // Kiểm tra file
      if (!await imageFile.exists()) {
        throw Exception('File không tồn tại');
      }
      
      final fileSize = await imageFile.length();
      print('File size: $fileSize bytes');
      
      if (fileSize > 10 * 1024 * 1024) { // 10MB limit
        throw Exception('File quá lớn (>10MB)');
      }
      
      // Tạo multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload'),
      );
      
      // Strapi 5 expects 'files' field name
      final multipartFile = await http.MultipartFile.fromPath(
        'files', // Field name phải là 'files'
        imageFile.path,
      );
      
      request.files.add(multipartFile);
      
      print('Sending upload request...');
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60), // Tăng timeout lên 60s
      );
      
      final responseBody = await streamedResponse.stream.bytesToString();
      print('Upload response status: ${streamedResponse.statusCode}');
      print('Upload response body: $responseBody');
      
      if (streamedResponse.statusCode == 200) {
        final List<dynamic> data = json.decode(responseBody);
        if (data.isNotEmpty) {
          // Strapi 5 trả về structure khác một chút
          final imageData = data[0];
          final imageId = imageData['id']?.toString();
          
          if (imageId != null) {
            print('Upload success! Image ID: $imageId');
            return imageId;
          } else {
            throw Exception('Response không chứa ID: $imageData');
          }
        } else {
          throw Exception('Response trống');
        }
      } else {
        throw Exception('Upload failed: ${streamedResponse.statusCode} - $responseBody');
      }
    } catch (e) {
      print('Upload error: $e');
      rethrow;
    }
  }
}