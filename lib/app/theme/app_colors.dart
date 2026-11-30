import 'package:flutter/material.dart';

/// The Campus Update palette.
///
/// Four foundational colours from the design system: Indigo carries the brand,
/// Graphite handles text and structure, Alert Red is reserved for actions and
/// alerts, Emerald confirms success.
abstract final class AppColors {
  // Core palette.
  static const indigo = Color(0xFF4F46E5); // primary, brand
  static const graphite = Color(0xFF111214); // text, structure
  static const alertRed = Color(0xFFDC2626); // actions, alerts
  static const emerald = Color(0xFF047857); // success, confirmed

  /// Drives the generated [ColorScheme].
  static const seed = indigo;

  /// Lightest step of the indigo ramp, used as the splash ground.
  /// Estimated from the design until the ramp hex values arrive.
  static const indigoSurface = Color(0xFFEDE9FE);

  /// The two stops of the primary button's gradient, sampled from the
  /// onboarding design: a bright violet falling to a deep indigo.
  static const indigoBright = Color(0xFF5A15E6);
  static const indigoDeep = Color(0xFF2B0F6D);

  /// The pale ring drawn around the primary button, sitting outside the
  /// gradient. Measured off the design: it lifts the button off a photograph
  /// without resorting to a shadow.
  static const buttonRing = Color(0xFFDED7FD);

  /// The primary button gradient. Runs top to bottom — measured off the
  /// design rather than guessed, so the button reads as lit from above.
  static const buttonGradient = LinearGradient(
    colors: [indigoBright, indigoDeep],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Solid grey button fill sampled from the settings design (#818181).
  static const buttonGrey = Color(0xFF818181);

  // Forms. The panel groups a form's fields and is what makes white fields
  // legible — on the page's own white they would disappear, which is also why
  // the fields carry a hairline border. All measured off the design.
  static const formPanel = Color(0xFFEFECFE);
  static const fieldBorder = Color(0xFFE2E2E2);
  static const fieldLabel = Color(0xFF555555);

  /// Placeholder text. Sampled rather than specified, so worth confirming:
  /// small grey text antialiases lighter than its true value.
  static const fieldHint = Color(0xFFBDBDBD);

  /// The dots a password field shows in place of placeholder text, and the
  /// same grey an unticked checkbox is filled with.
  static const fieldHintDot = Color(0xFFD9D9D9);
  static const checkboxOff = fieldHintDot;

  /// The OTP box's resting border. Darker than a text field's, which the
  /// design draws at [fieldBorder].
  static const otpBorder = Color(0xFF8C8C8C);

  /// The OTP field's borders when a code is judged. Taken from the palette
  /// rather than the design — the correct and wrong frames were not to hand
  /// when this was built, so confirm both against Figma.
  static const otpCorrect = emerald;
  static const otpWrong = alertRed;

  /// A chosen option's ground — the institution row, the student or staff
  /// card. Flat, not the button's gradient. Sampled off the design.
  static const optionSelected = Color(0xFF5D15ED);

  /// An unchosen one, the same lavender the form panel uses.
  static const optionRest = formPanel;

  /// Muted text under a screen title.
  static const textMuted = Color(0xFF8C8994);

  /// The dark pill a social sign-in button is drawn with, top to bottom.
  static const socialGradient = LinearGradient(
    colors: [Color(0xFF383838), Color(0xFF222222)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Tappable text inside a sentence. Sampled off the design and more
  /// saturated than [indigo]; confirm against the indigo ramp when it lands.
  static const link = Color(0xFF652FEF);

  // Announcement priority. The PRD requires these to be distinguishable
  // without relying on colour, so UrgencyBadge pairs each with an icon and a
  // word — see urgency_badge.dart.
  //
  // The palette has no amber, so Important currently borrows Indigo. Worth
  // confirming with design: a warning colour would read better, and Urgent
  // sharing Alert Red with system errors is a deliberate overlap.
  static const urgencyUrgent = alertRed;
  static const urgencyImportant = indigo;
  static const urgencyNormal = Color(0xFF6B7280); // graphite ramp, mid

  // Trust indicators on every content item.
  //
  // Also constrained by a four-colour palette: Sponsored and Promoted Event
  // both fall back to graphite tones, which makes paid content quieter than
  // official content. That reads correctly, but design should confirm it.
  static const sourceOfficial = emerald;
  static const sourceCampusUpdate = indigo;
  static const sourceSponsored = Color(0xFF6B7280);
  static const sourcePromotedEvent = Color(0xFF374151);

  // Feed tones carried over from the home screen implementation.
  //
  // These are Tailwind defaults rather than brand values, kept verbatim so the
  // extraction into shared widgets changed nothing on screen. Design should
  // confirm them against the palette: [feedTitle] is a hair off [graphite]
  // (#111214) and [feedLink] is a deeper indigo than [indigo] (#4F46E5).
  static const feedTitle = Color(0xFF111827);
  static const feedLink = Color(0xFF3730A3);

  /// The category pill on an article — solid, white label. Sampled off the
  /// news detail design; the same purple as [optionSelected].
  static const categoryPill = optionSelected;

  /// An article's body text: black at 70%, from the Figma inspector.
  static const articleBody = Color(0xB3000000);

  // Neutral ramp — Tailwind's gray scale, which the profile screens were built
  // on. Named here so screens stop repeating hex values; design should map
  // them onto the brand palette.
  static const neutral50 = Color(0xFFF9FAFB);
  static const neutral100 = Color(0xFFF3F4F6);
  static const neutral200 = Color(0xFFE5E7EB);
  static const neutral300 = Color(0xFFD1D5DB);
  static const neutral400 = Color(0xFF9CA3AF);
  static const neutral500 = Color(0xFF6B7280);
  static const neutral600 = Color(0xFF4B5563);
  static const neutral700 = Color(0xFF374151);
  static const neutral800 = Color(0xFF1F2937);
  static const neutral900 = Color(0xFF111827);

  /// Near-blacks used for the profile name and the avatar's edit badge.
  static const charcoal = Color(0xFF2C2D2F);
  static const nearBlack = Color(0xFF1E1E1E);

  /// A switch's track when on, in Preferences and Settings.
  static const switchTrack = Color(0xFF5B52E0);

  // Success and danger shades for status text, badges and the sign-out and
  // logout prompts.
  static const success = Color(0xFF16A34A);
  static const successStrong = Color(0xFF059669);
  static const successSurface = Color(0xFFF0FDF4);
  static const dangerBright = Color(0xFFEF4444);
  static const dangerSurface = Color(0xFFFFF1F2);
  static const dangerBorder = Color(0xFFFFC7C7);

  /// A card's soft drop shadow, black at 2%.
  static const cardShadow = Color(0x06000000);

  /// Touch feedback on support options: indigo #4338CA at 5% and 2%.
  static const indigoSplash = Color(0x0D4338CA);
  static const indigoHighlight = Color(0x054338CA);

  /// Loading placeholders: the resting block and the light that sweeps
  /// across it.
  static const skeletonBase = Color(0xFFEEEFF2);
  static const skeletonHighlight = Color(0xFFF8F8FA);

  /// The live/breaking marker on the home feed.
  ///
  /// Measured off the home design export as #ED0000 — brighter and more
  /// saturated than [alertRed], which stays reserved for errors and
  /// destructive actions so the two do not blur together.
  static const liveBadge = Color(0xFFED0000);
}

/// Archivo is the sole typeface: Regular 400 for body and labels, Medium 500
/// for headings, buttons and active navigation. No bold, no italic.
///
/// Until the .ttf files are added to assets/fonts/ and the fonts block in
/// pubspec.yaml is uncommented, Flutter falls back to the platform default.
abstract final class AppFonts {
  static const family = 'Archivo';
  static const regular = FontWeight.w400;
  static const medium = FontWeight.w500;
}
