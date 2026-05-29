import SwiftUI

struct TaskDetailView: View {
    let task: FocusTask
    @EnvironmentObject var store: TaskStore
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @State private var localTask: FocusTask
    @State private var showDeleteAlert = false
    @State private var showEdit = false

    init(task: FocusTask) {
        self.task = task
        _localTask = State(initialValue: task)
    }

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ru_RU")
        f.dateFormat = "d MMMM yyyy"
        return f
    }

    var body: some View {
        ZStack {
            LiquidGlassBackground()
            AnimatedBlob(color: localTask.category.color, size: 280)
                .offset(x: 120, y: -120)

            ScrollView {
                VStack(spacing: 20) {
                    headerCard
                    progressCard
                    if !localTask.steps.isEmpty { stepsCard }
                    datesCard
                    if !localTask.tags.isEmpty { tagsCard }
                    pomodoroCard
                    dangerZone
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle(localTask.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        store.toggleTask(localTask.id)
                        if let updated = store.tasks.first(where: { $0.id == localTask.id }) {
                            localTask = updated
                        }
                    } label: {
                        Label(localTask.isCompleted ? "Отметить активной" : "Отметить выполненной",
                              systemImage: localTask.isCompleted ? "xmark.circle" : "checkmark.circle")
                    }
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Удалить", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(localTask.category.color)
                }
            }
        }
        .alert("Удалить задачу?", isPresented: $showDeleteAlert) {
            Button("Удалить", role: .destructive) {
                store.deleteTask(localTask)
                dismiss()
            }
            Button("Отмена", role: .cancel) {}
        }
        .onReceive(store.$tasks) { tasks in
            if let updated = tasks.first(where: { $0.id == localTask.id }) {
                localTask = updated
            }
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(localTask.category.color.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: localTask.category.icon)
                        .font(.system(size: 24))
                        .foregroundStyle(localTask.category.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Label(localTask.priority.rawValue, systemImage: localTask.priority.icon)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(localTask.priority.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(localTask.priority.color.opacity(0.12), in: Capsule())

                        if localTask.isCompleted {
                            Label("Выполнено", systemImage: "checkmark.circle.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.green)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.green.opacity(0.12), in: Capsule())
                        } else if localTask.isOverdue {
                            Label("Просрочено", systemImage: "exclamationmark.circle.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.red)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.red.opacity(0.12), in: Capsule())
                        }
                    }
                    Text(localTask.category.rawValue)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            if !localTask.description.isEmpty {
                Text(localTask.description)
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                    .lineSpacing(4)
            }
        }
        .glassCard()
    }

    private var progressCard: some View {
        VStack(spacing: 14) {
            HStack {
                Text("Прогресс")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Text("\(Int(localTask.progress * 100))%")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(localTask.category.color)
            }
            LiquidProgressBar(progress: localTask.progress, color: localTask.category.color, height: 12)
        }
        .glassCard()
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Шаги выполнения")
                .font(.system(size: 16, weight: .bold))

            ForEach(localTask.steps) { step in
                HStack(spacing: 12) {
                    Button {
                        toggleStep(step.id)
                    } label: {
                        Image(systemName: step.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundStyle(step.isCompleted ? .green : localTask.category.color.opacity(0.6))
                    }
                    Text(step.title)
                        .font(.system(size: 15))
                        .strikethrough(step.isCompleted)
                        .foregroundStyle(step.isCompleted ? .secondary : .primary)
                    Spacer()
                }
                .padding(.vertical, 4)
                if step.id != localTask.steps.last?.id {
                    Divider().opacity(0.4)
                }
            }
        }
        .glassCard()
    }

    private var datesCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Даты")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
            }
            HStack(spacing: 0) {
                dateItem(title: "Начало", date: localTask.startDate, icon: "play.circle.fill", color: .green)
                Spacer()
                Image(systemName: "arrow.right")
                    .foregroundStyle(.secondary.opacity(0.4))
                Spacer()
                dateItem(title: "Дедлайн", date: localTask.dueDate, icon: "flag.circle.fill", color: localTask.isOverdue ? .red : .orange)
            }
        }
        .glassCard()
    }

    private func dateItem(title: String, date: Date, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(color)
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            Text(dateFormatter.string(from: date))
                .font(.system(size: 13, weight: .semibold))
        }
    }

    private var tagsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Теги")
                .font(.system(size: 16, weight: .bold))
            HStack(spacing: 8) {
                ForEach(localTask.tags, id: \.self) { tag in
                    Text("#\(tag)")
                        .font(.system(size: 13, weight: .medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.blue.opacity(0.12), in: Capsule())
                        .foregroundStyle(.blue)
                }
            }
        }
        .glassCard()
    }

    private var pomodoroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pomodoro")
                .font(.system(size: 16, weight: .bold))
            HStack(spacing: 8) {
                ForEach(0..<localTask.targetPomodoros, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(i < localTask.pomodoroCount ? Color.orange : Color.orange.opacity(0.2))
                        .frame(height: 10)
                }
            }
            Text("\(localTask.pomodoroCount) из \(localTask.targetPomodoros) сеансов выполнено")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
        }
        .glassCard()
    }

    private var dangerZone: some View {
        Button {
            store.toggleTask(localTask.id)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: localTask.isCompleted ? "xmark.circle.fill" : "checkmark.circle.fill")
                Text(localTask.isCompleted ? "Отметить как активную" : "Отметить как выполненную")
                    .font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(GlassButton(color: localTask.isCompleted ? .orange : .green, isProminent: true))
        .padding(.horizontal, 0)
    }

    private func toggleStep(_ id: UUID) {
        if let taskIdx = store.tasks.firstIndex(where: { $0.id == localTask.id }),
           let stepIdx = store.tasks[taskIdx].steps.firstIndex(where: { $0.id == id }) {
            store.tasks[taskIdx].steps[stepIdx].isCompleted.toggle()
            localTask = store.tasks[taskIdx]
        }
    }
}
