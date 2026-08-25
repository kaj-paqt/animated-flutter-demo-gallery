import 'package:flutter/material.dart';

/// Central animation constants for the app.
///
/// All durations and curves live here so every animated widget stays in sync.
/// When you want to adjust the overall feel, change these values once and every
/// animation that references them will update automatically.
abstract final class AppAnimations {
  // ── Curves ────────────────────────────────────────────────────────────────

  /// Standard ease-out for most entry / expansion animations.
  static const Curve standard = Curves.easeOutCubic;

  /// Ease-in used for exit / reverse animations.
  static const Curve reverse = Curves.easeInCubic;

  /// Symmetric ease used for toggle animations (search expand/collapse).
  static const Curve symmetric = Curves.easeInOutCubic;

  // ── Durations ─────────────────────────────────────────────────────────────

  /// Very quick feedback: press states, micro-interactions (120 ms).
  static const Duration micro = Duration(milliseconds: 120);

  /// Quick UI response: indicator fills, small badge changes (180 ms).
  static const Duration fast = Duration(milliseconds: 180);

  /// Default single-element transition: cards, buttons, toggles (320 ms).
  static const Duration normal = Duration(milliseconds: 320);

  /// Slightly longer reveals: article header entry, section fade-in (480 ms).
  static const Duration medium = Duration(milliseconds: 480);

  /// Full-page entrance or search bar expand (680 ms).
  static const Duration slow = Duration(milliseconds: 680);

  /// Search bar collapse / reverse (560 ms).
  static const Duration slowReverse = Duration(milliseconds: 560);

  /// Page-level push transition (520 ms).
  static const Duration pageForward = Duration(milliseconds: 520);

  /// Page-level pop transition (380 ms).
  static const Duration pageReverse = Duration(milliseconds: 380);

  // ── Home page topic stagger ───────────────────────────────────────────────

  /// Base duration for the first topic tile (before any stagger offset).
  static const Duration staggerBase = Duration(milliseconds: 480);

  /// Extra delay added per item index, creating the cascading stagger.
  static const Duration staggerStep = Duration(milliseconds: 110);

  /// Horizontal slide distance (px) for topic tile entry animation.
  static const double staggerSlide = 40.0;

  // ── Article detail ────────────────────────────────────────────────────────

  /// Duration for the article content fade-in / slide-up.
  static const Duration articleEntry = Duration(milliseconds: 480);

  /// Vertical slide distance (px) for article content entry.
  static const double articleSlide = 24.0;

  /// Base duration for the first article detail stagger item.
  static const Duration articleStaggerBase = Duration(milliseconds: 220);

  /// Extra delay per article detail stagger index.
  static const Duration articleStaggerStep = Duration(milliseconds: 55);

  /// Horizontal slide distance (px) for article detail stagger items.
  static const double articleStaggerSlide = 28.0;

  // ── Scroll completion gauge ───────────────────────────────────────────────

  /// Track fill update speed.
  static const Duration gaugeTrack = Duration(milliseconds: 120);

  /// Bulb state change speed.
  static const Duration gaugeBulb = Duration(milliseconds: 220);

  /// Icon swap inside the bulb.
  static const Duration gaugeIcon = Duration(milliseconds: 180);

  // ── Tab switcher ──────────────────────────────────────────────────────────

  /// Duration for AnimatedSwitcher wrapping the active page body.
  static const Duration tabSwitch = Duration(milliseconds: 420);

  // ── Bottom nav indicator & items ──────────────────────────────────────────

  /// Duration for the sliding pill indicator.
  static const Duration navIndicator = Duration(milliseconds: 320);

  /// Press-scale feedback on a nav item button.
  static const Duration navPress = Duration(milliseconds: 130);

  /// Label width reveal when a nav item becomes selected.
  static const Duration navLabelReveal = Duration(milliseconds: 220);

  // ── Category expansion tile ───────────────────────────────────────────────

  /// Chevron rotation when a category expands or collapses.
  static const Duration expansionArrow = Duration(milliseconds: 260);

  /// Cross-fade duration for the expanding article list inside a category.
  static const Duration expansionCrossFade = Duration(milliseconds: 280);

  /// Base duration for the first inner article row stagger.
  static const Duration subStaggerBase = Duration(milliseconds: 260);

  /// Extra delay per inner article row index.
  static const Duration subStaggerStep = Duration(milliseconds: 80);

  /// Horizontal slide (px) for inner article row entry.
  static const double subStaggerSlide = 24.0;

  /// Press-state color change on an article menu row.
  static const Duration articleRowPress = Duration(milliseconds: 180);

  // ── Article result card ───────────────────────────────────────────────────

  /// Base duration for the first article result card entry.
  static const Duration cardStaggerBase = Duration(milliseconds: 280);

  /// Extra delay per article result card index.
  static const Duration cardStaggerStep = Duration(milliseconds: 70);

  /// Vertical slide (px) for article result card entry.
  static const double cardStaggerSlide = 18.0;

  /// Hover scale animation on an article result card.
  static const Duration cardHover = Duration(milliseconds: 180);

  // ── Settings page ─────────────────────────────────────────────────────────

  /// Stagger entry for settings rows.
  static const Duration settingsRowEntry = Duration(milliseconds: 360);

  /// Toggle / switch animation on a settings row.
  static const Duration settingsToggle = Duration(milliseconds: 220);
}
