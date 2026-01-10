import WidgetKit
import SwiftUI

struct FurqanEntry: TimelineEntry {
    let date: Date
    let nextPrayerName: String
    let nextPrayerTime: String
    let dailyProgress: Double
    let dhikrCount: Int
    let streakDays: Int
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> FurqanEntry {
        FurqanEntry(date: Date(), nextPrayerName: "Asr", nextPrayerTime: "15:45", dailyProgress: 0.65, dhikrCount: 120, streakDays: 7)
    }

    func getSnapshot(in context: Context, completion: @escaping (FurqanEntry) -> ()) {
        let entry = readData()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let entry = readData()
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }
    
    private func readData() -> FurqanEntry {
        let userDefaults = UserDefaults(suiteName: "group.com.furqan.app") // Must match WidgetSyncService
        return FurqanEntry(
            date: Date(),
            nextPrayerName: userDefaults?.string(forKey: "next_prayer_name") ?? "---",
            nextPrayerTime: userDefaults?.string(forKey: "next_prayer_time") ?? "--:--",
            dailyProgress: userDefaults?.double(forKey: "daily_progress") ?? 0.0,
            dhikrCount: userDefaults?.integer(forKey: "dhikr_count") ?? 0,
            streakDays: userDefaults?.integer(forKey: "streak_days") ?? 0
        )
    }
}

struct FurqanWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Next Prayer")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                    Text(entry.nextPrayerName)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(entry.nextPrayerTime)
                        .font(.subheadline)
                        .foregroundColor(Color(hex: "10B981"))
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("\(entry.streakDays)")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Day Streak")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            Divider().background(Color.white.opacity(0.2))
            
            HStack {
                VStack(alignment: .leading) {
                    Text("\(Int(entry.dailyProgress * 100))%")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.white)
                    Text("Daily Progress")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("\(entry.dhikrCount)")
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(.white)
                    Text("Dhikr Count")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .padding()
        .background(Color(hex: "0F172A"))
    }
}

@main
struct FurqanWidget: Widget {
    let kind: String = "FurqanWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            FurqanWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Furqan Progress")
        .description("Track your prayers and daily goals.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
