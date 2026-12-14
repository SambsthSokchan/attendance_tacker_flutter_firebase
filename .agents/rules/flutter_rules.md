---
description: Workspace rules for the Attendance Tracker student Flutter app enforcing feature-first architecture, shared core directories, and Material 3 design tokens.
---

# Attendance Tracker Flutter Rules

## Architecture & Directory Structure

- Use a **feature-first** folder layout under `lib/features/` with the following feature modules:
  - `lib/features/auth/`
  - `lib/features/home/`
  - `lib/features/attendance/`
  - `lib/features/calendar/`
  - `lib/features/stats/`
  - `lib/features/profile/`
- Keep each feature self-contained (e.g., `data/`, `domain/`, `presentation/` or `views/` & `view_models/` as needed).
- Place shared application theme, design tokens, and reusable UI components in:
  - `lib/core/theme/`
  - `lib/core/widgets/`
- Do not duplicate theme colors, text styles, or common widgets inside individual feature folders; import from `lib/core/theme/` and `lib/core/widgets/`.

## Design System & Material 3 Tokens

- **Material 3**: Always enable `useMaterial3: true` in `ThemeData`.
- **Color Palette**:
  - Clean white surfaces: `#FFFFFF`
  - Primary royal blue: `#1C5FE6`
  - Soft blue accents: `#E8F0FE`
  - Subtle input borders: `#E2E8F0`
- **Shapes & Radii**:
  - Use a `12px` (`BorderRadius.circular(12)`) border radius on buttons (`ElevatedButton`, `OutlinedButton`, etc.) and text fields (`InputDecorationTheme`).
- Use `Theme.of(context)` and `ColorScheme` / `TextTheme` tokens rather than hardcoding colors or styles inside widgets.
