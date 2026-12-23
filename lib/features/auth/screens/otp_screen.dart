import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../services/auth_service.dart';
import '../../../services/service_providers.dart';
import '../widgets/code_field.dart';
import 'auth_scaffold.dart';

class OtpArgs {
  const OtpArgs({required this.phone, required this.verificationId, this.resendToken});
  final String phone;
  final String verificationId;
  final int? resendToken;
}

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.args});
  final OtpArgs args;
  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();
  late String _verificationId = widget.args.verificationId;
  late int? _resendToken = widget.args.resendToken;
  bool _loading = false;
  int _seconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) t.cancel();
      if (mounted) setState(() => _seconds--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_loading) return;
    if (_code.text.length != 6) {
      showSnack(context, 'Enter all 6 digits', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      // On success the router moves on by itself.
      await ref.read(authServiceProvider).confirmSmsCode(_verificationId, _code.text);
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    try {
      final sent = await ref
          .read(authServiceProvider)
          .startPhoneVerification(widget.args.phone, resendToken: _resendToken);
      if (sent != null) {
        _verificationId = sent.verificationId;
        _resendToken = sent.resendToken;
      }
      _startTimer();
      if (mounted) showSnack(context, 'New code sent');
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Enter Your',
      accent: 'Code',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Sent by SMS to ${widget.args.phone}', style: AppText.support),
              TextButton(
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: Space.x8)),
                onPressed: () => context.canPop() ? context.pop() : context.go('/login'),
                child: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: Space.x8),
          CodeField(controller: _code, onDone: _verify),
          const SizedBox(height: Space.x24),
          PrimaryButton(label: 'Confirm', loading: _loading, onPressed: _verify),
          const SizedBox(height: Space.x8),
          Center(
            child: TextButton(
              onPressed: _seconds > 0 ? null : _resend,
              child: Text(_seconds > 0 ? 'Send a New Code in $_seconds s' : 'Send a New Code'),
            ),
          ),
        ],
      ),
    );
  }
}
