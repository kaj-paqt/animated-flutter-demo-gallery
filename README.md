# Animated Flutter Demo Gallery

A polished Flutter mockup gallery showcasing animated, app-like experiences across several domains:

- **Hospital guide**: searchable educational content with animated category filtering and article detail transitions.
- **Climate controller**: an expressive thermostat interface with responsive controls and motion-rich feedback.
- **Finance dashboard**: animated financial insights, charts, allocation rings, and swipeable dashboard panels.
- **Settings**: theme, motion, and sharing preferences wired into the gallery shell.

The project is intended as a visual-first Flutter portfolio piece. It focuses on interaction design, motion, responsive layout, and clean widget structure rather than backend integration.

## Getting Started

Install Flutter, then run:

```sh
flutter pub get
flutter run
```

To run the available checks:

```sh
flutter test
```

## Project Structure

- `lib/app.dart` wires the app theme, scroll behavior, and gallery shell.
- `lib/shell/` contains the animated bottom navigation and shared gallery scaffold.
- `lib/shared/` contains reusable theme, animation, motion, and layout helpers.
- `lib/demos/` contains the standalone demo experiences.

## Notes

This is a mockup app with local sample data. It is designed to be easy to inspect, run, and extend without requiring external services.
