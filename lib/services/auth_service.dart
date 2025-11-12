import 'package:shared_preferences/shared_preferences.dart';
import 'package:pocketbranch/models/user_model.dart';
import 'package:pocketbranch/services/database_service.dart';
import 'package:pocketbranch/supabase/supabase_config.dart';
import 'package:pocketbranch/auth/supabase_auth_manager.dart';
import 'package:flutter/material.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final DatabaseService _db = DatabaseService();
  final SupabaseAuthManager _authManager = SupabaseAuthManager();
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<void> init() async {
    final authUser = SupabaseConfig.auth.currentUser;
    if (authUser != null) {
      try {
        final userData = await SupabaseService.selectSingle(
          'users',
          filters: {'id': authUser.id},
        );
        if (userData != null) {
          _currentUser = UserModel.fromJson(userData);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('current_user_id', _currentUser!.id);
        }
      } catch (e) {
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getString('current_user_id');
        if (userId != null) {
          final users = await _db.query('users', where: 'id = ?', whereArgs: [userId]);
          if (users.isNotEmpty) {
            _currentUser = UserModel.fromJson(users.first);
          }
        }
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('current_user_id');
      if (userId != null) {
        final users = await _db.query('users', where: 'id = ?', whereArgs: [userId]);
        if (users.isNotEmpty) {
          _currentUser = UserModel.fromJson(users.first);
        }
      }
    }
  }


  Future<UserModel?> login(String email, String password, BuildContext context) async {
    final user = await _authManager.signInWithEmail(context, email, password);
    if (user != null) {
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user_id', user.id);
    }
    return user;
  }

  Future<bool> signup(String email, String password, String name, String role, BuildContext context) async {
    final authUser = await _authManager.createAccountWithEmail(context, email, password);
    if (authUser != null) {
      return false;
    }
    
    final supabaseUser = SupabaseConfig.auth.currentUser;
    if (supabaseUser != null) {
      final now = DateTime.now();
      await SupabaseService.insert('users', {
        'id': supabaseUser.id,
        'email': email,
        'name': name,
        'role': role,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    await _authManager.signOut();
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
  }

  bool isManager() => _currentUser?.role == 'manager';
  bool isCashier() => _currentUser?.role == 'cashier';
}
