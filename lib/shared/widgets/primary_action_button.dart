import 'package:material_ui/material_ui.dart';

/// Botão de ação principal reutilizável (CTA).
class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Text(label);
    if (icon == null) {
      return FilledButton(onPressed: onPressed, child: text);
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: text,
    );
  }
}
