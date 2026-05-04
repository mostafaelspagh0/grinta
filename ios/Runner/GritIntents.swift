import AppIntents
import SwiftUI

private let groupId = "group.com.example.grit"

// MARK: - Open Today

struct OpenTodayIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Today's Habits"
    static var description = IntentDescription(
        "Opens GritFlow showing your habits for today.",
        categoryName: "Open"
    )
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        .result()
    }
}

// MARK: - Get Status

struct GetHabitsStatusIntent: AppIntent {
    static var title: LocalizedStringResource = "Get Habits Status"
    static var description = IntentDescription(
        "Reports how many habits you've completed today.",
        categoryName: "Information"
    )
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let defaults = UserDefaults(suiteName: groupId)
        let completed = defaults?.integer(forKey: "completed_count") ?? 0
        let total    = defaults?.integer(forKey: "total_count") ?? 0

        let message: String
        if total == 0 {
            message = "You haven't set up any habits in GritFlow yet."
        } else if completed == total {
            message = "Amazing! You've completed all \(total) habits today in GritFlow."
        } else {
            message = "You've completed \(completed) out of \(total) habits today in GritFlow."
        }

        return .result(value: message, dialog: IntentDialog(stringLiteral: message))
    }
}

// MARK: - Shortcuts Provider (auto-registers Siri phrases iOS 16.4+)

struct GritShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenTodayIntent(),
            phrases: [
                "Open \(.applicationName)",
                "Show my habits in \(.applicationName)",
                "My habits in \(.applicationName)",
                "Today's habits in \(.applicationName)",
            ],
            shortTitle: "Today's Habits",
            systemImageName: "checkmark.circle.fill"
        )
        AppShortcut(
            intent: GetHabitsStatusIntent(),
            phrases: [
                "How many habits in \(.applicationName)",
                "Habit status in \(.applicationName)",
                "How am I doing in \(.applicationName)",
                "Did I complete my habits in \(.applicationName)",
            ],
            shortTitle: "Habit Status",
            systemImageName: "chart.bar.fill"
        )
    }
}
