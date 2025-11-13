import 'package:flutter_test/flutter_test.dart';
import 'package:admin_app/providers/user_provider.dart';
import 'package:admin_app/models/user_model.dart';

void main() {
  group('UserProvider', () {
    late UserProvider userProvider;

    setUp(() {
      userProvider = UserProvider();
    });

    test('users list is initially populated with 5 users', () {
      expect(userProvider.users, isNotEmpty);
      expect(userProvider.users.length, 5);
    });

    test('fetchUsers ensures the users list is available', () async {
      await userProvider.fetchUsers();
      expect(userProvider.users, isNotEmpty);
      expect(userProvider.users.length, 5); // Based on the mock data in UserProvider
    });

    test('addUser adds a new user to the list', () async {
      final initialLength = userProvider.users.length;
      final newUser = AppUser(
        id: 'unique_id_6', // Use a unique ID
        name: 'Test User',
        email: 'test@example.com',
        phone: '111-222-3333',
        role: 'user',
        isActive: true,
        registrationDate: DateTime.now(),
      );

      userProvider.addUser(newUser);

      expect(userProvider.users.length, initialLength + 1);
      expect(userProvider.users.last.name, 'Test User');
    });

    test('updateUser updates an existing user', () async {
      final userToUpdate = userProvider.users.first;
      final updatedName = 'Updated Name';
      final updatedUser = userToUpdate.copyWith(name: updatedName);

      userProvider.updateUser(updatedUser);

      final foundUser = userProvider.getUserById(userToUpdate.id!);
      expect(foundUser?.name, updatedName);
    });

    test('deleteUser removes a user from the list', () async {
      final initialLength = userProvider.users.length;
      final userToDelete = userProvider.users.first;

      userProvider.deleteUser(userToDelete.id!);

      expect(userProvider.users.length, initialLength - 1);
      expect(userProvider.getUserById(userToDelete.id!), isNull);
    });

    test('getUserById returns the correct user', () async {
      final user = userProvider.users.first;
      final foundUser = userProvider.getUserById(user.id!);
      expect(foundUser, user);
    });

    test('getUserById returns null if user not found', () async {
      final foundUser = userProvider.getUserById('non_existent_id');
      expect(foundUser, isNull);
    });
  });
}
