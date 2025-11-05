import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../api_client.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _message;
  bool _loading = false;

  Future<void> _loadProtected() async {
    setState(() => _loading = true);
    final auth = Provider.of<AuthService>(context, listen: false);
    final api = ApiClient(auth);
    final res = await api.get('${auth.baseUrl}/api/protected');
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      setState(() => _message = body['message']);
    } else if (res.statusCode == 401) {
      // logged out by interceptor
      Navigator.pushReplacementNamed(context, '/');
    } else {
      setState(() => _message = 'Error: ${res.statusCode}');
    }
    setState(() => _loading = false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProtected();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Home'), actions: [
        IconButton(onPressed: () async { await auth.logout(); Navigator.pushReplacementNamed(context, '/'); }, icon: const Icon(Icons.logout))
      ]),
      body: Center(
        child: _loading ? const CircularProgressIndicator() : Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_message ?? 'No data'),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadProtected, child: const Text('Reload'))
          ],
        ),
      ),
    );
  }
}
