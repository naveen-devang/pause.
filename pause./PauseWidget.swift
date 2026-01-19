import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), totalSaved: 1250.00, currencyCode: "USD")
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), totalSaved: 1250.00, currencyCode: "USD")
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        // Fetch data from Shared User Defaults
        // Note: You must enable App Groups in Xcode and use the same suite name here and in the main app.
        let userDefaults = UserDefaults(suiteName: "group.com.yourname.pause")
        let total = userDefaults?.double(forKey: "totalSaved") ?? 0.0
        let code = userDefaults?.string(forKey: "currencyCode") ?? "USD"
        
        let entry = SimpleEntry(date: Date(), totalSaved: total, currencyCode: code)

        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600)))
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let totalSaved: Double
    let currencyCode: String
}

struct PauseWidgetEntryView : View {
    var entry: Provider.Entry
    
    // Hardcoded theme colors for widget to match app
    let successGreen = Color(red: 42/255, green: 122/255, blue: 75/255) // #2A7A4B
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("TOTAL SAVED")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.secondary)
                .tracking(1)
            
            Text(entry.totalSaved.formatted(.currency(code: entry.currencyCode)))
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(successGreen)
                .minimumScaleFactor(0.5)
            
            Spacer()
            
            HStack {
                Image(systemName: "leaf.fill")
                    .font(.caption)
                    .foregroundColor(successGreen.opacity(0.8))
                Text("Keep it up!")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .containerBackground(for: .widget) {
            Color.white
        }
    }
}

struct PauseWidget: Widget {
    let kind: String = "PauseWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            PauseWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Total Saved")
        .description("Keep track of your impulse savings.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    PauseWidget()
} timeline: {
    SimpleEntry(date: Date(), totalSaved: 1450.50, currencyCode: "AED")
}
