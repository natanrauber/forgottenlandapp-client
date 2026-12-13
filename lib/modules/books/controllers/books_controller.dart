import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:forgottenlandapp_adapters/adapters.dart';
import 'package:forgottenlandapp_designsystem/designsystem.dart';
import 'package:forgottenlandapp_models/models.dart';
import 'package:get/get.dart';

import '../../../core/controller.dart';

class BooksController extends Controller {
  final List<Book> _rawList = <Book>[];
  RxList<Book> books = <Book>[].obs;
  // MyHttpResponse.error is true unless statusCode is 2xx, so the
  // idle/success state must carry 200 or the page always shows error.
  MyHttpResponse response = MyHttpResponse(statusCode: 200);

  TextController searchController = TextController();

  Future<MyHttpResponse?> getAll() async {
    if (isLoading.value) return null;
    if (_rawList.isNotEmpty) return null;

    isLoading.value = true;
    // Clear a stale error (e.g. from a failed asset load) so the
    // page's "Try again" action can actually recover the list.
    response = MyHttpResponse(statusCode: 200);

    try {
      final String raw =
          await rootBundle.loadString('assets/books/book_entries.json');
      final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
      for (final dynamic e in data) {
        if (e is Map<String, dynamic>) _rawList.add(Book.fromJson(e));
      }

      filterList();
      response = MyHttpResponse(statusCode: 200);
    } catch (_) {
      // A missing or malformed asset must never leave the page stuck on
      // a spinner: report the failure and always reset the flag.
      response = MyHttpResponse(statusCode: 500);
    } finally {
      isLoading.value = false;
    }
    return response;
  }

  void filterList() {
    books.clear();
    for (final Book e in _rawList) {
      if (_matchFilter(e, searchController.text)) books.add(e);
    }
  }

  bool _matchFilter(Book book, String text) {
    if (book.name?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    if (book.author?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    if (book.description?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    if (book.text?.toLowerCase().contains(text.toLowerCase()) ?? false) return true;
    return false;
  }
}
