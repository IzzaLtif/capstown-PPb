import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/failure_banner.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _businessController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _serverUrlController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _showServerConfig = false;

  @override
  void initState() {
    super.initState();
    _serverUrlController.text = context.read<AuthProvider>().apiBaseUrl;
  }

  @override
  void dispose() {
    _businessController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _serverUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final auth = context.read<AuthProvider>();
    if (_showServerConfig && _serverUrlController.text.trim().isNotEmpty) {
      await auth.updateApiBaseUrl(_serverUrlController.text);
    }

    if (_isRegisterMode) {
      await auth.register(
        businessName: _businessController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      await auth.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.espresso,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.coffee_rounded,
                          color: AppTheme.crema,
                          size: 36,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Coffee Supply Platform',
                          style: textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isRegisterMode
                              ? 'Daftarkan akun kedai atau bisnis kopi Anda.'
                              : 'Masuk untuk mengelola pasokan & pesanan kopi.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppTheme.creamBackground
                                .withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (auth.authFailure != null) ...[
                    FailureBanner(
                      failure: auth.authFailure!,
                      onRetry: auth.isSubmitting ? null : _submit,
                      onDismiss: auth.clearAuthFailure,
                    ),
                    const SizedBox(height: 16),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(
                                  value: false,
                                  label: Text('Masuk'),
                                  icon: Icon(Icons.login_rounded),
                                ),
                                ButtonSegment(
                                  value: true,
                                  label: Text('Daftar'),
                                  icon: Icon(Icons.person_add_outlined),
                                ),
                              ],
                              selected: {_isRegisterMode},
                              onSelectionChanged: (selection) {
                                auth.clearAuthFailure();
                                setState(() {
                                  _isRegisterMode = selection.first;
                                });
                              },
                            ),
                            const SizedBox(height: 16),
                            if (_isRegisterMode) ...[
                              TextFormField(
                                controller: _businessController,
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  final v = (value ?? '').trim();
                                  if (v.length < 3) {
                                    return 'Nama bisnis minimal 3 karakter.';
                                  }
                                  return null;
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Nama Bisnis / Kedai *',
                                  prefixIcon: Icon(Icons.storefront_outlined),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final v = (value ?? '').trim();
                                if (!v.contains('@') || v.length < 5) {
                                  return 'Masukkan alamat email yang valid.';
                                }
                                return null;
                              },
                              decoration: const InputDecoration(
                                labelText: 'Email *',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              validator: (value) {
                                final v = value ?? '';
                                if (v.length < 6) {
                                  return 'Password minimal 6 karakter.';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: 'Password *',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  }),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: auth.isSubmitting ? null : _submit,
                              child: auth.isSubmitting
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(_isRegisterMode ? 'Daftar' : 'Masuk'),
                            ),
                            const SizedBox(height: 10),
                            TextButton.icon(
                              onPressed: () => setState(() {
                                _showServerConfig = !_showServerConfig;
                              }),
                              icon: const Icon(Icons.settings_ethernet, size: 18),
                              label: Text(
                                _showServerConfig
                                    ? 'Sembunyikan URL Server'
                                    : 'Atur URL Server REST',
                              ),
                            ),
                            if (_showServerConfig) ...[
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _serverUrlController,
                                keyboardType: TextInputType.url,
                                decoration: const InputDecoration(
                                  labelText: 'URL Server REST',
                                  hintText: 'http://127.0.0.1:8080',
                                  prefixIcon: Icon(Icons.link),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
