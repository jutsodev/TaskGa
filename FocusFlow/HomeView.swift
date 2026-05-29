import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: TaskStore
    @State private var showAddGoal = false
    @State private var newGoalTitle = ""
    @Environment(\.colorScheme) var colorScheme

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Доброе утро"
        case 12..<17: return "Добрый день"
        case 17..<22: return "Добрый вечер"
        default: return "Доброй ночи"
        }
    }

    private var greetingIcon: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "sun.rise.fill"
        case 12..<17: return "sun.max.fill"
        case 17..<22: return "sunset.fill"
        default: return "moon.stars.fill"
        }
    }

    private var dateString: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateFormat = "EEEE, d MMMM"
        return f.string(from: Date()).capitalized
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()

                AnimatedBlob(color: .blue, size: 300)
                    .offset(x: 120, y: -200)
                AnimatedBlob(color: .purple, size: 200)
                    .offset(x: -100, y: 100)

                ScrollView {
                    VStack(spacing: 20) {
                        greetingSection
                        statsRow
                        todayTasksSection
                        dailyGoalsSection
                        weeklyProgressSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Image("logo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 30)
                        .colorMultiply(colorScheme == .dark ? .white : .black)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text(dateString)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .sheet(isPresented: $showAddGoal) {
            addGoalSheet
        }
    }

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: greetingIcon)
                    .font(.system(size: 28))
                    .foregroundStyle(.orange)
                    .symbolEffect(.variableColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(greeting + " 👋")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                    Text("Готов к продуктивному дню?")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
        .glassCard()
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(
                value: "\(store.todayTasks.count)",
                label: "Задач сегодня",
                icon: "list.bullet.circle.fill",
                color: .blue
            )
            StatCard(
                value: "\(store.completedToday)",
                label: "Выполнено",
                icon: "checkmark.circle.fill",
                color: .green
            )
            StatCard(
                value: "\(Int(store.weeklyProgress * 100))%",
                label: "За неделю",
                icon: "chart.bar.fill",
                color: .purple
            )
        }
    }

    private var todayTasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Сегодня", icon: "sun.max.fill", color: .orange)

            if store.todayTasks.isEmpty {
                emptyState(icon: "checkmark.circle", text: "Задач на сегодня нет")
            } else {
                ForEach(store.todayTasks.prefix(3)) { task in
                    NavigationLink(destination: TaskDetailView(task: task)) {
                        TaskRowCard(task: task)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var dailyGoalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Цели дня", icon: "target", color: .pink)
                Spacer()
                Button {
                    showAddGoal = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(.pink)
                }
            }

            let todayGoals = store.dailyGoals.filter { Calendar.current.isDateInToday($0.date) }
            if todayGoals.isEmpty {
                emptyState(icon: "target", text: "Добавьте цели на сегодня")
            } else {
                ForEach(todayGoals) { goal in
                    GoalRow(goal: goal)
                }
            }
        }
    }

    private var weeklyProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Прогресс недели", icon: "chart.line.uptrend.xyaxis", color: .green)

            VStack(spacing: 8) {
                HStack {
                    Text("Выполнено задач")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(store.weeklyProgress * 100))%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.green)
                }
                LiquidProgressBar(progress: store.weeklyProgress, color: .green, height: 10)
            }
            .glassCard()
        }
    }

    private var addGoalSheet: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                VStack(spacing: 20) {
                    TextField("Цель на сегодня...", text: $newGoalTitle)
                        .font(.system(size: 17))
                        .padding()
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))

                    Button("Добавить цель") {
                        if !newGoalTitle.isEmpty {
                            store.addGoal(DailyGoal(title: newGoalTitle))
                            newGoalTitle = ""
                            showAddGoal = false
                        }
                    }
                    .buttonStyle(GlassButton(color: .pink, isProminent: true))
                    .frame(maxWidth: .infinity)

                    Spacer()
                }
                .padding(20)
            }
            .navigationTitle("Новая цель")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { showAddGoal = false }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(28)
    }

    private func emptyState(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(.secondary.opacity(0.6))
            Text(text)
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .glassCard()
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .glassCard(padding: 14)
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(color)
            Text(title)
                .font(.system(size: 18, weight: .bold, design: .rounded))
        }
    }
}

struct TaskRowCard: View {
    let task: FocusTask
    @EnvironmentObject var store: TaskStore
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 14) {
            Button {
                store.toggleTask(task.id)
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundStyle(task.isCompleted ? .green : task.priority.color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 15, weight: .semibold))
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                HStack(spacing: 8) {
                    Label(task.category.rawValue, systemImage: task.category.icon)
                        .font(.system(size: 12))
                        .foregroundStyle(task.category.color)
                    if task.daysLeft > 0 {
                        Label("\(task.daysLeft)д", systemImage: "calendar")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    } else if task.isOverdue {
                        Label("Просрочено", systemImage: "exclamationmark.circle")
                            .font(.system(size: 12))
                            .foregroundStyle(.red)
                    }
                }
            }

            Spacer()

            if !task.steps.isEmpty {
                VStack(spacing: 4) {
                    CircularProgressView(progress: task.progress, color: task.category.color, size: 36)
                }
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .glassCard()
    }
}

struct CircularProgressView: View {
    let progress: Double
    let color: Color
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: 3)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))%")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(color)
        }
        .frame(width: size, height: size)
    }
}

struct GoalRow: View {
    let goal: DailyGoal
    @EnvironmentObject var store: TaskStore

    var body: some View {
        HStack(spacing: 12) {
            Button {
                store.toggleGoal(goal.id)
            } label: {
                Image(systemName: goal.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(goal.isCompleted ? .green : .pink)
            }
            Text(goal.title)
                .font(.system(size: 15))
                .strikethrough(goal.isCompleted)
                .foregroundStyle(goal.isCompleted ? .secondary : .primary)
            Spacer()
            Button {
                store.deleteGoal(goal)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary.opacity(0.4))
            }
        }
        .glassCard(padding: 14)
    }
}
