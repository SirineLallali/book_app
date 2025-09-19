import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fpdart/fpdart.dart';
import 'package:book_app/profiles_controller.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future <Either<String, User>> signUp (String email, String password, String name, WidgetRef ref) async{
  try {
    final AuthResponse res = await Supabase.instance.client.auth.signUp(
         email: email,
         password: password,
         data: {
        'display_name': name, });
        final Session? session = res.session;
        final User? user = res.user;
        log(session.toString());
         await ref.read(profileControllerProvider.notifier).addProfile();
         return right(user!);
  } catch (e) {
    return left(e.toString());
  }
}

Future<Either<String,User>> signIn (String email, String password) async{
  try {
    final AuthResponse res = await Supabase.instance.client.auth.signInWithPassword(
         email: email,
         password: password,);
        final Session? session = res.session;
        final User? user = res.user;
        log(session.toString());
        if (user == null) {
          throw Text('go login');
        }
        return right(user);
  } catch (e) {
   return left(e.toString());
  }
}

Future<void> resetPassword (String email) async {
  try {
await Supabase.instance.client.auth.resetPasswordForEmail(email);
  } catch (e) { 
   log(e.toString());
  }

}

Future<Either<String,Session>> verifyOtp (String email,String token) async {
  try {
final AuthResponse  res =  await Supabase.instance.client.auth.verifyOTP(
  type: OtpType.recovery,
  token: token,
  email: email);
final Session? session  = res.session;
  return right(session!);
  } catch (e) {
    return left(e.toString());
  }
}

Future<String> newPassword (String password) async {
  try {
final UserResponse resUser = await Supabase.instance.client.auth.updateUser(
  UserAttributes(
    password: password,
  ),
);
final User? user = resUser.user;
  return user.toString();
  } catch (e) {
   throw  Exception('Error when reset password : $e');
  }
}

Future<String> newEmail (String email) async {
  try {
final UserResponse resUser = await Supabase.instance.client.auth.updateUser(
  UserAttributes(
    email: email,
  ),
);
final User? user = resUser.user;
  return user.toString();
  } catch (e) {
   throw  Exception('Error when reset password : $e');
  }
}

Future<String> newName (String name) async {
  try {
final UserResponse resUser = await Supabase.instance.client.auth.updateUser(
  UserAttributes(
    data: {
      'display_name' : name
    }
  ),
);
final User? user = resUser.user;
  return user.toString();
  } catch (e) {
   throw  Exception('Error when reset password : $e');
  }
}


Future<void> logOut () async {
  try {
await Supabase.instance.client.auth.signOut();
  } catch (e) { 
   log(e.toString());
   throw  Exception('Error when log Out : $e');
  }

}