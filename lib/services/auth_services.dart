import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/models/account.dart';
import 'package:app/models/post.dart';

class AuthService {
  final String baseUrl = "http://10.0.2.2:3000";

  // Login function
  Future<Account?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/user/login"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );
      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final user = responseData['user'];
        print(user);
        List<String> followers = _convertToStringList(user['followers']);
        List<String> following = _convertToStringList(user['following']);
        Account acc = Account(
          id: user['id'] ?? "Unknown",
          name: user['name'] ?? '',
          lastName: user['lastname'] ?? '',
          age: user['age'] ?? 0,
          likes: user['like'] ?? 0,
          type: user['type'] ?? 'Unknown',
          bio: user['bio'] ?? 'No bio available',
          job: user['job'] ?? 'Not provided',
          followers: followers,
          following: following,
          imageUrl: user['image'] ??
              'https://images.unsplash.com/photo-1511367461989-f85a21fda167?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8cHJvZmlsZXxlbnwwfHwwfHx8MA%3D%3D',
        );

        print(acc);

        final token = responseData['token'];
        await _saveToken(token);
        return acc;
      } else {
        print("❌ Login failed: ${response.body}");
        return null;
      }
    } catch (e, stacktrace) {
      print("❌ Error during login: $e");
      print("🪵 Stacktrace: $stacktrace");
      return null;
    }
  }

  List<String> _convertToStringList(dynamic list) {
    if (list == null) return [];
    if (list is List) {
      return List<String>.from(list.map((item) {
        return item.toString();
      }));
    }
    return [];
  }

  // Registration function
  Future<bool> register(
    String name,
    String lastname,
    String email,
    String job,
    String password,
    int age,
    String type,
    List<String> competences,
    File? imageFile,
  ) async {
    try {
      var uri = Uri.parse('$baseUrl/user/register');
      var request = http.MultipartRequest('POST', uri);

      // Add form fields
      request.fields['name'] = name;
      request.fields['lastname'] = lastname;
      request.fields['email'] = email;
      request.fields['job'] = job;
      request.fields['password'] = password;
      request.fields['age'] = age.toString();
      request.fields['types'] = type;
      request.fields['competence'] =
          jsonEncode(competences); // Competences as JSON

      // Add image file if it's valid
      if (imageFile != null && await imageFile.exists()) {
        request.files
            .add(await http.MultipartFile.fromPath('image', imageFile.path));
      }
      var streamedResponse =
          await request.send().timeout(Duration(seconds: 30), onTimeout: () {
        throw TimeoutException("The connection has timed out");
      });
      print("Request sent, waiting for response...");
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        print("✅ Registration successful");
        return true;
      } else {
        print(
            "❌ Registration failed: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("❌ Error during registration: $e");
      return false;
    }
  }

  // Save token to SharedPreferences
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Get saved token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Logout and remove token
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<List<Post>> fetchPostsByUser(String userId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/post/userId=$userId'));

      if (response.statusCode == 200) {
        print(response.body);
        List<dynamic> data = json.decode(response.body);
        return data.map((postJson) => Post.fromJson(postJson)).toList();
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      print('Error fetching posts: $e');
      return [];
    }
  }

  Future<bool> likePost(String postId) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/$postId/like'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return res.statusCode == 200;
  }

  Future<bool> addComment(String postId, String comment) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/$postId/comment'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      },
      body: jsonEncode({'comment': comment}),
    );
    return res.statusCode == 201;
  }

  Future<List<dynamic>> getComments(String postId) async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('$baseUrl/$postId/comments'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['comments'];
    } else {
      print("Failed to fetch comments: ${res.statusCode}");
      return [];
    }
  }

  Future<bool> updateCaption(String postId, String newCaption) async {
    final token = await getToken();
    final res = await http.put(
      Uri.parse('$baseUrl/$postId/caption'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      },
      body: jsonEncode({'caption': newCaption}),
    );
    return res.statusCode == 200;
  }

  Future<bool> deletePost(String postId) async {
    final token = await getToken();
    final res = await http.delete(
      Uri.parse('$baseUrl/$postId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return res.statusCode == 200;
  }

  // Method to create a post with multiple media files
  Future<void> createPost(
      String caption, List<XFile> mediaFiles, String id) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/post/posting'),
      );
      String? token = await getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      } else {
        print('No token found');
        return;
      }
      // Add files to the request
      for (var file in mediaFiles) {
        var mediaType = await http.MultipartFile.fromPath('media', file.path);
        request.files.add(mediaType);
      }
      // Add caption field
      request.fields['caption'] = caption;
      var response = await request.send();
      if (response.statusCode == 201) {
        print('Post created successfully');
      } else {
        print('Failed to create post: ${response.statusCode}');
      }
    } catch (e) {
      print('Error creating post: $e');
    }
  }
}
