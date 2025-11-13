import 'package:postgres/postgres.dart';
import 'package:flutter/foundation.dart'; // For kDebugMode

class DatabaseService {
  final String dbUrl;
  Connection? _connection;

  DatabaseService({required this.dbUrl});

  Future<void> connect() async {
    // The Connection object itself doesn't have an 'isClosed' getter in postgres 3.x.x
    // We rely on _connection being null if it's not connected or was closed.
    if (_connection != null) {
      // If _connection is not null, assume it's open.
      // If it was closed, subsequent operations will throw, and we'll reconnect.
      return;
    }
    try {
      _connection = await Connection.openFromUrl(dbUrl);
      if (kDebugMode) {
        print('Database connected: ${_connection != null ? "Yes" : "No"}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error connecting to database: $e');
      }
      _connection = null; // Ensure connection is null on failure
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    if (_connection == null) { // Check if connection is null
      await connect(); // Reconnect if not connected
    }
    try {
      final results = await _connection!.execute('SELECT * FROM users'); // Use execute
      return results.map((row) => row.toColumnMap()).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching users: $e');
      }
      _connection = null; // Mark connection as potentially bad
      return [];
    }
  }

  Future<void> addUser(String name, String email) async {
    if (_connection == null) { // Check if connection is null
      await connect(); // Reconnect if not connected
    }
    try {
      await _connection!.execute( // Use execute
        'INSERT INTO users(name, email) VALUES(@name, @email)',
        parameters: {'name': name, 'email': email}, // Use parameters
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error adding user: $e');
      }
      _connection = null; // Mark connection as potentially bad
    }
  }

  Future<void> updateUser(String id, String name, String email) async {
    if (_connection == null) { // Check if connection is null
      await connect(); // Reconnect if not connected
    }
    try {
      await _connection!.execute( // Use execute
        'UPDATE users SET name = @name, email = @email WHERE id = @id',
        parameters: {'id': id, 'name': name, 'email': email}, // Use parameters
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error updating user: $e');
      }
      _connection = null; // Mark connection as potentially bad
    }
  }

  Future<void> deleteUser(String id) async {
    if (_connection == null) { // Check if connection is null
      await connect(); // Reconnect if not connected
    }
    try {
      await _connection!.execute( // Use execute
        'DELETE FROM users WHERE id = @id',
        parameters: {'id': id}, // Use parameters
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting user: $e');
      }
      _connection = null; // Mark connection as potentially bad
    }
  }

  Future<void> close() async {
    await _connection?.close();
    _connection = null;
    if (kDebugMode) {
      print('Database connection closed');
    }
  }
}