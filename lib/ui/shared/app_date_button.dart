import 'package:material_ui/material_ui.dart';

class AppDateButton extends StatelessWidget {
  const AppDateButton({
    super.key,
    required this.date,
    required this.onPressed,
    this.leadingIcon,
  });

  final DateTime date;
  final VoidCallback onPressed;
  final IconData? leadingIcon;

  static String formatDate(DateTime day) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${day.day} ${months[day.month - 1]} ${day.year}';
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        side: const BorderSide(color: Colors.grey),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),
      child: Row(
        children: [
          if (leadingIcon != null) Icon(leadingIcon),
          Expanded(
            child: Text(
              formatDate(date),
              textAlign:
                  leadingIcon == null ? TextAlign.start : TextAlign.center,
            ),
          ),
          const Icon(Icons.calendar_today_outlined),
        ],
      ),
    );
  }
}
