# Localization Guide for FurQan

## Overview

This app uses `easy_localization` for a clean, scalable localization system. All user-facing strings are stored in JSON files and accessed via `tr()`.

## File Structure

```
assets/translations/
├── en.json          # English translations
└── ar.json          # Arabic translations
```

## Key Naming Convention

Keys use feature-based namespaces with dot-separated hierarchy:

### Namespace Structure

- `app_*` - App-wide strings (name, subtitle)
- `common_*` - Reusable strings (buttons, actions)
- `home_*` - Home feature strings
- `navigation_*` - Bottom nav and routing
- `quran_*` - Quran reading feature
- `prayer_*` - Prayer times feature
- `challenges_*` - Daily challenges
- `adhkar_*` - Adhkar feature
- `duaas_*` - Duaas feature
- `settings_*` - Settings screens
- `auth_*` - Authentication
- `errors_*` - Error messages
- `success_*` - Success messages

### Key Examples

```json
{
  "home_greeting_with_name": "Assalamu Alaikum, {name}",
  "home_days": "{count} Days",
  "home_challenge_progress_format": "{current} / {target}"
}
```

## Usage in Dart

### Basic Translation

```dart
import 'package:easy_localization/easy_localization.dart';

Text('home_greeting'.tr())
```

### With Arguments (Positional)

```dart
Text('home_greeting_with_name'.tr(args: ['Ahmed']))
// Output: "Assalamu Alaikum, Ahmed"
```

### With Named Arguments

```dart
Text('home_challenge_progress_format'.tr(namedArgs: {
  'current': '3',
  'target': '5',
}))
// Output: "3 / 5"
```

## Rules (IMPORTANT)

### ❌ DON'T

```dart
// Don't use language conditionals
final isArabic = context.locale.languageCode == 'ar';
Text(isArabic ? 'السلام عليكم' : 'Hello')

// Don't hardcode strings
Text("Today's Challenges")
```

### ✅ DO

```dart
// Always use tr()
Text('home_greeting'.tr())
Text('home_todays_challenges'.tr())

// Use arguments for dynamic values
Text('home_days'.tr(args: [streak.toString()]))
```

## Adding New Translations

1. Add the key to both `en.json` and `ar.json`:

```json
// en.json
"feature_new_string": "New String"

// ar.json
"feature_new_string": "نص جديد"
```

2. Use in code:

```dart
Text('feature_new_string'.tr())
```

## Number Localization

For Arabic numerals, use the translated format strings:

```json
// ar.json
"home_challenge_add_one": "أضف ١"  // Uses Arabic numeral
```

## RTL Considerations

- `easy_localization` handles RTL automatically based on locale
- Avoid hardcoded `TextDirection`
- Use `CrossAxisAlignment.start` instead of `left`
- Let the framework handle mirroring

## Pluralization

For plural forms, use ICU format:

```json
"items_count": "{count, plural, zero{No items} one{1 item} other{{count} items}}"
```

## Extending for New Features

When adding a new feature:

1. Choose a namespace: `newfeature_*`
2. Add all strings to both JSON files
3. Group related strings together
4. Use clear, descriptive keys
5. Test both languages

## Testing

To test localization:

```dart
// Switch locale programmatically
context.setLocale(Locale('ar'));

// Or
context.setLocale(Locale('en'));
```

## Common Mistakes to Avoid

1. **DON'T** use `isArabic` checks for text
2. **DON'T** concatenate translated strings
3. **DON'T** use `Navigator.pop()` before translation loads
4. **DO** test all screens in both languages
5. **DO** use placeholders instead of string interpolation
