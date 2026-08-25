---
description: "Use when working on this Flutter hospital onboarding mockup app, especially UI, animation, navigation, content structure, the Home page, floating search, information sections, and settings."
applyTo: "**"
---

# Project Mindset

This project is a Flutter mockup application built to show what Flutter can do. Treat it as a visual-first showcase: every screen should feel polished, expressive, smooth, and intentionally animated. The app is not only a functional hospital onboarding guide; it is also a demonstration piece for Flutter's animation, layout, interaction, and theming capabilities.

Prioritize user experience, motion quality, and visual clarity over raw feature volume. The app should feel simple to understand, delightful to explore, and impressive to watch.

When writing code, and when done writing code, don't check git status and don't run `flutter analyze` after code changes. Skip the `flutter analyze` command every time unless an error has occurred, something with the code is not working, or the user explicitly asks for analysis.

# Product Concept

The application helps users find hospital onboarding guidance for their current role, experience level, and immediate goal. It should support everyone from first-day interns to experienced clinical learners who need quick reference material.

The core promise is: help the user understand where to start, who to ask, what to bring, how to navigate the ward, and how to build safe clinical habits during an internship or placement.

The app should cover topics such as:

- Preparing for a first hospital shift.
- Understanding ward routines, handovers, and team roles.
- Knowing what to bring, wear, and keep in a clinical bag.
- Learning communication basics for patients, nurses, doctors, and supervisors.
- Finding guidance based on department, task, confidence level, and urgency.
- Moving from beginner orientation toward more confident, safe, and independent clinical work.

# App Structure

The app should use a bottom navigation menu with two primary destinations:

- Home
- Settings

The bottom navigation should be a central visual element. It should feel responsive, animated, and high quality. Transitions between tabs should be smooth and should communicate movement without feeling distracting.

# Home Page

The Home page is the main entry point and the structured knowledge base behind the app. It is effectively a large nested menu of hospital onboarding questions, topics, and practical steps.

This page should organize the full hospital onboarding journey, from first-shift preparation to practical ward confidence. It should help users browse even when they do not know what to search for.

The Home page owns the floating search button. The search starts as a rounded icon-only floating button and expands into an input when activated. Search does not have its own page and should not show a separate search results container. Instead, typing into the floating search input filters the Home page information sections directly, showing only categories and articles that match the query.

The information structure should include broad categories such as:

- Getting started
- What to bring and wear
- Hospital layout and ward routines
- People and roles
- Handover and communication
- Patient interaction basics
- Documentation and notes
- Common first-day tasks
- Safety, hygiene, and infection control
- Escalation and asking for help
- Department-specific tips
- Troubleshooting common internship moments

When designing or implementing this page:

- Use nested, expandable, or drill-down navigation patterns where appropriate.
- Animate category expansion, page transitions, list entry, article opening, and section reveal.
- Animate the floating search button, search input expansion, typing feedback, filtered section appearance, empty states, and transitions to selected articles.
- Make complex information feel approachable through hierarchy, spacing, icons, imagery, and smooth movement.
- Keep search integrated with the Home page content so it feels like filtering the guide, not navigating to a separate feature.

# Settings Page

The Settings page should remain simple and focused. It exists for app preferences rather than deep product functionality.

Expected settings include:

- Light mode and dark mode.
- Data sharing or server communication preferences.
- Other small display, motion, or privacy preferences if useful for the mockup.

When designing or implementing this page:

- Keep it clean and easy to scan.
- Use animated toggles, switches, and preference rows.
- Make theme switching feel polished, with smooth color transitions where practical.
- Do not let settings compete with the Home experience.

# Visual And Motion Direction

This app should be animation heavy, but animations must remain smooth, purposeful, and tasteful. Animate anything that naturally benefits from motion: menus, buttons, text, images, cards, lists, page transitions, search results, tab changes, theme changes, and article reveals.

Use motion to communicate state, focus, hierarchy, and navigation. Avoid motion that feels random, noisy, or slow.

Prefer Flutter-native animation techniques and established Flutter patterns, such as:

- `AnimatedContainer`
- `AnimatedOpacity`
- `AnimatedSwitcher`
- `AnimatedAlign`
- `Hero`
- `PageRouteBuilder`
- `TweenAnimationBuilder`
- `AnimationController` where more control is needed
- Implicit animations for simple state changes
- Explicit animations for page-level or coordinated effects

Animation expectations:

- Interactions should respond immediately.
- Page transitions should feel fluid.
- Lists and cards should enter gracefully.
- Buttons and navigation items should provide animated press, hover, selected, and focus states when relevant.
- Images should animate in ways that support the content, such as subtle reveal, parallax, hero transition, or scale.
- Text can animate for emphasis, but readability must always win.

# Design Principles

Design the app as a premium, modern, hospital-focused onboarding tool rather than a plain CRUD demo.

Use a visual language that supports hospital onboarding: clean clinical spaces, soft healthcare color accents, subtle document and equipment motifs, calm wayfinding cues, and well-composed educational imagery. Visual assets should reinforce orientation, confidence, care, and practical clinical learning.

The UI should feel:

- Smooth
- Calm
- High quality
- Informative
- Beginner friendly
- Visually rich
- Easy to navigate

Avoid making the app feel like a static documentation site. The content may be educational, but the experience should feel interactive and alive.

# Flutter Implementation Guidance

When generating or changing code:

- Prefer clean, maintainable Flutter widgets with focused responsibilities.
- Keep reusable visual pieces as separate widgets when they are repeated or complex.
- Use clear widget names that describe product intent.
- Preserve smooth performance by avoiding unnecessary rebuilds and overly heavy animation work.
- Use const constructors where appropriate.
- Keep animation durations and curves consistent across the app.
- Prefer semantic structure and accessible controls even in a visual mockup.
- Make layouts responsive enough to work on common phone sizes and web preview sizes.
- Ensure text does not overflow, overlap, or become unreadable on smaller screens.

# Content Tone

The content should be helpful, clear, and encouraging. Assume the user may be a beginner who does not know where to start.

Use direct, friendly language. Explain hospital onboarding concepts without sounding academic or intimidating. When advanced concepts appear, give users enough context to understand why they matter.

Correct spelling and wording in user-facing text. For example, use "finding", "describes", "acquiring", "clinical", and "pertaining" in generated UI copy and documentation.

# Mockup Priorities

Because this is a mockup, prioritize a convincing end-to-end experience over production backend complexity.

It is acceptable to use local mock data for articles, search results, categories, checklists, settings, and user preferences unless the task specifically asks for a real backend.

Mock data should still feel realistic. Prefer detailed, plausible hospital onboarding topics and article titles over placeholder text.

When there is a tradeoff, choose the option that better demonstrates Flutter's visual and interactive strengths while keeping the application understandable.