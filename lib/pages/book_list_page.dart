// lib/pages/book_list_page.dart
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/auth_service.dart';
import '../services/book_service.dart';
import 'add_edit_book_page.dart';
import 'login_page.dart';

class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  final BookService _bookService = BookService();
  late Future<List<Book>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  void _loadBooks() {
    setState(() {
      _booksFuture = _bookService.getBooks();
    });
  }

  // --- จัดการการนำทาง (Navigation) ---
  void _navigateToAddPage() async {
    final bool? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditBookPage()),
    );
    // ถ้า result เป็น true (หมายถึงมีการ Save) ให้โหลดข้อมูลใหม่
    if (result == true) {
      _loadBooks();
    }
  }

  void _navigateToEditPage(Book book) async {
    final bool? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditBookPage(book: book)),
    );
    if (result == true) {
      _loadBooks();
    }
  }

  // --- จัดการการลบ (Delete) [อ้างอิง Ch7.pdf] ---
  void _showDeleteDialog(Book book) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _bookService.deleteBook(book.id);
                if (mounted) Navigator.pop(context);
                _loadBooks(); // โหลดใหม่หลังลบ
              } catch (e) {
                // TODO: Handle error
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- จัดการการ Logout [อ้างอิง Ch7.pdf] ---
  void _handleLogout() async {
    final AuthService authService = AuthService();
    await authService.logout();

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book CRUD'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          )
        ],
      ),
      body: FutureBuilder<List<Book>>(
        future: _booksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No books found.'));
          }

          final books = snapshot.data!;
          return ListView.builder(
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return ListTile(
                title: Text(book.title),
                subtitle: Text('${book.author} (${book.publishedYear})'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- ปุ่ม Edit ---
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _navigateToEditPage(book),
                    ),
                    // --- ปุ่ม Delete ---
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _showDeleteDialog(book),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      // --- ปุ่ม Add ---
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddPage,
        child: const Icon(Icons.add),
      ),
    );
  }
}