import WidgetKit
import SwiftUI

private let groupId = "group.com.example.grit"

struct GritWidgetEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int
    let dateLabel: String
}

struct GritWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> GritWidgetEntry {
        GritWidgetEntry(date: Date(), completedCount: 3, totalCount: 5, dateLabel: "Mon, Apr 29")
    }

    func getSnapshot(in context: Context, completion: @escaping (GritWidgetEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GritWidgetEntry>) -> Void) {
        let entry = loadEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> GritWidgetEntry {
        let d = UserDefaults(suiteName: groupId)
        return GritWidgetEntry(
            date: Date(),
            completedCount: d?.integer(forKey: "completed_count") ?? 0,
            totalCount: d?.integer(forKey: "total_count") ?? 0,
            dateLabel: d?.string(forKey: "date_label") ?? "Today"
        )
    }
}

private let bgColor    = Color(red: 28/255,  green: 26/255,  blue: 23/255)
private let fgColor    = Color(red: 244/255, green: 241/255, blue: 236/255)
private let mutedColor = Color(red: 169/255, green: 165/255, blue: 160/255)
private let accentColor = Color(red: 16/255, green: 185/255, blue: 129/255)

struct GritWidgetView: View {
    let entry: GritWidgetEntry

    var progress: Double {
        guard entry.totalCount > 0 else { return 0 }
        return Double(entry.completedCount) / Double(entry.totalCount)
    }

    var body: some View {
        ZStack {
            bgColor
            VStack(alignment: .leading, spacing: 0) {
                Text(entry.dateLabel)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(mutedColor)

                Spacer().frame(height: 4)

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(entry.completedCount)")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(fgColor)
                    Text("/ \(entry.totalCount)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(mutedColor)
                }

                Text(entry.totalCount == 0 ? "No habits yet" : "habits today")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(mutedColor)

                Spacer()

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.12))
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(accentColor)
                            .frame(width: geo.size.width * progress, height: 6)
                    }
                }
                .frame(height: 6)
            }
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}

struct GritWidget: Widget {
    let kind = "GritWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GritWidgetProvider()) { entry in
            GritWidgetView(entry: entry)
                .containerBackground(bgColor, for: .widget)
        }
        .configurationDisplayName("GritFlow")
        .description("Your daily habit progress at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
