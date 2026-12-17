import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Header ស្តង់ដារសម្រាប់ទំព័ររង (Sub-pages) ដើម្បីឱ្យកម្ពស់ និងរចនាបថដូច `AppShell` (Settings)។
class SubPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const SubPageAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.actions,
  });

  static const double height = 72;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headerBg = isDark ? const Color(0xFF0F1C38) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFFE2E8F0);
    final titleColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final iconColor = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF334155);

    return Container(
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: AppBar(
        toolbarHeight: height,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: titleColor,
        centerTitle: true,
        leading: IconButton(
          onPressed:
              onBack ??
              () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/settings');
                }
              },
          icon: Icon(Icons.chevron_left, size: 26, color: iconColor),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: titleColor,
          ),
        ),
        actions: actions,
      ),
    );
  }
}
