# Fix: Tips Widget Overflow in Landscape Mode

## Problem
In landscape mode, the vertical space for the `Tips` widget is very limited in `DailyChallengesScreen`. This caused a `RenderFlex overflowed` exception because the content (Title + Text) was taller than the available height.

## Solution
Wrapped the content of the `Tips` widget in a `SingleChildScrollView`.
This allows the text to scroll if it exceeds the container height, preventing the layout crash.

## Files Modified
- `lib/features/home/presentation/widgets/tips.dart`
