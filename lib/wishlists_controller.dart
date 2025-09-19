import 'dart:async';

import 'package:book_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Wishlist {
  final int bookId;
  final String userId;
  final int id;

  Wishlist ({
    required this.bookId,
    required this.id,
    required this.userId
  });

  factory Wishlist.fromJson(Map<String, dynamic> json){
    return Wishlist(
      bookId: json['book_id'],
      userId: json['user_id'],
      id: json["id"],
    ); 
  }
}

class WishlistControllerNotifier extends AsyncNotifier<List<Wishlist>>{
  @override
  Future<List<Wishlist>> build() {
   return fetchWishlist();
  }
  
  Future<List<Wishlist>> fetchWishlist () async {
    final user = ref.watch(currentUserProvider);
    final supabase = ref.watch(supabaseClientProvider);
     final response = await supabase
      .from('wishlists')
      .select()
      .eq('user_id', user!.id); 
    return (response as List)
    .map((wishlist) => Wishlist.fromJson(wishlist)).toList();
  }
  
  Future<Wishlist?> fetchWishlistBook (int bookId) async {
    final user = ref.watch(currentUserProvider);
    final supabase = ref.watch(supabaseClientProvider);
     final response = await supabase
      .from('wishlists')
      .select()
      .eq('user_id', user!.id)
      .eq('book_id', bookId)
      .maybeSingle();
      if (response == null) {
        return null;
      }
    final book = Wishlist.fromJson(response); 
    return book;
  }

   Future<void> addWishlist(int bookId) async {
    final supabase = ref.read(supabaseClientProvider);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      state = AsyncValue.error('Not authenticated', StackTrace.current);
      return;
    }

    // Optimistic update
    final newWishlist = Wishlist(
      bookId: bookId, 
      id: -1, 
      userId: user.id);
    state = AsyncValue.data([...?state.value, newWishlist]);

    state = await AsyncValue.guard(() async {
      await supabase.from('wishlists').insert({
        'book_id': bookId,
        'user_id': user.id,
      });
      return await fetchWishlist();
    });
  }

  Future<void> deleteWishlist(int bookId) async {
    final supabase = ref.read(supabaseClientProvider);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      state = AsyncValue.error('Not authenticated', StackTrace.current);
      return;
    }
    // Optimistic update
    final updated =
        state.value!.where((wish) => wish.bookId != bookId || wish.userId != user.id ).toList();
    state = AsyncValue.data(updated);

    state = await AsyncValue.guard(() async {
      await supabase.from('wishlists')
      .delete()
      .eq('book_id', bookId)
      .eq('user_id', user.id);
      return await fetchWishlist();
    });
  }
}

final wishlistControllerProvider = AsyncNotifierProvider<
  WishlistControllerNotifier,
  List<Wishlist>>(WishlistControllerNotifier.new);