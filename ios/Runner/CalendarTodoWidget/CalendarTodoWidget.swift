import WidgetKit
import SwiftUI

struct CalendarTodoEntry: TimelineEntry {
    let date: Date
    let events: [EventItem]
    let tasks: [TaskItem]
    let selectedDate: String
}

struct EventItem: Identifiable {
    let id: String
    let title: String
    let date: String
}

struct TaskItem: Identifiable {
    let id: String
    let title: String
    let isCompleted: Bool
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> CalendarTodoEntry {
        CalendarTodoEntry(
            date: Date(),
            events: [],
            tasks: [],
            selectedDate: "Today"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (CalendarTodoEntry) -> Void) {
        let entry = CalendarTodoEntry(
            date: Date(),
            events: [
                EventItem(id: "1", title: "Meeting", date: "10:00 AM"),
                EventItem(id: "2", title: "Lunch", date: "12:00 PM")
            ],
            tasks: [
                TaskItem(id: "1", title: "Buy groceries", isCompleted: false),
                TaskItem(id: "2", title: "Call mom", isCompleted: true)
            ],
            selectedDate: formatDate(Date())
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CalendarTodoEntry>) -> Void) {
        let userDefaults = UserDefaults(suiteName: "group.com.example.calendarTodoApp")
        
        let eventsJson = userDefaults?.string(forKey: "flutter.events") ?? "[]"
        let tasksJson = userDefaults?.string(forKey: "flutter.tasks") ?? "[]"
        let selectedDate = userDefaults?.string(forKey: "flutter.selectedDate") ?? formatDate(Date())
        
        let events = parseEvents(eventsJson)
        let tasks = parseTasks(tasksJson)
        
        let entry = CalendarTodoEntry(
            date: Date(),
            events: events,
            tasks: tasks,
            selectedDate: selectedDate
        )
        
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        return formatter.string(from: date)
    }
    
    private func parseEvents(_ json: String) -> [EventItem] {
        guard let data = json.data(using: .utf8) else { return [] }
        guard let array = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        
        return array.compactMap { dict in
            guard let title = dict["title"] as? String else { return nil }
            return EventItem(
                id: (dict["id"] as? String) ?? UUID().uuidString,
                title: title,
                date: (dict["date"] as? String) ?? ""
            )
        }
    }
    
    private func parseTasks(_ json: String) -> [TaskItem] {
        guard let data = json.data(using: .utf8) else { return [] }
        guard let array = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        
        return array.compactMap { dict in
            guard let title = dict["title"] as? String else { return nil }
            return TaskItem(
                id: (dict["id"] as? String) ?? UUID().uuidString,
                title: title,
                isCompleted: (dict["isCompleted"] as? Bool) ?? false
            )
        }
    }
}

struct CalendarTodoWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                calendarSection
                    .frame(width: geometry.size.width * 0.5)
                
                Divider()
                
                tasksSection
                    .frame(width: geometry.size.width * 0.5)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
    
    var calendarSection: some View {
        VStack(spacing: 4) {
            Text("Calendar")
                .font(.caption.bold())
            
            Text(entry.selectedDate)
                .font(.caption2)
                .foregroundColor(.secondary)
            
            if entry.events.isEmpty {
                Text("No events")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            } else {
                ForEach(entry.events.prefix(3)) { event in
                    HStack(spacing: 4) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundColor(.red)
                        Text(event.title)
                            .font(.caption2)
                            .lineLimit(1)
                    }
                }
            }
            Spacer()
        }
        .padding(8)
    }
    
    var tasksSection: some View {
        VStack(spacing: 4) {
            Text("Tasks")
                .font(.caption.bold())
            
            if entry.tasks.isEmpty {
                Text("No tasks")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            } else {
                ForEach(entry.tasks.prefix(3)) { task in
                    HStack(spacing: 4) {
                        Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                            .font(.caption)
                            .foregroundColor(task.isCompleted ? .green : .secondary)
                        Text(task.title)
                            .font(.caption2)
                            .strikethrough(task.isCompleted)
                            .foregroundColor(task.isCompleted ? .secondary : .primary)
                            .lineLimit(1)
                    }
                }
            }
            Spacer()
        }
        .padding(8)
    }
}

@main
struct CalendarTodoWidget: Widget {
    let kind: String = "CalendarTodoWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            CalendarTodoWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Calendar & Todo")
        .description("View your calendar and tasks at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemMedium) {
    CalendarTodoWidget()
} timeline: {
    CalendarTodoEntry(
        date: Date(),
        events: [
            EventItem(id: "1", title: "Meeting", date: "10:00 AM"),
            EventItem(id: "2", title: "Lunch", date: "12:00 PM")
        ],
        tasks: [
            TaskItem(id: "1", title: "Buy groceries", isCompleted: false),
            TaskItem(id: "2", title: "Call mom", isCompleted: true)
        ],
        selectedDate: "Apr 10, 2026"
    )
}
