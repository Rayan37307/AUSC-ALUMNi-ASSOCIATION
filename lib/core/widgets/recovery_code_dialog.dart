import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shows a recovery code once and asks the user to save it.
Future<void> showRecoveryCodeDialog(
  BuildContext context,
  String code, {
  bool isNewAccount = false,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _RecoveryCodeDialog(
      code: code,
      isNewAccount: isNewAccount,
    ),
  );
}

class _RecoveryCodeDialog extends StatelessWidget {
  final String code;
  final bool isNewAccount;

  const _RecoveryCodeDialog({required this.code, required this.isNewAccount});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.key_rounded),
          SizedBox(width: 10),
          Expanded(child: Text('Your recovery code')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isNewAccount
                ? 'Save this code somewhere safe. You need it to reset your '
                      'password if you forget it. It shows only once.'
                : 'This is your new recovery code. Your old code stops '
                      'working now. Save it somewhere safe.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SelectableText(
              code,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recovery code copied')),
              );
            },
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy code'),
          ),
          const SizedBox(height: 10),
          Text(
            'Keep it private. Anyone with this code and your mobile number '
            'can change your password.',
            style: textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('I saved it'),
        ),
      ],
    );
  }
}
