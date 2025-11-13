import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/database_service.dart'; // Import DatabaseService

class UserProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService(
      dbUrl:
          'postgresql://neondb_owner:npg_gb3EpQBwdz2G@ep-wild-term-a4v3zpkm-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'); // Database service instance
  List<AppUser> _users = []; // Now populated from the database

  List<AppUser> get users => _users;

  Future<void> fetchUsers() async {
    try {
      await _dbService.connect();
      final results = await _dbService.getUsers(); // Use getUsers
      _users = results.map((row) {
        return AppUser(
          id: row['id'] as String?,
          name: row['name'] as String?,
          phone: row['phone'] as String?,
          email: row['email'] as String?,
          registrationDate: row['registration_date'] != null ? (row['registration_date'] as DateTime) : null,
          role: row['role'] as String?,
          isActive: row['is_active'] as bool?,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      print('Error fetching users: $e');
      // Handle error appropriately, e.g., show a snackbar
    } finally {
      await _dbService.close();
    }
  }

  Future<void> addUser(AppUser user) async {
    try {
      await _dbService.connect();
      await _dbService.addUser(user.name!, user.email!); // Use addUser
      await fetchUsers(); // Refresh the list after adding
    } catch (e) {
      print('Error adding user: $e');
    } finally {
      await _dbService.close();
    }
  }

  Future<void> updateUser(AppUser updatedUser) async {
    try {
      await _dbService.connect();
      await _dbService.updateUser(updatedUser.id!, updatedUser.name!, updatedUser.email!); // Use updateUser
      await fetchUsers(); // Refresh the list after updating
    } catch (e) {
      print('Error updating user: $e');
    } finally {
      await _dbService.close();
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _dbService.connect();
      await _dbService.deleteUser(id); // Use deleteUser
      await fetchUsers(); // Refresh the list after deleting
    } catch (e) {
      print('Error deleting user: $e');
    } finally {
      await _dbService.close();
    }
  }

  AppUser? getUserById(String id) {
    // This method will now rely on the _users list being up-to-date from fetchUsers
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }
}
