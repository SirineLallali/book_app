import 'dart:async';

import 'package:book_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Book {
  final String title;
  final double price;
  final int idVendor;
  final String coverUrl;
  final String description;
  final int id;
  final String category;

  Book ({
    required this.title,
    required this.price,
    required this.idVendor,
    required this.coverUrl,
    required this.description,
    required this.id,
    required this.category,
  });

  factory Book.fromJson(Map<String, dynamic> json){
    return Book(
      title: json["title"], 
      price: json["price"], 
      idVendor: json["id_vendor"], 
      coverUrl: json["cover"], 
      description: json["description"], 
      id: json["id"], 
      category: json["category"]);
  }
}

class BookControllerNotifier extends AsyncNotifier<List<Book>>{
  @override
  Future<List<Book>> build() {
   return fetchBooks();
  }
  
  Future<List<Book>> fetchBooks () async {
    final supabase = ref.watch(supabaseClientProvider);
     final response = await supabase
      .from('books')
      .select();
    return (response as List)
    .map((book) => Book.fromJson(book)).toList();
  }


  Future<Book> searchBook(int bookId) async {
    final supabase = ref.read(supabaseClientProvider);
      final response =await supabase
      .from('books')
      .select()
      .eq('id', bookId)
      .single();
      final book = Book.fromJson(response); 
    return book;
  }
}

final bookControllerProvider = AsyncNotifierProvider<
  BookControllerNotifier,
  List<Book>>(BookControllerNotifier.new);