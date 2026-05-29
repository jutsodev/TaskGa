import SwiftUI

struct TaskListView: View {
    @EnvironmentObject var store: TaskStore
    @State private var showAddTask = false
    @State private var selectedFilter: TaskFilter = .all
    @State private var searchText = ""
    @State private var selectedCategory: TaskCategory? = nil

    enum TaskFilter: String, CaseIterable {
        case all = "Все"
        case today = "Сегодня"
        case active = "Активные"
        case completed = "Готово"
        case overdue = "Просрочено"
    }

    var filteredTasks: [FocusTask] {
        var tasks = store.tasks

        if let cat = selectedCategory {
            tasks = tasks.filter { $0.category == cat }
        }

        if !searchText.isEmpty {
            tasks = tasks.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }

        switch selectedFilter {
        case .all: break
        case .today:
            tasks = tasks.filter { Calendar.current.isDateInToday($0.dueDate) }
        case .active:
            tasks = tasks.filter { !$0.isCompleted }
        case .completed:
            tasks = tasks.filter { $0.isCompleted }
        case .overdue:
            tasks = tasks.filter { $0.isOverdue }
        }

        return tasks.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()

                AnimatedBlob(color: .purple, size: 280)
                    .offset(x: 130, y: -180)

                VStack(spacing: 0) {
                    searchBar
                    filterBar
                    categoryScroll
                    taskList
                }
            }
            .navigationTitle("Задачи")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddTask = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(.blue)
                    }
                }
            }
            .sheet(isPresented: $showAddTask) {
                AddTaskView()
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Поиск задач...", text: $searchText)
                .font(.system(size: 16))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TaskFilter.allCases, id: \.self) { filter in
                    Button(filter.rawValue) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedFilter = filter
                        }
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Group {
                            if selectedFilter == filter {
                                Capsule().fill(Color.blue)
                            } else {
                                Capsule().fill(Color.secondary.opacity(0.12))
                            }
                        }
                    )
                    .foregroundStyle(selectedFilter == filter ? .white : .secondary)
                    .animation(.spring(response: 0.3), value: selectedFilter)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 4)
    }

    private var categoryScroll: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    withAnimation { selectedCategory = nil }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.system(size: 12))
                        Text("Все")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(selectedCategory == nil ? Color.blue.opacity(0.15) : Color.clear)
                    .overlay(Capsule().stroke(selectedCategory == nil ? Color.blue : Color.secondary.opacity(0.2), lineWidth: 1))
                    .clipShape(Capsule())
                    .foregroundStyle(selectedCategory == nil ? .blue : .secondary)
                }

                ForEach(TaskCategory.allCases, id: \.self) { cat in
                    Button {
                        withAnimation { selectedCategory = selectedCategory == cat ? nil : cat }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: cat.icon)
                                .font(.system(size: 12))
                            Text(cat.rawValue)
                                .font(.system(size: 13, weight: .medium))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(selectedCategory == cat ? cat.color.opacity(0.15) : Color.clear)
                        .overlay(Capsule().stroke(selectedCategory == cat ? cat.color : Color.secondary.opacity(0.2), lineWidth: 1))
                        .clipShape(Capsule())
                        .foregroundStyle(selectedCategory == cat ? cat.color : .secondary)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 8)
    }

    private var taskList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if filteredTasks.isEmpty {
                    VStack(spacing: 16) {
                        Spacer().frame(height: 40)
                        Image(systemName: "tray")
                            .font(.system(size: 52))
                            .foregroundStyle(.secondary.opacity(0.4))
                        Text("Задач нет")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text("Нажми + чтобы создать новую задачу")
                            .font(.system(size: 14))
                            .foregroundStyle(.tertiary)
                    }
                } else {
                    ForEach(filteredTasks) { task in
                        NavigationLink(destination: TaskDetailView(task: task)) {
                            TaskCardFull(task: task)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 120)
        }
    }
}

struct TaskCardFull: View {
    let task: FocusTask
    @EnvironmentObject var store: TaskStore
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Button {
                    store.toggleTask(task.id)
                } label: {
                    ZStack {
                        Circle()
                            .fill(task.isCompleted ? Color.green.opacity(0.15) : task.priority.color.opacity(0.12))
                            .frame(width: 36, height: 36)
                        Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22))
                            .foregroundStyle(task.isCompleted ? .green : task.priority.color)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 16, weight: .bold))
                        .strikethrough(task.isCompleted)
                        .foregroundStyle(task.isCompleted ? .secondary : .primary)

                    if !task.description.isEmpty {
                        Text(task.description)
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Label(task.priority.rawValue, systemImage: task.priority.icon)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(task.priority.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(task.priority.color.opacity(0.12), in: Capsule())
                }
            }

            if !task.steps.isEmpty {
                LiquidProgressBar(progress: task.progress, color: task.category.color, height: 6)
                HStack {
                    Text("\(task.steps.filter { $0.isCompleted }.count) из \(task.steps.count) шагов")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }

            HStack(spacing: 12) {
                Label(task.category.rawValue, systemImage: task.category.icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(task.category.color)

                Spacer()

                if task.isOverdue {
                    Label("Просрочено", systemImage: "exclamationmark.circle.fill")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.red)
                } else {
                    let f = DateFormatter()
                    let _ = { f.locale = Locale(identifier: "ru_RU"); f.dateFormat = "d MMM" }()
                    Label(f.string(from: task.dueDate), systemImage: "calendar")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .glassCard()
    }
}
