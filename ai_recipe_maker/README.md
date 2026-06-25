# AI Recipe Maker

A Flutter app that generates AI-powered recipes from ingredients.

## Getting Started

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0

### Install & Run
```bash
flutter pub get
flutter run
```

## Architecture

Clean Architecture with three layers:

```
domain/       → Entities, repository contracts, use cases (pure Dart)
data/         → Models, repository implementations, mock datasource
presentation/ → Screens, widgets, Riverpod providers
core/         → Theme, router, constants, utilities
```

## Tech Stack

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `go_router` | Navigation |
| `google_fonts` | Inter font |
| `cached_network_image` | Efficient image loading |
| `image_picker` | Camera / gallery access |

## Screens

1. **Home** — Welcome screen with search, input methods, recent recipes, categories
2. **Enter Ingredients** — Add/remove ingredients, suggested chips, voice input card
3. **Upload Ingredients** — Camera/gallery image, auto-detected ingredients
4. **Recipe Detail** — Full recipe with stats, ingredients grid, step-by-step instructions

## Color Palette

| Token | Hex | Use |
|---|---|---|
| primaryGreen | `#2D6A4F` | Buttons, active states |
| lightGreen | `#52B788` | Accents |
| accentGreen | `#40916C` | Secondary green |
| backgroundLightGreen | `#D8F3DC` | Chip backgrounds |
| orange | `#F4845F` | Chicken category |
| pinkRed | `#E07B7B` | Healthy category |

## Swapping Mock Data for Real API

Replace `RecipeRemoteDatasourceMock` with a real HTTP implementation in
`lib/data/datasources/recipe_remote_datasource.dart`. The repository and
domain layers remain unchanged.
