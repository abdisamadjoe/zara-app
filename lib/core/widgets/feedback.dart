import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// A grey block standing in for content that is loading.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height = 16, this.radius = Corner.tag});
  final double? width;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: AppColors.raised, borderRadius: radius),
  );
}

/// Placeholder rows in the shape of the lists they stand in for.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({super.key, this.count = 6, this.photo = false});
  final int count;
  final bool photo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: PageLayout.insets(context, top: Space.x16),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: Space.x24),
        itemBuilder: (_, _) => Row(
          children: [
            if (photo) ...[
              const SkeletonBox(width: 64, height: 64, radius: Corner.photo),
              const SizedBox(width: Space.x12),
            ],
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FractionallySizedBox(widthFactor: 0.7, child: SkeletonBox()),
                  SizedBox(height: Space.x8),
                  FractionallySizedBox(widthFactor: 0.4, child: SkeletonBox(height: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Says what belongs here and how to fill it.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.actionLabel, this.onAction});

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: PageLayout.insets(context, top: Space.x48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: AppColors.textMuted),
            const SizedBox(height: Space.x16),
            Text(title, style: AppText.section),
            if (message != null) ...[
              const SizedBox(height: Space.x4),
              Text(message!, style: AppText.body.copyWith(color: AppColors.textSecondary)),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: Space.x24),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Padding(
      padding: PageLayout.insets(context, top: Space.x48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('This did not load', style: AppText.section),
          const SizedBox(height: Space.x4),
          Text(friendlyError(error), style: AppText.body.copyWith(color: AppColors.textSecondary)),
          if (onRetry != null) ...[
            const SizedBox(height: Space.x24),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    ),
  );
}

String friendlyError(Object e) {
  final s = e.toString();
  if (s.contains('permission-denied')) return 'You do not have access to this.';
  if (s.contains('unavailable') || s.contains('network')) return 'Check your internet connection and try again.';
  if (s.startsWith('Exception: ')) return s.substring(11);
  return 'Something went wrong. Try again in a moment.';
}

/// Renders an [AsyncValue] with the shared loading and error views.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loading = const SkeletonRows(),
  });
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final Widget loading;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(value.requireValue);
    if (value.hasError) return ErrorView(error: value.error!, onRetry: onRetry);
    return Align(alignment: Alignment.topCenter, child: loading);
  }
}

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? AppColors.danger : null));
}

/// Runs a save, delete or toggle and says so when it fails. True when it worked.
Future<bool> attempt(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) showSnack(context, friendlyError(e), error: true);
    return false;
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Go back',
  bool danger = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel),
        ),
        TextButton(
          style: danger ? TextButton.styleFrom(foregroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Asks for one line of text. Null when dismissed.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  String? message,
  required String fieldLabel,
  required String confirmLabel,
  String cancelLabel = 'Go back',
  String initial = '',
  TextInputType? keyboardType,
  String? Function(String?)? validator,
  bool danger = false,
}) => showDialog<String>(
  context: context,
  builder: (_) => _PromptDialog(
    title: title,
    message: message,
    fieldLabel: fieldLabel,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    initial: initial,
    keyboardType: keyboardType,
    validator: validator,
    danger: danger,
  ),
);

class _PromptDialog extends StatefulWidget {
  const _PromptDialog({
    required this.title,
    required this.message,
    required this.fieldLabel,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.initial,
    required this.keyboardType,
    required this.validator,
    required this.danger,
  });
  final String title;
  final String? message;
  final String fieldLabel;
  final String confirmLabel;
  final String cancelLabel;
  final String initial;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool danger;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _form = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.message != null) ...[Text(widget.message!), const SizedBox(height: Space.x16)],
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: widget.keyboardType,
              textCapitalization: widget.keyboardType == null ? TextCapitalization.sentences : TextCapitalization.none,
              decoration: InputDecoration(labelText: widget.fieldLabel),
              validator: widget.validator,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        TextButton(
          style: widget.danger ? TextButton.styleFrom(foregroundColor: AppColors.danger) : null,
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
