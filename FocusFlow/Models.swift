import Foundation
import SwiftUI

enum Priority: String, CaseIterable, Codable {
    case low = "Низкий"
    case medium = "Средний"
    case high = "Высокий"

    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }

    var icon: String {
        switch self {
        case .low: return "arrow.down.circle.fill"
        case .medium: return "minus.circle.fill"
        case .high: return "arrow.up.circle.fill"
        }
    }
}

enum TaskCategory: String, CaseIterable, Codable {
    case work = "Работа"
    case personal = "Личное"
    case health = "Здоровье"
    case study = "Учёба"
    case finance = "Финансы"
    case other = "Другое"

    var icon: String {
        switch self {
        case .work: return "briefcase.fill"
        case .personal: return "person.fill"
        case .health: return "heart.fill"
        case .study: return "book.fill"
        case .finance: return "dollarsign.circle.fill"
        case .other: return "square.grid.2x2.fill"
        }
    }

    var color: Color {
        switch self {
        case .work: return .blue
        case .personal: return .purple
        case .health: return .pink
        case .study: return .orange
        case .finance: return .green
        case .other: return .gray
        }
    }
}

struct TaskStep: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
}

struct FocusTask: Identifiable, Codable {
    var id = UUID()
    var title: String
    var description: String
    var category: TaskCategory
    var priority: Priority
    var startDate: Date
    var dueDate: Date
    var steps: [TaskStep]
    var isCompleted: Bool = false
    var createdAt: Date = Date()
    var pomodoroCount: Int = 0
    var targetPomodoros: Int = 4
    var tags: [String] = []
    var reminderEnabled: Bool = false

    var progress: Double {
        guard !steps.isEmpty else { return isCompleted ? 1.0 : 0.0 }
        let completed = steps.filter { $0.isCompleted }.count
        return Double(completed) / Double(steps.count)
    }

    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }

    var daysLeft: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
    }
}

struct DailyGoal: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
    var date: Date = Date()
}

struct HabitItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var icon: String
    var color: String
    var streak: Int = 0
    var completedDates: [Date] = []

    var isCompletedToday: Bool {
        completedDates.contains { Calendar.current.isDateInToday($0) }
    }
}

class TaskStore: ObservableObject {
    @Published var tasks: [FocusTask] = []
    @Published var dailyGoals: [DailyGoal] = []
    @Published var habits: [HabitItem] = []

    private let tasksKey = "focusflow_tasks"
    private let goalsKey = "focusflow_goals"
    private let habitsKey = "focusflow_habits"

    init() {
        load()
        if tasks.isEmpty { insertSampleData() }
    }

    func addTask(_ task: FocusTask) {
        tasks.append(task)
        save()
    }

    func updateTask(_ task: FocusTask) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx] = task
            save()
        }
    }

    func deleteTask(_ task: FocusTask) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    func toggleTask(_ id: UUID) {
        if let idx = tasks.firstIndex(where: { $0.id == id }) {
            tasks[idx].isCompleted.toggle()
            save()
        }
    }

    func addGoal(_ goal: DailyGoal) {
        dailyGoals.append(goal)
        save()
    }

    func toggleGoal(_ id: UUID) {
        if let idx = dailyGoals.firstIndex(where: { $0.id == id }) {
            dailyGoals[idx].isCompleted.toggle()
            save()
        }
    }

    func deleteGoal(_ goal: DailyGoal) {
        dailyGoals.removeAll { $0.id == goal.id }
        save()
    }

    func addHabit(_ habit: HabitItem) {
        habits.append(habit)
        save()
    }

    func toggleHabitToday(_ id: UUID) {
        if let idx = habits.firstIndex(where: { $0.id == id }) {
            if habits[idx].isCompletedToday {
                habits[idx].completedDates.removeAll { Calendar.current.isDateInToday($0) }
                if habits[idx].streak > 0 { habits[idx].streak -= 1 }
            } else {
                habits[idx].completedDates.append(Date())
                habits[idx].streak += 1
            }
            save()
        }
    }

    var todayTasks: [FocusTask] {
        tasks.filter { Calendar.current.isDateInToday($0.dueDate) || Calendar.current.isDateInToday($0.startDate) }
    }

    var completedToday: Int {
        tasks.filter { $0.isCompleted && Calendar.current.isDateInToday($0.createdAt) }.count
    }

    var totalCompleted: Int {
        tasks.filter { $0.isCompleted }.count
    }

    var weeklyProgress: Double {
        let week = tasks.filter {
            let diff = Calendar.current.dateComponents([.day], from: $0.createdAt, to: Date()).day ?? 0
            return diff <= 7
        }
        guard !week.isEmpty else { return 0 }
        return Double(week.filter { $0.isCompleted }.count) / Double(week.count)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: tasksKey)
        }
        if let data = try? JSONEncoder().encode(dailyGoals) {
            UserDefaults.standard.set(data, forKey: goalsKey)
        }
        if let data = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(data, forKey: habitsKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: tasksKey),
           let decoded = try? JSONDecoder().decode([FocusTask].self, from: data) {
            tasks = decoded
        }
        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([DailyGoal].self, from: data) {
            dailyGoals = decoded
        }
        if let data = UserDefaults.standard.data(forKey: habitsKey),
           let decoded = try? JSONDecoder().decode([HabitItem].self, from: data) {
            habits = decoded
        }
    }

    private func insertSampleData() {
        let task1 = FocusTask(
            title: "Изучить SwiftUI",
            description: "Пройти курс по разработке iOS приложений на SwiftUI",
            category: .study,
            priority: .high,
            startDate: Date(),
            dueDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
            steps: [
                TaskStep(title: "Основы SwiftUI"),
                TaskStep(title: "Навигация и маршрутизация"),
                TaskStep(title: "Работа с данными"),
                TaskStep(title: "Анимации и переходы")
            ],
            targetPomodoros: 6
        )
        let task2 = FocusTask(
            title: "Тренировка",
            description: "Утренняя пробежка и силовая тренировка",
            category: .health,
            priority: .medium,
            startDate: Date(),
            dueDate: Date(),
            steps: [
                TaskStep(title: "Разминка 10 мин"),
                TaskStep(title: "Пробежка 5 км"),
                TaskStep(title: "Растяжка")
            ],
            targetPomodoros: 2
        )
        tasks = [task1, task2]
        dailyGoals = [
            DailyGoal(title: "Выпить 2 литра воды"),
            DailyGoal(title: "Прочитать 30 страниц"),
            DailyGoal(title: "Медитация 10 минут")
        ]
        habits = [
            HabitItem(title: "Утренняя зарядка", icon: "figure.run", color: "blue", streak: 5),
            HabitItem(title: "Чтение", icon: "book.fill", color: "orange", streak: 12),
            HabitItem(title: "Без соцсетей до 10:00", icon: "iphone.slash", color: "purple", streak: 3)
        ]
        save()
    }
}
