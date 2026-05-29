import SwiftUI

struct HabitsView: View {
    @EnvironmentObject var store: TaskStore
    @State private var showAddHabit = false
    @State private var newHabitTitle = ""
    @State private var newHabitIcon = "star.fill"
    @State private var newHabitColor = "blue"

    let iconOptions = ["star.fill","flame.fill","bolt.fill","heart.fill","book.fill",
                       "figure.run","drop.fill","moon.stars.fill","sun.max.fill","music.note",
                       "dumbbell.fill","leaf.fill","cup.and.saucer.fill","pencil","laptopcomputer"]
    let colorOptions = ["blue","purple","pink","orange","green","red","teal","indigo"]

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                AnimatedBlob(color: .orange, size: 280).offset(x: 110, y: -160)

                ScrollView {
                    VStack(spacing: 20) {
                        streakBanner
                        todaySection
                        allHabitsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }
            }
            .navigationTitle("Привычки")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddHabit = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(.orange)
                    }
                }
            }
            .sheet(isPresented: $showAddHabit) {
                addHabitSheet
            }
        }
    }

    private var streakBanner: some View {
        let maxStreak = store.habits.map { $0.streak }.max() ?? 0
        return HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 60, height: 60)
                Image(systemName: "flame.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.orange)
                    .symbolEffect(.variableColor)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Лучшая серия")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(maxStreak)")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.orange)
                    Text("дней подряд")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("Сегодня")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                Text("\(store.habits.filter { $0.isCompletedToday }.count)/\(store.habits.count)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
            }
        }
        .glassCard()
    }

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Сегодня", icon: "sun.max.fill", color: .orange)

            if store.habits.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "flame")
                        .font(.system(size: 36))
                        .foregroundStyle(.secondary.opacity(0.4))
                    Text("Добавь первую привычку")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .glassCard()
            } else {
                ForEach(store.habits) { habit in
                    HabitTodayRow(habit: habit)
                }
            }
        }
    }

    private var allHabitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Все привычки", icon: "list.bullet.circle.fill", color: .purple)

            ForEach(store.habits) { habit in
                HabitDetailRow(habit: habit) {
                    store.habits.removeAll { $0.id == habit.id }
                }
            }
        }
    }

    private var addHabitSheet: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Название")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.secondary)
                            TextField("Например: Утренняя зарядка", text: $newHabitTitle)
                                .font(.system(size: 16))
                                .padding(14)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Иконка")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.secondary)
                            LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 5), spacing: 10) {
                                ForEach(iconOptions, id: \.self) { icon in
                                    Button {
                                        newHabitIcon = icon
                                    } label: {
                                        Image(systemName: icon)
                                            .font(.system(size: 22))
                                            .foregroundStyle(newHabitIcon == icon ? colorFor(newHabitColor) : .secondary)
                                            .frame(width: 48, height: 48)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(newHabitIcon == icon ? colorFor(newHabitColor).opacity(0.15) : Color.secondary.opacity(0.07))
                                            )
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Цвет")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.secondary)
                            HStack(spacing: 10) {
                                ForEach(colorOptions, id: \.self) { col in
                                    Button {
                                        newHabitColor = col
                                    } label: {
                                        Circle()
                                            .fill(colorFor(col))
                                            .frame(width: 34, height: 34)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.white, lineWidth: newHabitColor == col ? 3 : 0)
                                            )
                                            .shadow(color: colorFor(col).opacity(0.4), radius: 6)
                                    }
                                }
                            }
                        }

                        Button {
                            if !newHabitTitle.isEmpty {
                                let habit = HabitItem(title: newHabitTitle, icon: newHabitIcon, color: newHabitColor)
                                store.addHabit(habit)
                                newHabitTitle = ""
                                showAddHabit = false
                            }
                        } label: {
                            Text("Добавить привычку")
                                .font(.system(size: 16, weight: .bold))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(GlassButton(color: .orange, isProminent: true))
                        .disabled(newHabitTitle.isEmpty)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Новая привычка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { showAddHabit = false }
                }
            }
        }
        .presentationDetents([.large])
        .presentationCornerRadius(28)
    }

    private func colorFor(_ name: String) -> Color {
        switch name {
        case "blue": return .blue
        case "purple": return .purple
        case "pink": return .pink
        case "orange": return .orange
        case "green": return .green
        case "red": return .red
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .blue
        }
    }
}

struct HabitTodayRow: View {
    let habit: HabitItem
    @EnvironmentObject var store: TaskStore

    private var habitColor: Color {
        switch habit.color {
        case "blue": return .blue
        case "purple": return .purple
        case "pink": return .pink
        case "orange": return .orange
        case "green": return .green
        case "red": return .red
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .blue
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(habitColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: habit.icon)
                    .font(.system(size: 20))
                    .foregroundStyle(habitColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(habit.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(habit.isCompletedToday ? .secondary : .primary)
                    .strikethrough(habit.isCompletedToday)
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.orange)
                    Text("\(habit.streak) дней")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.3)) {
                    store.toggleHabitToday(habit.id)
                }
            } label: {
                Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28))
                    .foregroundStyle(habit.isCompletedToday ? .green : habitColor.opacity(0.5))
                    .scaleEffect(habit.isCompletedToday ? 1.1 : 1.0)
            }
        }
        .glassCard(padding: 14)
    }
}

struct HabitDetailRow: View {
    let habit: HabitItem
    let onDelete: () -> Void
    @Environment(\.colorScheme) var colorScheme

    private var habitColor: Color {
        switch habit.color {
        case "blue": return .blue
        case "purple": return .purple
        case "pink": return .pink
        case "orange": return .orange
        case "green": return .green
        case "red": return .red
        case "teal": return .teal
        case "indigo": return .indigo
        default: return .blue
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: habit.icon)
                .font(.system(size: 18))
                .foregroundStyle(habitColor)
                .frame(width: 36, height: 36)
                .background(habitColor.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(habit.title)
                    .font(.system(size: 15, weight: .semibold))
                Text("Серия: \(habit.streak) дн. • Всего: \(habit.completedDates.count) выполнений")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(role: .destructive) {
                withAnimation { onDelete() }
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(.red.opacity(0.6))
            }
        }
        .glassCard(padding: 12)
    }
}
