import 'package:flutter/material.dart';

/// A filled button that ignores taps while [onSubmit] is still running, so a
/// double tap can't save twice.
class SubmitButton extends StatefulWidget {
  const SubmitButton({
    super.key,
    required this.onSubmit,
    required this.label,
    this.style,
  });

  final Future<void> Function() onSubmit;
  final String label;
  final ButtonStyle? style;

  @override
  State<SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<SubmitButton> {
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    try {
      await widget.onSubmit();
    } finally {
      _isSubmitting = false;
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    style: widget.style,
    onPressed: _submit,
    child: Text(widget.label),
  );
}
