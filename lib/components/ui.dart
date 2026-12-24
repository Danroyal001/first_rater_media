// First Rater Media's look: a newspaper. Newsprint and black ink by day, a
// night edition by night, one red for the masthead and the links. Shared
// pieces every page uses.
import 'package:material_ui/material_ui.dart';

import '../dartvel_client/dartvel_client.dart';

const String displayFont = 'InstrumentSerif';
const String textFont = 'WorkSans';

class Palette {
  const Palette._(this.dark);

  factory Palette.of(BuildContext context) => Palette._(Theme.of(context).brightness == Brightness.dark);

  final bool dark;

  Color get page => dark ? const Color(0xFF151412) : const Color(0xFFFAF7F2);
  Color get surface => dark ? const Color(0xFF1F1D1A) : const Color(0xFFFFFFFF);
  Color get ink => dark ? const Color(0xFFF3EFE8) : const Color(0xFF181715);
  Color get muted => dark ? const Color(0xFFB9B1A6) : const Color(0xFF57524B);
  Color get rule => dark ? const Color(0xFF3A3632) : const Color(0xFFDDD6CB);

  /// The masthead's red: links, the chosen section, the one main button.
  Color get accent => dark ? const Color(0xFFFF8F84) : const Color(0xFFB3261E);
  Color get onAccent => dark ? const Color(0xFF2B0B08) : const Color(0xFFFFFFFF);
  Color get accentSoft => dark ? const Color(0xFF3A1F1C) : const Color(0xFFF8E7E4);
  Color get success => dark ? const Color(0xFF8FD6A4) : const Color(0xFF1E6B3A);
  Color get danger => dark ? const Color(0xFFFF9C8F) : const Color(0xFFB42318);
}

/// Spacing, from the design guide's one scale.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double x2 = 32;
  static const double x3 = 48;
  static const double x4 = 64;
}

/// The widest the reading column gets.
const double pageWidth = 1120;

ThemeData firstRaterTheme(Brightness brightness) {
  final Palette palette = Palette._(brightness == Brightness.dark);
  return ThemeData(
    brightness: brightness,
    fontFamily: textFont,
    scaffoldBackgroundColor: palette.page,
    colorScheme: ColorScheme.fromSeed(seedColor: palette.accent, brightness: brightness, primary: palette.accent, onPrimary: palette.onAccent, surface: palette.surface, error: palette.danger),
    textSelectionTheme: TextSelectionThemeData(selectionColor: palette.accent.withValues(alpha: 0.28), cursorColor: palette.accent),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: palette.muted)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: palette.muted)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: palette.accent, width: 2)),
    ),
  );
}

/// Whether the screen is phone-narrow.
bool isNarrow(BuildContext context) => MediaQuery.sizeOf(context).width < 600;

/// A page's width-bounded column with the design guide's margins.
@DVFunctionalWidget()
Widget _pageColumn(BuildContext context, {required List<Widget> children, double maxWidth = pageWidth}) => DVBox(
      DVBox.list(children, spacing: 0).maxWidth(maxWidth).paddingSymmetric(horizontal: isNarrow(context) ? Space.lg : Space.x2, vertical: Space.xl),
    ).centered();

/// The small capitals above a heading: a section's name, a page's kind.
@DVFunctionalWidget()
Widget _kicker(BuildContext context, {required String text, Color? color}) =>
    DVText(text.toUpperCase()).fontFamily(textFont).fontSize(13).fontWeight(.w700).letterSpacing(1.3).lineHeight(1.4).color(color ?? Palette.of(context).accent);

/// The page's one level-1 heading, with an optional line under it.
@DVFunctionalWidget()
Widget _pageTitle(BuildContext context, {required String title, String kicker = '', String lead = ''}) {
  final Palette palette = Palette.of(context);
  return DVBox.list(<Widget>[
    if (kicker.isNotEmpty) Kicker(text: kicker),
    DVText(title).semanticHeading(1).fontFamily(displayFont).fontSize(isNarrow(context) ? 36 : 52).lineHeight(1.08).color(palette.ink),
    if (lead.isNotEmpty) DVText(lead).maxWidth(680).fontFamily(textFont).fontSize(17).lineHeight(1.5).color(palette.muted),
  ], spacing: Space.sm).paddingOnly(bottom: Space.xl);
}

/// A heading inside a page.
@DVFunctionalWidget()
Widget _sectionTitle(BuildContext context, {required String title, int level = 2, double size = 26}) =>
    DVText(title).semanticHeading(level).fontFamily(displayFont).fontSize(size).lineHeight(1.15).color(Palette.of(context).ink).paddingOnly(top: level == 2 ? Space.x2 : 0, bottom: Space.md);

/// Running text in the text face.
@DVFunctionalWidget()
Widget _bodyText(BuildContext context, {required String text, double size = 16, bool muted = false, bool bold = false}) =>
    DVText(text).maxWidth(720).fontFamily(textFont).fontSize(size).lineHeight(1.5).fontWeight(bold ? .w700 : .w400).color(muted ? Palette.of(context).muted : Palette.of(context).ink);

/// The screen's one main action.
@DVFunctionalWidget()
Widget _primaryButton(BuildContext context, {required String label, required String tooltip, required VoidCallback onTap, bool busy = false}) {
  final Palette palette = Palette.of(context);
  return DVText(busy ? 'Working…' : label)
      .fontFamily(textFont)
      .fontSize(16)
      .fontWeight(.w700)
      .align(.center)
      .color(palette.onAccent)
      .backgroundColor(busy ? palette.muted : palette.accent)
      .rounded(6)
      .paddingSymmetric(horizontal: Space.xl, vertical: Space.md)
      .minimumTapTarget()
      .tooltip(tooltip)
      .onTap(busy ? () {} : onTap);
}

/// A quieter action next to the main one.
@DVFunctionalWidget()
Widget _quietButton(BuildContext context, {required String label, required String tooltip, required VoidCallback onTap, Color? color, bool outlined = true}) {
  final Palette palette = Palette.of(context);
  // onTap comes last in the chain: modifiers applied after it wrap the tap
  // region, and its button semantics then swallowed the text around it.
  return DVText(label)
      .fontFamily(textFont)
      .fontSize(15)
      .fontWeight(.w600)
      .color(color ?? palette.accent)
      .paddingSymmetric(horizontal: Space.lg, vertical: Space.md)
      .border(Border.all(color: outlined ? palette.rule : const Color(0x00000000)))
      .rounded(6)
      .minimumTapTarget()
      .tooltip(tooltip)
      .onTap(onTap);
}

/// A link to another page of the app.
@DVFunctionalWidget()
Widget _routeLink(BuildContext context, {required String label, required DVRouteTarget to, required String tooltip, double size = 15, bool muted = false}) => DVNavLink(
      to: to,
      preview: DVLinkPreview.none,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: DVText(label).fontFamily(textFont).fontSize(size).fontWeight(.w600).color(muted ? Palette.of(context).muted : Palette.of(context).accent).decoration(TextDecoration.underline).tooltip(tooltip),
    );

/// A link off the site, drawn as underlined text.
@DVFunctionalWidget()
Widget _outLink(BuildContext context, {required String label, required String url, required String tooltip, double size = 15, bool muted = false}) => DVNavLink.external(
      url,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: DVText(label)
          .fontFamily(textFont)
          .fontSize(size)
          .fontWeight(muted ? .w400 : .w600)
          .color(muted ? Palette.of(context).muted : Palette.of(context).accent)
          .decoration(TextDecoration.underline)
          .tooltip(tooltip),
    );

/// A labelled text field: the label is always visible, never only a placeholder.
@DVFunctionalWidget()
Widget _field(BuildContext context, {required String label, required String value, required ValueChanged<String> onChanged, String hint = '', VoidCallback? onSubmitted}) =>
    DVText(value).input(label: label, hint: hint.isEmpty ? null : hint, onChanged: onChanged, onSubmitted: onSubmitted).fontFamily(textFont).fontSize(16);

/// A message: what went wrong, or that it worked.
@DVFunctionalWidget()
Widget _notice(BuildContext context, {required String text, bool good = false}) {
  final Palette palette = Palette.of(context);
  return DVText(text).fontFamily(textFont).fontSize(15).fontWeight(.w600).lineHeight(1.45).color(good ? palette.success : palette.danger).paddingOnly(top: Space.md).semanticRole('status');
}

/// A short "loading" line while the server answers.
@DVFunctionalWidget()
Widget _loadingLine(BuildContext context, {String text = 'Loading the latest headlines…'}) =>
    DVText(text).fontFamily(textFont).fontSize(15).color(Palette.of(context).muted).paddingSymmetric(vertical: Space.lg).semanticRole('status');

/// What to tell the reader when a server call fails: the server's own words
/// for a refusal, a plain line for anything else.
String problemText(Object error) {
  if (error is DVBackendFunctionException && error.message.trim().isNotEmpty) return error.message;
  return 'That did not go through. Check your connection and try again.';
}

/// Runs [work] after the frame whenever [key] differs from the last one it
/// ran for: a page's data, loaded again when its section or search changes.
void loadFor(BuildContext context, DVSignal<String> loadedFor, String key, VoidCallback work) {
  if (loadedFor.read() == key) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted || loadedFor.read() == key) return;
    loadedFor.value = key;
    work();
  });
}

/// Where the framework serves one of its account pages (sign in, profile...).
DVRouteTarget accountRoute(DVAccountPage page) => dartvelAccountPages.firstWhere((DVAccountPageEntry entry) => entry.page == page).target;
