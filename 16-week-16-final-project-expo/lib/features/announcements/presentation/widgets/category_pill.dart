import 'package:material_ui/material_ui.dart';

import '../../domain/entities/announcement.dart';

/// Warna dan ikon kategori yang konsisten di beranda, detail, dan tersimpan.
class CategoryStyle {
  const CategoryStyle({
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final IconData icon;

  static CategoryStyle of(AnnouncementCategory category, ColorScheme scheme) {
    return switch (category) {
      AnnouncementCategory.akademik => CategoryStyle(
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer,
        icon: Icons.school_outlined,
      ),
      AnnouncementCategory.sistem => CategoryStyle(
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer,
        icon: Icons.settings_suggest_outlined,
      ),
      AnnouncementCategory.kegiatan => CategoryStyle(
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer,
        icon: Icons.event_outlined,
      ),
      AnnouncementCategory.umum => CategoryStyle(
        background: scheme.surfaceContainerHighest,
        foreground: scheme.onSurfaceVariant,
        icon: Icons.campaign_outlined,
      ),
    };
  }
}

class CategoryPill extends StatelessWidget {
  const CategoryPill({required this.category, super.key});

  final AnnouncementCategory category;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(category, Theme.of(context).colorScheme);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.foreground),
          const SizedBox(width: 5),
          Text(
            category.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
