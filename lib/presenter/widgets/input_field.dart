import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';

/// A soft text field: it glows plum when focused and its icon follows.
class InputField extends StatefulWidget {
  const InputField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.textInputAction,
    this.onSubmitted,
    this.inputFormatters,
    this.textDirection,
    this.suffixText,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final TextDirection? textDirection;
  final String? suffixText;

  @override
  State<InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  final _focus = FocusNode();
  bool _hidden = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: Motion.medium,
      curve: Motion.fluid,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: focused
            ? [BoxShadow(color: p.plum.withValues(alpha: 0.16), blurRadius: 18, spreadRadius: -4, offset: const Offset(0, 6))]
            : const [],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focus,
        obscureText: widget.obscure && _hidden,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        validator: widget.validator,
        inputFormatters: widget.inputFormatters,
        textDirection: widget.textDirection,
        style: T.body(p).copyWith(fontWeight: FontWeight.w500),
        cursorColor: p.plum,
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: T.label(p),
          floatingLabelStyle: T.label(p).copyWith(color: p.plum),
          suffixText: widget.suffixText,
          filled: true,
          fillColor: focused ? p.surfaceHigh : p.paper,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          prefixIcon: AnimatedSwitcher(
            duration: Motion.quick,
            child: Icon(widget.icon, key: ValueKey(focused), color: focused ? p.plum : p.inkFaint, size: 21),
          ),
          suffixIcon: widget.obscure
              ? IconButton(
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: AnimatedSwitcher(
                    duration: Motion.quick,
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)),
                    child: Icon(
                      _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      key: ValueKey(_hidden),
                      color: p.inkFaint,
                      size: 20,
                    ),
                  ),
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.line)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.plum, width: 1.6)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.reject.withValues(alpha: 0.7))),
          focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: p.reject, width: 1.6)),
          errorStyle: T.small(p).copyWith(color: p.reject),
        ),
      ),
    );
  }
}
