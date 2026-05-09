import 'package:attendance_wifi/database/config_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/github_config.dart';
import '../services/github_service.dart';


class ConfigScreen extends StatefulWidget {
  final GitHubConfig? existing;
  final void Function(BuildContext, GitHubConfig) onSaved;

  const ConfigScreen({super.key, this.existing, required this.onSaved});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _tokenCtrl = TextEditingController(text: widget.existing?.token);
  late final _ownerCtrl = TextEditingController(text: widget.existing?.owner);
  late final _repoCtrl = TextEditingController(text: widget.existing?.repo);
  late final _branchCtrl =
      TextEditingController(text: widget.existing?.branch ?? 'main');
  late final _fileCtrl = TextEditingController(
      text: widget.existing?.filePath ?? 'tasks.json');

  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _tokenCtrl.dispose();
    _ownerCtrl.dispose();
    _repoCtrl.dispose();
    _branchCtrl.dispose();
    _fileCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final cfg = GitHubConfig(
      token: _tokenCtrl.text.trim(),
      owner: _ownerCtrl.text.trim(),
      repo: _repoCtrl.text.trim(),
      branch: _branchCtrl.text.trim(),
      filePath: _fileCtrl.text.trim(),
    );

    final result = await GitHubService(cfg).validateRepo();
    if (!mounted) return;

    if (result.ok) {
      await ConfigStorage().save(cfg);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_registered', true);
      widget.onSaved(context, cfg);
    } else {
      setState(() {
        _loading = false;
        _error = result.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo / Header
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.task_alt_rounded,
                      color: Colors.white, size: 30),
                )
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: -0.2, end: 0),

                const SizedBox(height: 24),

                Text(
                  'Connect to\nGitHub',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: theme.colorScheme.onSurface,
                  ),
                ).animate().fadeIn(delay: 100.ms, duration: 400.ms),

                const SizedBox(height: 8),

                Text(
                  'Your tasks will be stored as tasks.json in your repo — every change becomes a real Git commit.',
                  style: theme.textTheme.bodyMedium,
                ).animate().fadeIn(delay: 150.ms, duration: 400.ms),

                const SizedBox(height: 36),

                // ── Token ──────────────────────────────────────────────────
                _Label('Personal Access Token'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _tokenCtrl,
                  obscureText: _obscure,
                  style: GoogleFonts.dmMono(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'ghp_xxxxxxxxxxxxxxxxxxxx',
                    hintStyle: GoogleFonts.dmMono(
                        fontSize: 13,
                        color: theme.colorScheme.onSurface.withOpacity(0.3)),
                    prefixIcon: const Icon(Icons.key_rounded, size: 20),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                            size: 18,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                        IconButton(
                          icon: const Icon(Icons.content_paste_rounded,
                              size: 18),
                          tooltip: 'Paste',
                          onPressed: () async {
                            final data =
                                await Clipboard.getData('text/plain');
                            if (data?.text != null) {
                              _tokenCtrl.text = data!.text!.trim();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Token required';
                    if (!v.trim().startsWith('ghp_') &&
                        !v.trim().startsWith('github_pat_')) {
                      return 'Should start with ghp_ or github_pat_';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 6),
                _Hint(
                    'github.com → Settings → Developer settings → Personal access tokens (needs repo scope)'),

                const SizedBox(height: 20),

                // ── Owner + Repo ───────────────────────────────────────────
                _Label('Repository'),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ownerCtrl,
                        decoration: const InputDecoration(
                          hintText: 'owner',
                          prefixIcon:
                              Icon(Icons.person_outline_rounded, size: 20),
                        ),
                        validator: (v) => (v?.trim().isEmpty ?? true)
                            ? 'Required'
                            : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('/',
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.3))),
                    ),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _repoCtrl,
                        decoration: const InputDecoration(
                          hintText: 'repository',
                          prefixIcon:
                              Icon(Icons.folder_outlined, size: 20),
                        ),
                        validator: (v) => (v?.trim().isEmpty ?? true)
                            ? 'Required'
                            : null,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 250.ms),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label('Branch'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _branchCtrl,
                            decoration: const InputDecoration(
                              hintText: 'main',
                              prefixIcon: Icon(Icons.call_split_rounded,
                                  size: 20),
                            ),
                            validator: (v) => (v?.trim().isEmpty ?? true)
                                ? 'Required'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label('File path in repo'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _fileCtrl,
                            decoration: const InputDecoration(
                              hintText: 'tasks.json',
                              prefixIcon:
                                  Icon(Icons.data_object_rounded, size: 20),
                            ),
                            validator: (v) => (v?.trim().isEmpty ?? true)
                                ? 'Required'
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 32),

                // Error banner
                if (_error != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD64045).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFD64045).withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: Color(0xFFD64045), size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(_error!,
                              style: const TextStyle(
                                  color: Color(0xFFD64045), fontSize: 13)),
                        ),
                      ],
                    ),
                  ).animate().shakeX(amount: 4),

                // Connect button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _loading ? null : _connect,
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _loading
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.cloud_done_rounded),
                              const SizedBox(width: 10),
                              Text(
                                'Connect & Continue',
                                style: GoogleFonts.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ).animate().fadeIn(delay: 350.ms),

                const SizedBox(height: 24),

                // Steps hint
                _StepHint(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
      );
}

class _Hint extends StatelessWidget {
  final String text;
  const _Hint(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withOpacity(0.4),
                  fontSize: 11,
                )),
      );
}

class _StepHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = [
      ('1', 'Create a new GitHub repo (public or private)'),
      ('2', 'Go to Settings → Developer settings → PAT → Generate new token'),
      ('3', 'Select repo scope → copy the token starting with ghp_'),
      ('4', 'Paste it above and tap Connect'),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: theme.colorScheme.outline.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick setup',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.8,
              )),
          const SizedBox(height: 12),
          ...steps.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(s.$1,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.$2,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withOpacity(0.6))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
