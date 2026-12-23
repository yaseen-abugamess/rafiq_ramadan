import SwiftUI
import WidgetKit

private let appGroup = "group.com.sadaqah.rafiqRamadan"
private let gold = Color(red: 0.79, green: 0.64, blue: 0.29)
private let green = Color(red: 0.12, green: 0.24, blue: 0.21)
private let greenLight = Color(red: 0.18, green: 0.35, blue: 0.31)

private struct StoredEvent: Decodable {
  let l: String
  let c: String
  /// Shown until then.
  let t: Double
  /// Counted down to, 0 for no countdown. Missing in data saved by older versions, which count to `t`.
  let d: Double?

  var date: Date { Date(timeIntervalSince1970: t / 1000) }

  var target: Date? {
    let time = d ?? t
    return time > 0 ? Date(timeIntervalSince1970: time / 1000) : nil
  }
}

struct RamadanEntry: TimelineEntry {
  let date: Date
  let hijri: String
  let label: String
  let caption: String
  let target: Date?
  let wird: String
  let progress: Int

  static let sample = RamadanEntry(
    date: Date(),
    hijri: "١٢ رمضان ١٤٤٨ هـ",
    label: "متبقي على الإفطار",
    caption: "المغرب ٥:٤٢ م",
    target: Date().addingTimeInterval(2 * 3600),
    wird: "وِرد اليوم: ص ٢٢١ - ٢٤٠",
    progress: 40
  )
}

struct RamadanProvider: TimelineProvider {
  func placeholder(in context: Context) -> RamadanEntry { .sample }

  func getSnapshot(in context: Context, completion: @escaping (RamadanEntry) -> Void) {
    completion(context.isPreview ? .sample : (entries().first ?? .sample))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<RamadanEntry>) -> Void) {
    let list = entries()
    completion(Timeline(entries: list.isEmpty ? [.sample] : list, policy: .atEnd))
  }

  private func entries() -> [RamadanEntry] {
    let defaults = UserDefaults(suiteName: appGroup)
    let hijri = defaults?.string(forKey: "w.hijri") ?? ""
    let wird = defaults?.string(forKey: "w.wird") ?? "افتح التطبيق لتحديث البيانات"
    let progress = (defaults?.object(forKey: "w.progress") as? Int) ?? -1
    let json = defaults?.string(forKey: "w.events") ?? "[]"
    let events = (try? JSONDecoder().decode([StoredEvent].self, from: Data(json.utf8))) ?? []

    let now = Date()
    let upcoming = events.filter { $0.date > now }
    var starts = [now]
    starts.append(contentsOf: upcoming.dropLast().map { $0.date })

    return starts.enumerated().map { index, start in
      let event = index < upcoming.count ? upcoming[index] : nil
      return RamadanEntry(
        date: start,
        hijri: hijri,
        label: event?.l ?? "افتح التطبيق لتحديث المواقيت",
        caption: event?.c ?? "",
        target: event?.target,
        wird: wird,
        progress: progress
      )
    }
  }
}

struct RamadanWidgetView: View {
  let entry: RamadanEntry

  var body: some View {
    VStack(spacing: 4) {
      Text(entry.hijri)
        .font(.caption2)
        .foregroundColor(.white.opacity(0.7))
      Text(entry.label)
        .font(entry.target == nil ? .headline : .footnote)
        .foregroundColor(.white)
        .multilineTextAlignment(.center)
        .lineLimit(2)
        .minimumScaleFactor(0.7)
      if let target = entry.target {
        Text(target, style: .timer)
          .font(.system(size: 28, weight: .bold, design: .rounded))
          .monospacedDigit()
          .multilineTextAlignment(.center)
          .foregroundColor(.white)
      }
      Text(entry.caption)
        .font(.caption.bold())
        .foregroundColor(gold)
      Spacer(minLength: 2)
      Text(entry.wird)
        .font(.caption2)
        .foregroundColor(.white)
        .lineLimit(1)
      if entry.progress >= 0 {
        ProgressView(value: Double(entry.progress), total: 100)
          .tint(gold)
      }
    }
    .environment(\.layoutDirection, .rightToLeft)
    .widgetBackground(LinearGradient(colors: [greenLight, green], startPoint: .topTrailing, endPoint: .bottomLeading))
  }
}

private extension View {
  @ViewBuilder
  func widgetBackground<Background: View>(_ background: Background) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(for: .widget) { background }
    } else {
      padding().background(background)
    }
  }
}

@main
struct RamadanWidget: Widget {
  let kind = "RamadanWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: RamadanProvider()) { entry in
      RamadanWidgetView(entry: entry)
    }
    .configurationDisplayName("رفيق رمضان")
    .description("العدّ التنازلي للإفطار والإمساك وورد اليوم")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
