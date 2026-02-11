# iOS WidgetKit – Prayer Times Widget

This document outlines the steps to add the "Glassy Prayer Times" widget on iOS
using WidgetKit (Swift).  The Flutter side (`HomeWidgetService`) already renders
the image and stores it under the key `prayer_widget_image`; you only need to
read the file path from `UserDefaults` in Swift.

## 1. Add a Widget Extension target

In Xcode:
  **File → New → Target → Widget Extension**

Name it `PrayerTimesWidget`, check **Include Configuration Intent** if you want
configurable options, then press Finish.

## 2. App Group

Both the main app and the widget extension must share the same App Group:

```
group.com.sofian.furqaaan
```

Add it under **Signing & Capabilities → App Groups** for **both targets**.

## 3. TimelineProvider & SwiftUI View

```swift
import WidgetKit
import SwiftUI

struct PrayerEntry: TimelineEntry {
    let date: Date
    let imagePath: String
}

struct PrayerTimesProvider: TimelineProvider {
    let userDefaults = UserDefaults(suiteName: "group.com.sofian.furqaaan")

    func placeholder(in context: Context) -> PrayerEntry {
        PrayerEntry(date: Date(), imagePath: "")
    }

    func getSnapshot(in context: Context,
                     completion: @escaping (PrayerEntry) -> Void) {
        let path = userDefaults?.string(forKey: "prayer_widget_image") ?? ""
        completion(PrayerEntry(date: Date(), imagePath: path))
    }

    func getTimeline(in context: Context,
                     completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let path = userDefaults?.string(forKey: "prayer_widget_image") ?? ""
        let entry = PrayerEntry(date: Date(), imagePath: path)
        // Refresh every 30 minutes
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct PrayerTimesWidgetEntryView: View {
    var entry: PrayerEntry

    var body: some View {
        if let uiImage = UIImage(contentsOfFile: entry.imagePath) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            Text("Open FurQan to load prayer times")
                .font(.caption)
                .multilineTextAlignment(.center)
        }
    }
}

@main
struct PrayerTimesWidget: Widget {
    let kind: String = "PrayerTimesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: PrayerTimesProvider()
        ) { entry in
            PrayerTimesWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Prayer Times")
        .description("Glassy prayer times at a glance")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
```

## 4. Info.plist / Build Settings

* No additional `Info.plist` changes are needed for basic rendering.
* Set Deployment Target ≥ iOS 14.

## 5. home_widget iOS init (already done)

In `AppDelegate.swift` or the Runner target no change is required — the
`home_widget` package auto-registers the method channel on iOS.
