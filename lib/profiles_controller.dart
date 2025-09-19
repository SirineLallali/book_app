import 'dart:async';
import 'dart:io';
import 'package:book_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Profile {
  final String profilePicUrl;
  final String id;

  Profile ({
    required this.profilePicUrl,
    required this.id,
  });

  factory Profile.fromJson(Map<String, dynamic> json){
    return Profile(
      profilePicUrl: json["profile_picture"], 
      id: json["id"],
    ); 
  }
}

class ProfileControllerNotifier extends AsyncNotifier<Profile>{
  @override
  Future<Profile> build() {
   return fetchProfile();
  }
  
  Future<Profile> fetchProfile () async {
    final user = ref.watch(currentUserProvider);
    final supabase = ref.watch(supabaseClientProvider);
     final response = await supabase
      .from('profiles')
      .select()
      .eq('id', user!.id)
      .single();
    final profile = Profile.fromJson(response); 
    return profile;
  }

  Future<void> addProfile () async {
    final supabase = ref.watch(supabaseClientProvider);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      state = AsyncValue.error('Not authenticated', StackTrace.current);
      return;
    }
    state = await AsyncValue.guard(
      () async {
      await supabase
     .from('profiles')
     .insert({
      'id': user.id,
      }
    );    
    return await fetchProfile();
});
  }

  Future<void>updateProfile (File imageFile, BuildContext context) async{
    final supabase = ref.watch(supabaseClientProvider);
    final user = ref.watch(currentUserProvider);

    state = await AsyncValue.guard(
      () async {
       final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final path = 'uploads/$fileName';
      await supabase.storage
          .from('profile_photos') 
          .upload(path, imageFile,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: false));
       final profileUrl = supabase.storage.from("profile_photos").getPublicUrl(path);
      await supabase
     .from('profiles')
     .update({
      'profile_picture': profileUrl
      }
    )
     .eq('id', user!.id); 
    return await fetchProfile();
});

  }
}

final profileControllerProvider = AsyncNotifierProvider<
  ProfileControllerNotifier,
  Profile>(ProfileControllerNotifier.new);

  Future<File?> pickImage(WidgetRef ref, BuildContext context) async {
    try {
      if (Platform.isAndroid) {
        await requestPermission();
      }
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
          return File(image.path);
      }
      else {
        return null;
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
      return null;
    }
  }

  Future<void> requestPermission() async {
    if (Platform.isAndroid) {
      if (await Permission.photos.isDenied ||
          await Permission.photos.isPermanentlyDenied) {
        await Permission.photos.request();
      }
    }
  }