import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Reusable Section Card that groups related content with consistent styling.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.margin = const EdgeInsets.only(bottom: AppDesignTokens.space16),
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
        border: Border.all(color: colorScheme.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDesignTokens.space18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(title: title, subtitle: subtitle),
            const SizedBox(height: AppDesignTokens.space14),
            child,
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
          ),
        ),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: AppDesignTokens.space6),
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: AppDesignTokens.lineHeightNormal,
            ),
          ),
        ],
      ],
    );
  }
}

/// Standardized card for selection items with consistent layout.
class SelectionTile extends StatelessWidget {
  const SelectionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusLarge),
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDesignTokens.durationMedium,
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(AppDesignTokens.space14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDesignTokens.radiusLarge),
            color: selected
                ? colorScheme.primaryContainer.withValues(alpha: 0.15)
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.5),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusGlyph(icon: icon, selected: selected),
              const SizedBox(width: AppDesignTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppDesignTokens.space4),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: AppDesignTokens.lineHeightNormal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppDesignTokens.space8),
                trailing!,
              ],
              const SizedBox(width: AppDesignTokens.space10),
              _RadioIndicator(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusGlyph extends StatelessWidget {
  const _StatusGlyph({required this.icon, this.selected = false});

  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: AppDesignTokens.touchTargetSmall,
      height: AppDesignTokens.touchTargetSmall,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected
            ? colorScheme.primaryContainer.withValues(alpha: 0.2)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      ),
      child: Icon(
        icon,
        size: AppDesignTokens.iconMedium,
        color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: AppDesignTokens.durationMedium,
      width: AppDesignTokens.touchTargetSmall - 8,
      height: AppDesignTokens.touchTargetSmall - 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          width: selected ? 3 : 1.5,
        ),
      ),
    );
  }
}

/// Standardized warning/error/info banner.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.type = InfoBannerType.info,
    this.icon,
  });

  final String message;
  final InfoBannerType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color bgColor;
    Color borderColor;
    Color textColor;
    IconData iconData;

    switch (type) {
      case InfoBannerType.success:
        bgColor = AppColors.successBg;
        borderColor = AppColors.successBorder;
        textColor = AppColors.success;
        iconData = Icons.check_circle_rounded;
        break;
      case InfoBannerType.warning:
        bgColor = AppColors.warningBg;
        borderColor = AppColors.warningBorder;
        textColor = AppColors.warningText;
        iconData = Icons.warning_rounded;
        break;
      case InfoBannerType.error:
        bgColor = AppColors.errorBg;
        borderColor = AppColors.errorBorder;
        textColor = AppColors.errorText;
        iconData = Icons.error_rounded;
        break;
      case InfoBannerType.info:
        bgColor = colorScheme.secondaryContainer.withValues(alpha: 0.2);
        borderColor = colorScheme.secondary;
        textColor = colorScheme.secondary;
        iconData = Icons.info_outline_rounded;
        break;
    }

    final usedIcon = icon ?? iconData;

    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.space14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusLarge),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(usedIcon, size: AppDesignTokens.iconMedium, color: textColor),
          const SizedBox(width: AppDesignTokens.space10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
                height: AppDesignTokens.lineHeightNormal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum InfoBannerType { info, success, warning, error }
