import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food/providers/auth_provider.dart';

enum AuthMode { selection, login, register }

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  AuthMode _authMode = AuthMode.selection;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  String _selectedLanguage = 'English';
  String _selectedCountry = 'United States';
  String _selectedCurrency = 'USD (\$)';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.eco, color: Colors.green),
            SizedBox(width: 8),
            Text('Community & Profile'),
          ],
        ),
        actions: [
          if (authProvider.isLoggedIn)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () {
                authProvider.logout();
                setState(() => _authMode = AuthMode.selection);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully')),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!authProvider.isLoggedIn) _buildAuthSection(authProvider),
            if (authProvider.isLoggedIn)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Welcome back, ${authProvider.userName}!',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),

            const SizedBox(height: 32),
            const Text('App Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildSettingsDropdown(
              label: 'Language',
              value: _selectedLanguage,
              items: ['English', 'Spanish', 'French', 'German'],
              onChanged: (val) => setState(() => _selectedLanguage = val!),
            ),
            const SizedBox(height: 12),
            _buildSettingsDropdown(
              label: 'Country',
              value: _selectedCountry,
              items: ['United States', 'United Kingdom', 'Canada', 'Australia', 'India'],
              onChanged: (val) => setState(() => _selectedCountry = val!),
            ),
            const SizedBox(height: 12),
            _buildSettingsDropdown(
              label: 'Currency',
              value: _selectedCurrency,
              items: ['USD (\$)', 'EUR (€)', 'GBP (£)', 'CAD (\$)'],
              onChanged: (val) => setState(() => _selectedCurrency = val!),
            ),

            const SizedBox(height: 32),
            const Text('About', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline),
                        SizedBox(width: 8),
                        Text('Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text('App Version: 1.0.0'),
                    SizedBox(height: 4),
                    Text('Scanner Engine: Google MLKit'),
                    SizedBox(height: 4),
                    Text('Data Provider: OpenFoodFacts (ODbL)'),
                    SizedBox(height: 4),
                    Text('AI Assistant: Powered by Gemini'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthSection(AuthProvider authProvider) {
    switch (_authMode) {
      case AuthMode.selection:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Join the Community', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => setState(() => _authMode = AuthMode.register),
              child: const Text('Create Account'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => setState(() => _authMode = AuthMode.login),
              child: const Text('Sign In'),
            ),
          ],
        );
      case AuthMode.login:
      case AuthMode.register:
        return _buildForm(authProvider);
    }
  }

  Widget _buildForm(AuthProvider authProvider) {
    bool isLogin = _authMode == AuthMode.login;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(isLogin ? 'Sign In' : 'Create Account', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (!isLogin) ...[
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: authProvider.isLoading ? null : () async {
                if (isLogin) {
                  await authProvider.login(_emailController.text, _passwordController.text);
                } else {
                  await authProvider.register(_nameController.text, _emailController.text, _passwordController.text);
                }
                if (mounted) setState(() => _authMode = AuthMode.selection);
              },
              child: authProvider.isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(isLogin ? 'Login' : 'Sign Up'),
            ),
            TextButton(
              onPressed: () => setState(() => _authMode = AuthMode.selection),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      initialValue: value,
      items: items.map((String item) {
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
    );
  }
}