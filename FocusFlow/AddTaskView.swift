import SwiftUI

struct AddTaskView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: TaskStore

    @State private var step = 0
    @State private var title = ""
    @State private var description = ""
    @State private var category: TaskCategory = .personal
    @State private var priority: Priority = .medium
    @State private var startDate = Date()
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
    @State private var steps: [TaskStep] = []
    @State private var newStepTitle = ""
    @State private var targetPomodoros = 4
    @State private var tags: [String] = []
    @State private var newTag = ""
    @State private var animateStep = false

    let totalSteps = 5

    var canProceed: Bool {
        switch step {
        case 0: return !title.trimmingCharacters(in: .whitespaces).isEmpty
        case 1: return true
        case 2: return true
        case 3: return true
        case 4: return true
        default: return false
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                AnimatedBlob(color: stepColor, size: 300).offset(x: 100, y: -150)

                VStack(spacing: 0) {
                    progressHeader
                    TabView(selection: $step) {
                        stepTitle.tag(0)
                        stepDescription.tag(1)
                        stepCategoryPriority.tag(2)
                        stepDates.tag(3)
                        stepSubtasks.tag(4)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: step)

                    bottomBar
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
        }
        .presentationCornerRadius(28)
    }

    private var stepColor: Color {
        switch step {
        case 0: return .blue
        case 1: return .purple
        case 2: return category.color
        case 3: return .orange
        case 4: return .green
        default: return .blue
        }
    }

    private var progressHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                ForEach(0..<totalSteps, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(i <= step ? stepColor : Color.secondary.opacity(0.2))
                        .frame(maxWidth: .infinity)
                        .frame(height: 5)
                        .animation(.spring(response: 0.4), value: step)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Text("Шаг \(step + 1) из \(totalSteps)")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(.bottom, 8)
    }

    private var stepTitle: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                stepHeader(icon: "pencil.circle.fill", title: "Название задачи", subtitle: "Как называется твоя задача?", color: .blue)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Название")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    TextField("Например: Изучить SwiftUI", text: $title)
                        .font(.system(size: 17, weight: .medium))
                        .padding(14)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Теги (необязательно)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    HStack {
                        TextField("Добавить тег...", text: $newTag)
                            .font(.system(size: 15))
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        Button {
                            if !newTag.isEmpty {
                                tags.append(newTag)
                                newTag = ""
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.blue)
                        }
                    }
                    if !tags.isEmpty {
                        FlowLayout(tags: tags) { tag in
                            HStack(spacing: 4) {
                                Text("#\(tag)")
                                    .font(.system(size: 13, weight: .medium))
                                Button { tags.removeAll { $0 == tag } } label: {
                                    Image(systemName: "xmark").font(.system(size: 10, weight: .bold))
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.blue.opacity(0.12), in: Capsule())
                            .foregroundStyle(.blue)
                        }
                    }
                }
            }
            .padding(24)
        }
    }

    private var stepDescription: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                stepHeader(icon: "text.alignleft", title: "Описание", subtitle: "Расскажи подробнее о задаче", color: .purple)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Описание")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(.ultraThinMaterial)
                        if description.isEmpty {
                            Text("Что нужно сделать, зачем это важно...")
                                .font(.system(size: 16))
                                .foregroundStyle(.tertiary)
                                .padding(14)
                        }
                        TextEditor(text: $description)
                            .font(.system(size: 16))
                            .frame(minHeight: 140)
                            .scrollContentBackground(.hidden)
                            .padding(10)
                    }
                    .frame(minHeight: 140)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Сеансов Pomodoro")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 16) {
                        Button {
                            if targetPomodoros > 1 { targetPomodoros -= 1 }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.orange.opacity(0.7))
                        }
                        Text("\(targetPomodoros)")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .frame(width: 50)
                            .multilineTextAlignment(.center)
                        Button {
                            if targetPomodoros < 20 { targetPomodoros += 1 }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.orange)
                        }
                        Text("× 25 мин = \(targetPomodoros * 25) мин")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(14)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(24)
        }
    }

    private var stepCategoryPriority: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                stepHeader(icon: "tag.fill", title: "Категория и приоритет", subtitle: "Классифицируй задачу", color: category.color)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Категория")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 3), spacing: 10) {
                        ForEach(TaskCategory.allCases, id: \.self) { cat in
                            Button {
                                withAnimation(.spring(response: 0.3)) { category = cat }
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: cat.icon)
                                        .font(.system(size: 24))
                                        .foregroundStyle(cat.color)
                                    Text(cat.rawValue)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(category == cat ? cat.color : .secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(category == cat ? cat.color.opacity(0.15) : Color.secondary.opacity(0.07))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(category == cat ? cat.color.opacity(0.5) : Color.clear, lineWidth: 1.5)
                                        )
                                )
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Приоритет")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        ForEach(Priority.allCases, id: \.self) { p in
                            Button {
                                withAnimation(.spring(response: 0.3)) { priority = p }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: p.icon)
                                    Text(p.rawValue)
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(priority == p ? p.color.opacity(0.18) : Color.secondary.opacity(0.07))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(priority == p ? p.color.opacity(0.5) : Color.clear, lineWidth: 1.5)
                                        )
                                )
                                .foregroundStyle(priority == p ? p.color : .secondary)
                            }
                        }
                    }
                }
            }
            .padding(24)
        }
    }

    private var stepDates: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                stepHeader(icon: "calendar.circle.fill", title: "Даты", subtitle: "Когда начинаем и когда дедлайн?", color: .orange)

                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Начало")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        DatePicker("", selection: $startDate, displayedComponents: [.date])
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .environment(\.locale, Locale(identifier: "ru_RU"))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Дедлайн")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        DatePicker("", selection: $dueDate, in: startDate..., displayedComponents: [.date])
                            .datePickerStyle(.compact)
                            .labelsHidden()
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .environment(\.locale, Locale(identifier: "ru_RU"))
                    }
                }

                let days = Calendar.current.dateComponents([.day], from: startDate, to: dueDate).day ?? 0
                HStack(spacing: 10) {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(.orange)
                    Text("На выполнение: \(days) дн.")
                        .font(.system(size: 15, weight: .medium))
                }
                .padding(14)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
            .padding(24)
        }
    }

    private var stepSubtasks: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                stepHeader(icon: "list.number", title: "Шаги выполнения", subtitle: "Разбей задачу на этапы (необязательно)", color: .green)

                HStack(spacing: 10) {
                    TextField("Новый шаг...", text: $newStepTitle)
                        .font(.system(size: 15))
                        .padding(12)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    Button {
                        if !newStepTitle.isEmpty {
                            withAnimation(.spring(response: 0.3)) {
                                steps.append(TaskStep(title: newStepTitle))
                                newStepTitle = ""
                            }
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(.green)
                    }
                }

                if steps.isEmpty {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.secondary)
                        Text("Можно добавить шаги позже")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                } else {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, s in
                        HStack(spacing: 12) {
                            Text("\(index + 1)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.secondary)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(Color.green.opacity(0.15)))
                            Text(s.title)
                                .font(.system(size: 15))
                            Spacer()
                            Button {
                                withAnimation { steps.remove(at: index) }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary.opacity(0.5))
                            }
                        }
                        .padding(12)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding(24)
        }
    }

    private func stepHeader(icon: String, title: String, subtitle: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundStyle(color)
                .symbolEffect(.bounce, value: step)
            Text(title)
                .font(.system(size: 26, weight: .bold, design: .rounded))
            Text(subtitle)
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            if step > 0 {
                Button {
                    withAnimation(.spring(response: 0.4)) { step -= 1 }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "chevron.left")
                        Text("Назад")
                    }
                    .font(.system(size: 16, weight: .semibold))
                }
                .buttonStyle(GlassButton(color: stepColor))
            }

            Button {
                if step < totalSteps - 1 {
                    withAnimation(.spring(response: 0.4)) { step += 1 }
                } else {
                    saveTask()
                }
            } label: {
                HStack(spacing: 6) {
                    Text(step < totalSteps - 1 ? "Далее" : "Создать задачу")
                        .font(.system(size: 16, weight: .bold))
                    Image(systemName: step < totalSteps - 1 ? "chevron.right" : "checkmark")
                        .font(.system(size: 15, weight: .bold))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(GlassButton(color: stepColor, isProminent: true))
            .disabled(!canProceed)
            .opacity(canProceed ? 1 : 0.5)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
    }

    private func saveTask() {
        let task = FocusTask(
            title: title,
            description: description,
            category: category,
            priority: priority,
            startDate: startDate,
            dueDate: dueDate,
            steps: steps,
            targetPomodoros: targetPomodoros,
            tags: tags
        )
        store.addTask(task)
        dismiss()
    }
}

struct FlowLayout<Data: RandomAccessCollection, Content: View>: View where Data.Element == String {
    let tags: Data
    let content: (String) -> Content

    var body: some View {
        var width: CGFloat = 0
        var rows: [[String]] = [[]]

        return GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(Array(tags.enumerated()), id: \.offset) { _, tag in
                    content(tag)
                        .padding(.trailing, 6)
                        .padding(.bottom, 6)
                        .alignmentGuide(.leading) { d in
                            if abs(width - d.width) > geo.size.width {
                                width = 0
                            }
                            let result = width
                            width -= d.width
                            return result
                        }
                        .alignmentGuide(.top) { _ in
                            let result = -width
                            return result
                        }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}
