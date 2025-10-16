// lib/services/book_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class BookService {
  // *** เปลี่ยน IP ตรงนี้ตามเครื่องของคุณ ***
  static const String _baseUrl = 'http://10.0.2.2:3000/api/books';

  final _headers = {'Content-Type': 'application/json; charset=UTF-8'};

  // R - Read All
  Future<List<Book>> getBooks() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Book.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load books');
    }
  }

  // C - Create
  Future<Book> createBook(String title, String author, int publishedYear) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: _headers,
      body: jsonEncode({
        'title': title,
        'author': author,
        // **สำคัญ:** ส่งเป็น String ตามที่ API (Node.js) คาดหวัง
        // หรือถ้าคุณแก้ API ให้รับ Int ก็ส่ง publishedYear ได้เลย
        // แต่ในโค้ดเดิมของเรา (prisma-lab) เราใช้ parseInt() 
        // ดังนั้นเราควรส่งเป็น Int
        'publishedYear': publishedYear
      }),
    );

    if (response.statusCode == 201) {
      return Book.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create book');
    }
  }

  // U - Update
  Future<void> updateBook(Book book) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${book.id}'),
      headers: _headers,
      body: jsonEncode({
        'title': book.title,
        'author': book.author,
        'publishedYear': book.publishedYear
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update book');
    }
  }

  // D - Delete
  Future<void> deleteBook(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete book');
    }
  }
}