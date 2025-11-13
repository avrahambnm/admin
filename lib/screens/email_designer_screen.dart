import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/user_provider.dart';

class EmailDesignerScreen extends StatefulWidget {
  const EmailDesignerScreen({super.key});

  @override
  State<EmailDesignerScreen> createState() => _EmailDesignerScreenState();
}

class _EmailDesignerScreenState extends State<EmailDesignerScreen> {
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();

  Future<void> _sendEmailToAll(List<String> emails) async {
    final String bcc = emails.join(',');
    final Uri url = Uri.parse('mailto:?bcc=$bcc&subject=${_subjectController.text}&body=${_bodyController.text}');
    if (!await launchUrl(url)) {
      // Handle error, e.g., show a snackbar
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = Provider.of<UserProvider>(context).users;
    final userEmails = users.map((user) => user.email).whereType<String>().toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('עיצוב ושליחת מייל'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'נושא',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _bodyController,
                decoration: const InputDecoration(
                  labelText: 'תוכן המייל',
                  border: OutlineInputBorder(),
                ),
                maxLines: 8,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'תצוגה מקדימה של המייל',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/logo.png', height: 100),
                      const SizedBox(height: 8),
                      const Text(
                        'להוציא ממך אותך',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const Divider(height: 30),
                      Text(_bodyController.text.isEmpty ? 'כאן יופיע תוכן המייל שתכתוב...' : _bodyController.text),
                      const SizedBox(height: 30),
                      const Text(
                        'בברכה,\nאברהם',
                        style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                        textAlign: TextAlign.center,
                      ),
                      const Divider(height: 30),
                      const Text('שם החברה: להוציא ממך אותך'),
                      const Text('טלפון: 050-0000000'),
                      const Text('מייל: contact@example.com'),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(icon: const Icon(Icons.public), onPressed: () {}, tooltip: 'אתר'),
                          IconButton(icon: const Icon(Icons.camera_alt), onPressed: () {}, tooltip: 'אינסטגרם'),
                          IconButton(icon: const Icon(Icons.message), onPressed: () {}, tooltip: 'וואטסאפ'),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.send),
                label: const Text('שלח לכל הלקוחות'),
                onPressed: () => _sendEmailToAll(userEmails),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}