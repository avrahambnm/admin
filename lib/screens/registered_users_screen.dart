import 'package:admin_app/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/user_provider.dart';

class RegisteredUsersScreen extends StatefulWidget {
  const RegisteredUsersScreen({super.key});

  @override
  State<RegisteredUsersScreen> createState() => _RegisteredUsersScreenState();
}

class _RegisteredUsersScreenState extends State<RegisteredUsersScreen> {
  late List<AppUser> _allUsers;
  List<AppUser> _filteredUsers = [];
  final _searchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterUsers);
    // Fetch users asynchronously and then update the state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchUsersAndSetState();
    });
  }

  Future<void> _fetchUsersAndSetState() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.fetchUsers();
    setState(() {
      _allUsers = userProvider.users;
      _filteredUsers = _allUsers;
    });
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredUsers = _allUsers.where((user) {
        final nameLower = (user.name ?? '').toLowerCase();
        final emailLower = (user.email ?? '').toLowerCase();
        final phoneLower = (user.phone ?? '').toLowerCase();
        return nameLower.contains(query) ||
               emailLower.contains(query) ||
               phoneLower.contains(query);
      }).toList();
    });
  }

  Future<void> _launchWhatsApp(String phone) async {
    final Uri url = Uri.parse('https://wa.me/$phone');
    if (!await launchUrl(url)) {
      // Consider showing a snackbar or dialog on error
    }
  }

  Future<void> _launchEmail(String email) async {
    final Uri url = Uri.parse('mailto:$email');
    if (!await launchUrl(url)) {
      // Consider showing a snackbar or dialog on error
    }
  }

  Future<void> _showAddEditUserDialog({AppUser? user}) async {
    final isEditing = user != null;
    final nameController = TextEditingController(text: user?.name);
    final emailController = TextEditingController(text: user?.email);
    final phoneController = TextEditingController(text: user?.phone);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'ערוך לקוח' : 'הוסף לקוח חדש'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'שם'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'שם לא יכול להיות ריק';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'מייל'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'מייל לא יכול להיות ריק';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'אנא הזן מייל תקין';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'טלפון'),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'טלפון לא יכול להיות ריק';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ביטול'),
          ),
          TextButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final userProvider = Provider.of<UserProvider>(context, listen: false);
                if (isEditing) {
                  final updatedUser = user!.copyWith(
                    name: nameController.text,
                    email: emailController.text,
                    phone: phoneController.text,
                  );
                  userProvider.updateUser(updatedUser);
                } else {
                  final newUser = AppUser(
                    id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple unique ID
                    name: nameController.text,
                    email: emailController.text,
                    phone: phoneController.text,
                    role: 'user', // Default role
                    isActive: true,
                    registrationDate: DateTime.now(),
                  );
                  userProvider.addUser(newUser);
                }
                Navigator.of(context).pop();
              }
            },
            child: const Text('שמור'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('לקוחות רשומים'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'חיפוש לפי שם, מייל או טלפון...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: _filteredUsers.isEmpty
                ? const Center(child: Text('לא נמצאו לקוחות תואמים.'))
                : ListView.builder(
                    itemCount: _filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = _filteredUsers[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          onTap: () => _showAddEditUserDialog(user: user),
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            child: Text(
                              (user.name ?? '').isNotEmpty ? (user.name ?? '')[0] : '',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary),
                            ),
                          ),
                          title: Text(user.name ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.phone ?? 'N/A'),
                              Text(user.email ?? 'N/A'),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.message, color: Theme.of(context).colorScheme.primary),
                                onPressed: () => _launchWhatsApp(user.phone ?? ''),
                                tooltip: 'שלח וואטסאפ',
                              ),
                              IconButton(
                                icon: Icon(Icons.email, color: Theme.of(context).colorScheme.secondary),
                                onPressed: () => _launchEmail(user.email ?? ''),
                                tooltip: 'שלח מייל',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditUserDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

