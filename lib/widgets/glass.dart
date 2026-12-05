import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

bool isDesktopWidth(BuildContext context) => MediaQuery.sizeOf(context).width >= 1100;
bool isTabletWidth(BuildContext context) => MediaQuery.sizeOf(context).width >= 780;
double pageMaxWidth(BuildContext context) => isDesktopWidth(context) ? 1220 : (isTabletWidth(context) ? 960 : 560);

Widget centeredPage(BuildContext context, Widget child, {EdgeInsetsGeometry? padding}) {
  return Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: pageMaxWidth(context)),
      child: Padding(
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 20),
        child: child,
      ),
    ),
  );
}

class GlassBackground extends StatelessWidget {
  final Widget child;
  final Color? base;
  const GlassBackground({super.key, required this.child, this.base});

  Widget _blob(Color c) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [c, c.withAlpha(0)]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = base ?? (dark ? AppColors.darkBg : AppColors.bg);
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: bg,
              gradient: LinearGradient(
                colors: dark
                    ? const [Color(0xFF0B1020), Color(0xFF12182A), Color(0xFF0F1728)]
                    : const [Color(0xFFF5F2FF), Color(0xFFF5F8FF), Color(0xFFEEF4FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        Positioned(top: -160, left: -110, width: 430, height: 430, child: _blob(dark ? const Color(0x554F46E5) : const Color(0x557C70FF))),
        Positioned(top: 70, right: -150, width: 420, height: 420, child: _blob(dark ? const Color(0x3322C7B8) : const Color(0x445ADCE3))),
        Positioned(bottom: -190, left: -80, width: 500, height: 500, child: _blob(dark ? const Color(0x3348C5FF) : const Color(0x44B894FF))),
        Positioned(bottom: 120, right: -120, width: 340, height: 340, child: _blob(dark ? const Color(0x228B5CF6) : const Color(0x33E9A5FF))),
        Positioned.fill(child: child),
      ],
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final double borderWidth;
  final Color? tint;
  final double blur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.onTap,
    this.borderColor,
    this.borderWidth = 1,
    this.tint,
    this.blur = 22,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final br = BorderRadius.circular(radius);
    final bg = dark ? (tint == null || tint!.computeLuminance() > .35 ? const Color(0xFF192238) : tint) : (tint ?? Colors.white.withAlpha(210));
    final border = borderColor ?? (dark ? Colors.white.withAlpha(24) : Colors.white.withAlpha(214));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: [
          BoxShadow(
            color: dark ? const Color(0x66000A1E) : const Color(0x24141E50),
            blurRadius: 32,
            offset: const Offset(0, 18),
            spreadRadius: -18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Material(
            color: bg,
            shape: RoundedRectangleBorder(borderRadius: br, side: BorderSide(color: border, width: borderWidth)),
            child: InkWell(
              onTap: onTap,
              borderRadius: br,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool showDot;

  const GlassIconButton({super.key, required this.icon, required this.onPressed, required this.tooltip, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 50,
        height: 50,
        child: Stack(
          children: [
            Positioned.fill(
              child: GlassCard(
                radius: 25,
                padding: EdgeInsets.zero,
                onTap: onPressed,
                child: Center(child: Icon(icon, size: 20, color: dark ? Colors.white : AppColors.ink, semanticLabel: tooltip)),
              ),
            ),
            if (showDot)
              Positioned(
                top: 11,
                right: 12,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.dot,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.8),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final String? trailing;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    this.trailing,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.color = AppColors.primary,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final top = Color.lerp(color, Colors.white, 0.18)!;
    return Semantics(
      button: true,
      enabled: enabled,
      label: trailing == null ? label : '$label, $trailing',
      excludeSemantics: true,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled || loading ? 1 : 0.45,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height),
            gradient: LinearGradient(
              colors: enabled || loading ? [top, color, Color.lerp(color, Colors.black, 0.08)!] : [const Color(0xFFB8BECC), const Color(0xFFA9B0C0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: enabled
                ? [BoxShadow(color: color.withAlpha(100), blurRadius: 28, offset: const Offset(0, 14), spreadRadius: -12)]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              borderRadius: BorderRadius.circular(height),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: Center(
                  child: loading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              if (icon != null) Icon(icon, color: Colors.white, size: 20),
                              Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                              if (trailing != null)
                                Text('·  $trailing', style: TextStyle(color: Colors.white.withAlpha(220), fontSize: 15, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color foreground;
  final Color? borderColor;

  const SecondaryButton({super.key, required this.label, this.icon, this.onPressed, this.foreground = AppColors.ink, this.borderColor});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      child: GlassCard(
        radius: 30,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        onTap: onPressed,
        tint: dark ? const Color(0x99202B45) : Colors.white.withAlpha(170),
        borderColor: borderColor,
        borderWidth: borderColor == null ? 1 : 1.5,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 19, color: dark ? (foreground == AppColors.bad ? Theme.of(context).colorScheme.error : foreground == AppColors.ink || foreground == AppColors.muted ? Theme.of(context).colorScheme.onSurface : foreground) : foreground), const SizedBox(width: 8)],
            Flexible(child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: dark ? (foreground == AppColors.bad ? Theme.of(context).colorScheme.error : foreground == AppColors.ink || foreground == AppColors.muted ? Theme.of(context).colorScheme.onSurface : foreground) : foreground, fontWeight: FontWeight.w700, fontSize: 15.5))),
          ],
        ),
      ),
    );
  }
}

enum TagKind { ok, bad, info, warn, neutral }

class StatusTag extends StatelessWidget {
  final String text;
  final TagKind kind;
  final IconData? icon;
  const StatusTag(this.text, {super.key, this.kind = TagKind.info, this.icon});

  @override
  Widget build(BuildContext context) {
    late Color bg, fg;
    late IconData ic;
    switch (kind) {
      case TagKind.ok:
        bg = AppColors.okSoft;
        fg = AppColors.ok;
        ic = Icons.check_rounded;
      case TagKind.bad:
        bg = AppColors.badSoft;
        fg = AppColors.bad;
        ic = Icons.close_rounded;
      case TagKind.warn:
        bg = AppColors.warnSoft;
        fg = AppColors.warn;
        ic = Icons.schedule_rounded;
      case TagKind.info:
        bg = AppColors.primarySoft;
        fg = AppColors.primary;
        ic = Icons.info_outline_rounded;
      case TagKind.neutral:
        bg = const Color(0xFFEDEFF4);
        fg = AppColors.ink2;
        ic = Icons.remove_rounded;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon ?? ic, size: 14, color: fg),
        const SizedBox(width: 5),
        Flexible(child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700))),
      ]),
    );
  }
}

class Avatar extends StatelessWidget {
  final String initials;
  final Color color;
  final double size;
  const Avatar({super.key, required this.initials, required this.color, this.size = 46});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color.lerp(color, Colors.white, 0.2)!, color], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: color.withAlpha(75), blurRadius: 18, offset: const Offset(0, 8), spreadRadius: -10)],
      ),
      child: Text(initials, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.32)),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(children: [
        Expanded(child: Text(text.toUpperCase(), style: AppText.eyebrow.copyWith(color: dark ? AppColors.darkMuted : AppColors.muted))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class IconBox extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  final double size;
  const IconBox(this.icon, {super.key, this.bg = AppColors.primarySoft, this.fg = AppColors.primary, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: fg, size: size * 0.5),
    );
  }
}

enum BannerKind { warn, bad, info }

class InfoBanner extends StatelessWidget {
  final BannerKind kind;
  final String? title;
  final String message;
  final Widget? trailing;
  const InfoBanner({super.key, required this.kind, this.title, required this.message, this.trailing});

  @override
  Widget build(BuildContext context) {
    late Color bg, border, fg, iconColor;
    late IconData icon;
    switch (kind) {
      case BannerKind.warn:
        bg = AppColors.warnSoft;
        border = AppColors.warnBorder;
        fg = AppColors.warnText;
        iconColor = AppColors.warn;
        icon = Icons.warning_amber_rounded;
      case BannerKind.bad:
        bg = AppColors.badSoft;
        border = AppColors.badBorder;
        fg = const Color(0xFF8E2A2A);
        iconColor = AppColors.bad;
        icon = Icons.error_outline_rounded;
      case BannerKind.info:
        bg = Theme.of(context).brightness == Brightness.dark ? const Color(0xB31A2138) : Colors.white.withAlpha(180);
        border = Theme.of(context).brightness == Brightness.dark ? AppColors.darkLine : AppColors.line;
        fg = Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.ink2;
        iconColor = Theme.of(context).brightness == Brightness.dark ? Colors.white70 : AppColors.muted;
        icon = Icons.info_outline_rounded;
    }
    return Semantics(
      liveRegion: kind != BannerKind.info,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 19, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: [if (title != null) TextSpan(text: '$title ', style: const TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: message)]),
              style: TextStyle(color: fg, fontSize: 13.5, height: 1.4),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ]),
      ),
    );
  }
}

class StepScaffold extends StatelessWidget {
  final String appBarTitle;
  final int step;
  final int totalSteps;
  final String stepLabel;
  final String title;
  final String helpText;
  final List<Widget> children;
  final Widget? bottom;

  const StepScaffold({
    super.key,
    required this.appBarTitle,
    required this.step,
    this.totalSteps = 4,
    required this.stepLabel,
    required this.title,
    required this.helpText,
    required this.children,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = isDesktopWidth(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: centeredPage(
            context,
            Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
                child: Row(children: [
                  GlassIconButton(icon: Icons.chevron_left_rounded, tooltip: 'Back', onPressed: () => Navigator.maybePop(context)),
                  Expanded(child: Text(appBarTitle, textAlign: TextAlign.center, style: AppText.h2.copyWith(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.ink))),
                  GlassIconButton(icon: Icons.help_outline_rounded, tooltip: 'Help', onPressed: () => showHelp(context, title, helpText)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                child: Semantics(
                  label: 'Step $step of $totalSteps',
                  child: Row(
                    children: List.generate(
                      totalSteps,
                      (i) => Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 5,
                          margin: EdgeInsets.only(right: i == totalSteps - 1 ? 0 : 6),
                          decoration: BoxDecoration(
                            color: i < step ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(0, 18, 0, 24),
                  children: [
                    Text('Step $step of $totalSteps · $stepLabel', style: AppText.step),
                    const SizedBox(height: 6),
                    Text(title, style: AppText.title.copyWith(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.ink)),
                    const SizedBox(height: 16),
                    if (desktop)
                      GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                      )
                    else
                      ...children,
                  ],
                ),
              ),
              if (bottom != null) Padding(padding: const EdgeInsets.fromLTRB(0, 4, 0, 12), child: desktop ? ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680), child: bottom!) : bottom!),
            ]),
          ),
        ),
      ),
    );
  }
}

void showHelp(BuildContext context, String title, String text) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => GlassSheet(
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const IconBox(Icons.help_outline_rounded),
        const SizedBox(height: 14),
        Text(title.replaceAll('\n', ' '), style: AppText.title.copyWith(fontSize: 21)),
        const SizedBox(height: 8),
        Text(text, style: AppText.body),
        const SizedBox(height: 20),
        PrimaryButton(label: 'Got it', onPressed: () => Navigator.pop(context)),
      ]),
    ),
  );
}

class GlassSheet extends StatelessWidget {
  final Widget child;
  const GlassSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          color: dark ? const Color(0xEE12192B) : Colors.white.withAlpha(228),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.of(context).padding.bottom),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(color: dark ? AppColors.darkLine : const Color(0xFFD5D9E3), borderRadius: BorderRadius.circular(3)),
                ),
              ),
              child,
            ]),
          ),
        ),
      ),
    );
  }
}

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool dot;
  final Widget? custom;
  const NavItem(this.icon, this.activeIcon, this.label, {this.dot = false, this.custom});
}

class GlassNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<NavItem> items;
  const GlassNavBar({super.key, required this.index, required this.onTap, required this.items});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [
          BoxShadow(color: Color(0x30141E50), blurRadius: 36, offset: Offset(0, 18), spreadRadius: -14),
          BoxShadow(color: Color(0x14141E50), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: Colors.white.withAlpha(200)),
              gradient: LinearGradient(colors: dark ? [AppColors.darkPanel, AppColors.darkPanelSoft] : [Colors.white.withAlpha(220), Colors.white.withAlpha(190)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(items.length, (i) {
                final it = items[i];
                final on = i == index;
                return Expanded(
                  child: Semantics(
                    selected: on,
                    button: true,
                    label: it.label,
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        height: 58,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: on ? scheme.primaryContainer : Colors.transparent,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                it.custom ?? Icon(on ? it.activeIcon : it.icon, size: 23, color: on ? scheme.onPrimaryContainer : scheme.onSurface),
                                const SizedBox(height: 2),
                                Text(it.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: on ? FontWeight.w700 : FontWeight.w600, color: on ? scheme.onPrimaryContainer : scheme.onSurfaceVariant)),
                              ],
                            ),
                            if (it.dot)
                              Positioned(
                                right: 16,
                                top: 12,
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(color: AppColors.dot, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
