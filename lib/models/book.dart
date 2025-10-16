// lib/models/book.dart
class Book {
  final int id;
  final String title;
  final String author;
  final int publishedYear;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.publishedYear,
  });

  // Factory constructor สำหรับแปลง JSON -> Book object
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      publishedYear: json['publishedYear'], // ชื่อ field ใน Prisma คือ publishedYear
    );
  }

  // Method สำหรับแปลง Book object -> JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      // ใน API ของเรา เราตั้งชื่อ field ที่รับว่า 'published_year'
      // แต่ใน Prisma model คือ 'publishedYear'
      // ให้เรากลับไปแก้ที่ `bookController.js` (Node.js) ให้รับ `publishedYear` จะง่ายกว่า
      'publishedYear': publishedYear,
    };
  }
}