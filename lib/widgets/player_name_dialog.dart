import 'package:flutter/material.dart';

/// Тоглогчийн нэр оруулах Dialog.
class PlayerNameDialog extends StatefulWidget {
  const PlayerNameDialog({super.key, required this.onStart, this.initialName});

  final ValueChanged<String> onStart;

  /// Өмнө ашигласан нэр (байвал урьдчилан бөглөнө).
  final String? initialName;

  @override
  State<PlayerNameDialog> createState() => _PlayerNameDialogState();
}

class _PlayerNameDialogState extends State<PlayerNameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Тоглогчийн нэр'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Нэрээ оруулна уу',
          hintText: 'Жнь: Болд, Баяраа...',
        ),
        autofocus: true,
        maxLength: 16,
        textInputAction: TextInputAction.done,
        onSubmitted: (value) {
          final name = value.trim();
          widget.onStart(name.isEmpty ? 'Тоглогч' : name);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Болих'),
        ),
        FilledButton(
          onPressed: () {
            final name = _controller.text.trim();
            widget.onStart(name.isEmpty ? 'Тоглогч' : name);
          },
          child: const Text('Эхлэх'),
        ),
      ],
    );
  }
}
