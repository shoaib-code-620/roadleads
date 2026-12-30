// The design: road signage. Asphalt, warning amber, and Barlow, a typeface drawn from road signs.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'icons.dart';

abstract final class C {
  static const asphalt = Color(0xFF161B22);
  static const asphaltSoft = Color(0xFF252D38);
  static const amber = Color(0xFFFFB000);
  static const amberSoft = Color(0xFFFFF0CC);
  static const surface = Color(0xFFFFFFFF);
  static const ground = Color(0xFFEEF1F4);
  static const ink = Color(0xFF161B22);
  static const muted = Color(0xFF5B6573);
  static const faint = Color(0xFF9AA5B4);
  static const line = Color(0xFFD8DEE6);
  static const go = Color(0xFF11734B);
  static const goSoft = Color(0xFFDDF2E8);
  static const stop = Color(0xFFC62828);
  static const stopSoft = Color(0xFFFCE4E4);
  static const sky = Color(0xFF1F5FBF);
  static const skySoft = Color(0xFFE1ECFB);
}

const shadow = [BoxShadow(color: Color(0x1A161B22), blurRadius: 18, offset: Offset(0, 6))];

abstract final class T {
  static const hero = TextStyle(letterSpacing: 0, fontFamily: 'BarlowCondensed', fontWeight: FontWeight.w800, fontSize: 36, height: 1.06, color: C.ink);
  static const price = TextStyle(letterSpacing: 0, fontFamily: 'BarlowCondensed', fontWeight: FontWeight.w800, fontSize: 34, height: 1.1, color: C.ink, fontFeatures: [FontFeature.tabularFigures()]);
  static const heading = TextStyle(letterSpacing: 0, fontFamily: 'BarlowCondensed', fontWeight: FontWeight.w700, fontSize: 22, height: 1.18, color: C.ink);
  static const body = TextStyle(letterSpacing: 0, fontFamily: 'Barlow', fontWeight: FontWeight.w500, fontSize: 15, height: 1.4, color: C.ink);
  static const strong = TextStyle(letterSpacing: 0, fontFamily: 'Barlow', fontWeight: FontWeight.w700, fontSize: 16, height: 1.35, color: C.ink);
  static const muted = TextStyle(letterSpacing: 0, fontFamily: 'Barlow', fontWeight: FontWeight.w500, fontSize: 13.5, height: 1.35, color: C.muted);
}

/// A button that gives way slightly under the finger.
class Pressy extends StatefulWidget {
  const Pressy({super.key, required this.child, required this.onTap, this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  @override
  State<Pressy> createState() => _PressyState();
}

class _PressyState extends State<Pressy> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: widget.onTap != null,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  widget.onTap!();
                },
          child: AnimatedScale(scale: _down ? 0.96 : 1, duration: const Duration(milliseconds: 100), child: widget.child),
        ),
      );
}

/// New things slide in.
class Appear extends StatelessWidget {
  const Appear({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child)),
        child: child,
      );
}

/// Radar rings shown while we search.
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.color, this.size = 180, this.child});
  final Color color;
  final double size;
  final Widget? child;
  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: widget.size,
        child: Stack(alignment: Alignment.center, children: [
          for (var i = 0; i < 3; i++)
            AnimatedBuilder(
              animation: _c,
              builder: (_, _) {
                final t = (_c.value + i / 3) % 1;
                return Container(
                  width: widget.size * (0.3 + 0.7 * t),
                  height: widget.size * (0.3 + 0.7 * t),
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(width: 2, color: widget.color.withValues(alpha: 0.55 * (1 - t)))),
                );
              },
            ),
          ?widget.child,
        ]),
      );
}

/// A scrolling page with an optional header above it and an optional footer that stays above the keyboard.
class Page extends StatelessWidget {
  const Page({super.key, required this.children, this.title, this.footer, this.header});
  final List<Widget> children;
  final String? title;
  final Widget? footer, header;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.ground,
        appBar: title == null ? null : AppBar(title: Text(title!)),
        body: Column(children: [
          Expanded(
            child: ListView(padding: EdgeInsets.zero, children: [
              ?header,
              Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), child: Gap(children: children)),
            ]),
          ),
          if (footer != null)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(color: C.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(26)), boxShadow: shadow),
              padding: const EdgeInsets.all(16),
              child: SafeArea(top: false, child: footer!),
            ),
        ]),
      );
}

/// A column with even spacing.
class Gap extends StatelessWidget {
  const Gap({super.key, required this.children, this.gap = 12});
  final List<Widget> children;
  final double gap;
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: gap, children: children);
}

class Chips extends StatelessWidget {
  const Chips(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: children);
}

class Box extends StatelessWidget {
  const Box({super.key, required this.children, this.onTap, this.color = C.surface, this.unread = false});
  final List<Widget> children;
  final VoidCallback? onTap;
  final Color color;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final box = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(color: color, border: unread ? const Border(left: BorderSide(color: C.amber, width: 4)) : null),
        padding: const EdgeInsets.all(16),
        child: Gap(children: children),
      ),
    );
    return onTap == null ? box : Pressy(onTap: onTap, child: box);
  }
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 48, this.tint = C.amberSoft, this.color = C.ink});
  final IconData icon;
  final double size;
  final Color tint, color;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(size * 0.32)),
        child: Icon(icon, size: size * 0.55, color: color),
      );
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key});
  final String name;
  static const _colors = [Color(0xFF1F5FBF), Color(0xFF11734B), Color(0xFF8E44AD), Color(0xFFB5530F)];
  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: 24,
        backgroundColor: _colors[name.length % _colors.length],
        child: Text(name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join().toUpperCase(), style: T.heading.copyWith(color: C.surface, fontSize: 19)),
      );
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.icon, this.tint = C.ground, this.color = C.ink});
  final String label;
  final IconData? icon;
  final Color tint, color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, spacing: 4, children: [
          if (icon != null) Icon(icon, size: 14, color: color),
          Flexible(child: Text(label, style: T.muted.copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 13))),
        ]),
      );
}

/// Icon, title, short line, and something on the right.
class Item extends StatelessWidget {
  const Item({super.key, required this.icon, required this.title, this.subtitle, this.onTap, this.right});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? right;
  @override
  Widget build(BuildContext context) => Box(onTap: onTap, children: [
        Row(spacing: 12, children: [
          IconTile(icon, size: 44),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: T.strong),
              if (subtitle != null) Text(subtitle!, style: T.muted),
            ]),
          ),
          ?(right ?? (onTap == null ? null : const Icon(Mdi.chevronRight, color: C.faint))),
        ]),
      ]);
}

enum Kind { primary, secondary, danger, dark }

class Button extends StatelessWidget {
  const Button(this.label, {super.key, required this.onTap, this.kind = Kind.primary, this.icon, this.stacked = false});
  final bool stacked; // icon above the label, for narrow buttons in a row
  final String label;
  final VoidCallback? onTap; // null shows the button as unavailable
  final Kind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    final fill = off ? C.line : switch (kind) { Kind.primary => C.amber, Kind.secondary => C.surface, Kind.danger => C.stopSoft, Kind.dark => C.asphalt };
    final ink = off ? C.muted : switch (kind) { Kind.danger => C.stop, Kind.dark => C.surface, _ => C.ink };
    return Pressy(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(16), border: kind == Kind.secondary && !off ? Border.all(color: C.line, width: 1.5) : null),
        child: Flex(direction: stacked ? Axis.vertical : Axis.horizontal, mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, spacing: stacked ? 4 : 8, children: [
          if (icon != null) Icon(icon, size: 20, color: ink),
          Flexible(child: Text(label, textAlign: TextAlign.center, style: T.strong.copyWith(color: ink))),
        ]),
      ),
    );
  }
}

class Choice extends StatelessWidget {
  const Choice(this.label, {super.key, required this.selected, required this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        child: Pressy(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            decoration: BoxDecoration(color: selected ? C.asphalt : C.surface, borderRadius: BorderRadius.circular(999), border: Border.all(color: selected ? C.asphalt : C.line, width: 1.5)),
            child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
              if (icon != null) Icon(icon, size: 16, color: selected ? C.amber : C.ink),
              Flexible(child: Text(label, style: T.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? C.surface : C.ink))),
            ]),
          ),
        ),
      );
}

class Field extends StatelessWidget {
  const Field(this.label, {super.key, required this.controller, this.hint, this.keyboard, this.lines = 1, this.onChanged, this.onSubmitted, this.action});
  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboard;
  final int lines;
  final ValueChanged<String>? onChanged, onSubmitted;
  final TextInputAction? action;
  @override
  Widget build(BuildContext context) => Gap(gap: 6, children: [
        Text(label, style: T.muted.copyWith(fontWeight: FontWeight.w600)),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          minLines: lines,
          maxLines: lines,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textInputAction: action,
          style: T.body.copyWith(fontSize: 16),
          decoration: InputDecoration(hintText: hint),
        ),
      ]);
}

class Empty extends StatelessWidget {
  const Empty(this.icon, this.title, this.hint, {super.key});
  final IconData icon;
  final String title, hint;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(spacing: 8, children: [
          IconTile(icon, size: 72, tint: C.surface, color: C.faint),
          Text(title, style: T.heading, textAlign: TextAlign.center),
          Text(hint, style: T.muted, textAlign: TextAlign.center),
        ]),
      );
}

/// Label on the left, value on the right.
class Line extends StatelessWidget {
  const Line(this.label, this.value, {super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
        Text(label, style: T.muted),
        Expanded(child: Text(value, style: T.body, textAlign: TextAlign.end)),
      ]);
}

ThemeData appTheme() {
  OutlineInputBorder border(Color c) => OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: 1.5));
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Barlow',
    colorScheme: ColorScheme.fromSeed(seedColor: C.amber, primary: C.asphalt, surface: C.surface),
    scaffoldBackgroundColor: C.ground,
    appBarTheme: AppBarTheme(
      backgroundColor: C.asphalt,
      foregroundColor: C.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: T.heading.copyWith(color: C.surface, fontSize: 23),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    inputDecorationTheme: InputDecorationThemeData(filled: true, fillColor: C.surface, hintStyle: T.body.copyWith(color: C.faint, fontSize: 16), contentPadding: const EdgeInsets.all(15), enabledBorder: border(C.line), focusedBorder: border(C.asphalt)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.surface,
      indicatorColor: C.amber,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(T.muted.copyWith(fontWeight: FontWeight.w600, fontSize: 12, color: C.ink)),
    ),
  );
}
