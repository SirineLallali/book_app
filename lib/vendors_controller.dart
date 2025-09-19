import 'dart:async';

import 'package:book_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Vendor {
  final String title;
  final String type;
  final String coverUrl;
  final int id;

  Vendor ({
    required this.title,
    required this.coverUrl,
    required this.type,
    required this.id,
  });

  factory Vendor.fromJson(Map<String, dynamic> json){
    return Vendor(
      title: json["title"], 
      coverUrl: json["cover"], 
      id: json["id"], 
      type: json["type"]);
  }
}

class VendorControllerNotifier extends AsyncNotifier<List<Vendor>>{
  @override
  Future<List<Vendor>> build() {
   return fetchVendors();
  }
  
  Future<List<Vendor>> fetchVendors () async {
    final supabase = ref.watch(supabaseClientProvider);
     final response = await supabase
      .from('vendors')
      .select();
    return (response as List)
    .map((vendor) => Vendor.fromJson(vendor)).toList();
  }
}

final vendorControllerProvider = AsyncNotifierProvider<
  VendorControllerNotifier,
  List<Vendor>>(VendorControllerNotifier.new);