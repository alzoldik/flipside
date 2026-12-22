import 'package:flutter/material.dart';

import 'package:flipside/core/widgets/pill_button.dart';
import 'package:flipside/features/auth/data/auth_service.dart';
import 'package:flipside/features/auth/logic/email_rule.dart';

/// Asks for an email. True once a link was sent.
Future<bool> showAuthSheet(
  BuildContext context, {
  required AuthService service,
  required bool signUp,
}) async {
  final done = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (_) => AuthSheet(service: service, signUp: signUp),
  );
  return done ?? false;
}

class AuthSheet extends StatefulWidget {
  const AuthSheet({super.key, required this.service, required this.signUp});

  final AuthService service;
  final bool signUp;

  @override
  State<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends State<AuthSheet> {
  final _email = TextEditingController();
  String? _error;
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final email = _email.text.trim();
    final error = emailError(email);
    if (error != null) return setState(() => _error = error);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.service.sendLink(email, signUp: widget.signUp);
      if (mounted) setState(() => _sent = true);
    } catch (_) {
      if (mounted) setState(() => _error = "That didn't work. Try again.");
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_sent,
    // However the last page is closed, the link was sent.
    onPopInvokedWithResult: (popped, _) {
      if (!popped) Navigator.of(context).pop(true);
    },
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        25,
        30,
        25,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _sent ? _done() : _form(),
        ),
      ),
    ),
  );

  List<Widget> _form() => [
    _title(widget.signUp ? 'Create your account' : 'Good to see you'),
    _text(
      "Enter your email and we'll send you a link. There is no password to "
      'remember.',
    ),
    const SizedBox(height: 20),
    TextField(
      controller: _email,
      readOnly: _busy,
      autofocus: true,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => _send(),
      onChanged: (_) {
        if (_error != null) setState(() => _error = null);
      },
      decoration: InputDecoration(labelText: 'Email', errorText: _error),
    ),
    const SizedBox(height: 18),
    PillButton('Send the link', busy: _busy, onTap: _send),
  ];

  List<Widget> _done() => [
    _title('Check your inbox'),
    _text('The link for ${_email.text.trim()} is on its way.'),
    const SizedBox(height: 22),
    PillButton('Done', onTap: () => Navigator.of(context).pop(true)),
  ];

  Widget _title(String title) => Text(
    title,
    style: const TextStyle(fontSize: 30, height: 1.2, letterSpacing: -.7),
  );

  Widget _text(String text) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(text, style: const TextStyle(fontSize: 16, height: 1.45)),
  );
}
