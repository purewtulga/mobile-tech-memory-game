import 'package:flutter/material.dart';

/// Тоглогчийн нэр оруулах Dialog.
class PlayerNameDialog extends StatefulWidget {
  const PlayerNameDialog({super.key, required this.onStart});

  final ValueChanged<String> onStart;

  @override
  State<PlayerNameDialog> createState() => _PlayerNameDialogState();
}

class _PlayerNameDialogState extends State<PlayerNameDialog> {
  final TextEditingController _controller = TextEditingController();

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
        onSubmitted: (value) {
          final name = value.trim();
          widget.onStart(name.isEmpty ? 'Тоглогч' : name);
        },
      ),
      actions: [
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
