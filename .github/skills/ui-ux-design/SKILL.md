---
name: ui-ux-design
description: Design, review or improve the user interface and user experience of the AmbientCar Flutter app, including accessibility, visual consistency and interaction flows.
---

# UI/UX design workflow

1. Establish the user's goal, the target screen and constraints before proposing
   a design. Inspect the relevant screens, shared widgets, theme and existing
   behavior. For an ambiguous redesign, clarify scope before changing it.
2. Map the primary task and its connection, loading, empty, error and disabled
   states. Prefer clear Polish labels, a visible hierarchy and concise feedback.
   Preserve existing behavior unless a change is requested.
3. Use `AmbientCarTheme` and existing components as the starting point. Keep the
   dark, gold-accented visual identity consistent while improving readability,
   spacing and responsive layouts. Adapt to narrow screens, large text and
   platform insets without clipping or horizontal overflow.
4. Design for accessibility: aim for at least 4.5:1 contrast for normal text
   and 3:1 for large text, and 48 by 48 logical pixels for touch targets.
   Provide meaningful semantics and labels, do not rely on color alone, and
   support screen readers, focus and reduced motion where applicable.
5. Make BLE state and experimental behavior honest: distinguish local UI state
   and previews from confirmed device state. Keep destructive actions explicit
   and require confirmation where appropriate. Do not design interactions that
   encourage operating the app while driving; physical tests are done parked.
6. Describe the proposed screen hierarchy, interactions and important states
   when the task is design-only. For implementation, use `flutter-workflow`,
   add focused widget tests for changed behavior and check layouts and semantics
   at relevant screen sizes and text scales. Visually inspect the UI when a
   suitable preview or device is available; report what could not be verified.
