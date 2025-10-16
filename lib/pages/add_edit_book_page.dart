// lib/pages/add_edit_book_page.dart
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_service.dart';

class AddEditBookPage extends StatefulWidget {
  final Book? book; // ถ้า book == null หมายถึง "Add Mode"
                     // ถ้า book != null หมายถึง "Edit Mode"

  const AddEditBookPage({super.key, this.book});

  @override
  State<AddEditBookPage> createState() => _AddEditBookPageState();
}

class _AddEditBookPageState extends State<AddEditBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _bookService = BookService();
  bool _isLoading = false;

  // Controllers สำหรับรับค่าจาก Form
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _yearController;

  bool get _isEditMode => widget.book != null;

  @override
  void initState() {
    super.initState();
    // ถ้าเป็น Edit Mode, ให้ใส่ค่าเดิมลงในช่อง Form
    _titleController = TextEditingController(text: widget.book?.title);
    _authorController = TextEditingController(text: widget.book?.author);
    _yearController = TextEditingController(text: widget.book?.publishedYear.toString());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  // --- จัดการการกดปุ่ม Save ---
  void _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final title = _titleController.text;
      final author = _authorController.text;
      final year = int.parse(_yearController.text);

      if (_isEditMode) {
        // --- โหมด Update ---
        final updatedBook = Book(
          id: widget.book!.id,
          title: title,
          author: author,
          publishedYear: year,
        );
        await _bookService.updateBook(updatedBook);
      } else {
        // --- โหมด Create ---
        await _bookService.createBook(title, author, year);
      }
      
      if (mounted) {
        // ส่ง 'true' กลับไปเพื่อบอกหน้า List ว่าให้โหลดใหม่
        Navigator.pop(context, true); 
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Book' : 'Add New Book'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter an author' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(
                  labelText: 'Published Year',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Please enter a year';
                  if (int.tryParse(value) == null) return 'Please enter a valid year';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _handleSave,
                        child: const Text('Save Book'),
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }
}