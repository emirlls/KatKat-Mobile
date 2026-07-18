import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';
import 'katkat_error_banner.dart';

/// Mirrors `components/Input.tsx`: a labeled text field, with a show/hide toggle when
/// [isPassword] is set (the same eye/eye-off affordance as the web app's password fields).
class KatKatInput extends StatefulWidget {
  final String? label;
  final String? error;
  final TextEditingController? controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  final bool enabled;

  const KatKatInput({
    super.key,
    this.label,
    this.error,
    this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.onChanged,
    this.initialValue,
    this.enabled = true,
  });

  @override
  State<KatKatInput> createState() => _KatKatInputState();
}

class _KatKatInputState extends State<KatKatInput> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: colors.textMuted)),
          const SizedBox(height: 4),
        ],
        TextFormField(
          controller: widget.controller,
          initialValue: widget.controller == null ? widget.initialValue : null,
          obscureText: widget.isPassword && !_visible,
          keyboardType: widget.keyboardType,
          onChanged: widget.onChanged,
          enabled: widget.enabled,
          decoration: InputDecoration(
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(_visible ? Icons.visibility_off : Icons.visibility, color: colors.textMuted),
                    tooltip: _visible ? 'Parolayı gizle' : 'Parolayı göster',
                    onPressed: () => setState(() => _visible = !_visible),
                  )
                : null,
          ),
        ),
        if (widget.error != null) ...[
          const SizedBox(height: 4),
          KatKatErrorBanner(message: widget.error!),
        ],
      ],
    );
  }
}
