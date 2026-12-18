import WidgetKit
import SwiftUI

private let appGroupId = "group.com.jpdev.respiq"

struct ScenarioEntry: TimelineEntry {
    let date: Date
    let category: String
    let prompt: String
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> ScenarioEntry {
        ScenarioEntry(date: Date(), category: "RespIQ", prompt: "Daily respiratory scenario")
    }

    func getSnapshot(in context: Context, completion: @escaping (ScenarioEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScenarioEntry>) -> Void) {
        let entry = loadEntry()
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }

    private func loadEntry() -> ScenarioEntry {
        let defaults = UserDefaults(suiteName: appGroupId)
        let category = defaults?.string(forKey: "category") ?? "RespIQ"
        let prompt = defaults?.string(forKey: "prompt") ?? "Open RespIQ to load today's scenario."
        return ScenarioEntry(date: Date(), category: category, prompt: prompt)
    }
}

struct RespiqHomeWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.category)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.teal)
            Text(entry.prompt)
                .font(.subheadline)
                .lineLimit(3)
        }
        .padding()
    }
}

@main
struct RespiqHomeWidget: Widget {
    let kind: String = "RespiqHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            RespiqHomeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("RespIQ")
        .description("Shows your current respiratory care scenario.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
