import 'package:material_ui/material_ui.dart';

enum AppButtonVariant { primary, secondary, destructive, outlined }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isEnabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? action = isEnabled ? onPressed : null;

    if (variant == AppButtonVariant.outlined) {
      return OutlinedButton(
        onPressed: action,
        child: Text(label),
      );
    }

    if (variant == AppButtonVariant.secondary) {
      return TextButton(
        onPressed: action,
        child: Text(label),
      );
    }

    if (variant == AppButtonVariant.destructive) {
      return ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        child: Text(label),
      );
    }

    return ElevatedButton(
      onPressed: action,
      child: Text(label),
    );
  }
}
