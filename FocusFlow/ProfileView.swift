import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var store: TaskStore
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding = true
    @AppStorage("userName") var userName = ""
    @AppStorage("userEmoji") var userEmoji = "🧑‍💻"
    @State private var showOrderModal = false
    @State private var showEditName = false
    @State private var editNameText = ""
    @Environment(\.colorScheme) var colorScheme

    let emojiOptions = ["🧑‍💻","🎯","🚀","🦁","🐉","⚡","🌟","🔥","💎","🎨","🏆","🦊"]

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                AnimatedBlob(color: .purple, size: 300).offset(x: -80, y: -180)
                AnimatedBlob(color: .blue, size: 200).offset(x: 130, y: 150)

                ScrollView {
                    VStack(spacing: 20) {
                        userCard
                        statsSection
                        settingsSection
                        developerSection
                        resetSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 120)
                }
            }
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showOrderModal) {
            OrderModalView()
        }
        .sheet(isPresented: $showEditName) {
            editNameSheet
        }
    }

    private var userCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 90, height: 90)
                    .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 2))
                    .shadow(color: .purple.opacity(0.3), radius: 16)
                Text(userEmoji)
                    .font(.system(size: 44))
            }

            VStack(spacing: 4) {
                Text(userName.isEmpty ? "Пользователь" : userName)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text("Focus Flow")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(emojiOptions, id: \.self) { em in
                        Button {
                            withAnimation { userEmoji = em }
                        } label: {
                            Text(em)
                                .font(.system(size: 26))
                                .frame(width: 44, height: 44)
                                .background(
                                    Circle()
                                        .fill(userEmoji == em ? Color.purple.opacity(0.2) : Color.secondary.opacity(0.08))
                                        .overlay(Circle().stroke(userEmoji == em ? Color.purple.opacity(0.5) : Color.clear, lineWidth: 1.5))
                                )
                        }
                    }
                }
                .padding(.horizontal, 4)
            }

            Button {
                editNameText = userName
                showEditName = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "pencil")
                        .font(.system(size: 13))
                    Text("Изменить имя")
                        .font(.system(size: 14, weight: .medium))
                }
            }
            .buttonStyle(GlassButton(color: .purple))
        }
        .glassCard()
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Моя статистика", icon: "chart.bar.fill", color: .blue)

            HStack(spacing: 12) {
                StatCard(value: "\(store.tasks.count)", label: "Всего задач", icon: "list.bullet", color: .blue)
                StatCard(value: "\(store.totalCompleted)", label: "Выполнено", icon: "checkmark.circle.fill", color: .green)
                StatCard(value: "\(store.habits.count)", label: "Привычек", icon: "flame.fill", color: .orange)
            }

            let maxStreak = store.habits.map { $0.streak }.max() ?? 0
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(Int(store.weeklyProgress * 100))%")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.purple)
                    Text("За неделю")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                Divider().frame(height: 40)
                VStack(spacing: 4) {
                    Text("\(maxStreak)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.orange)
                    Text("Лучший стрик")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                Divider().frame(height: 40)
                VStack(spacing: 4) {
                    Text("\(store.dailyGoals.filter { $0.isCompleted }.count)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.pink)
                    Text("Целей сделано")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .glassCard(padding: 16)
        }
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Настройки", icon: "gearshape.fill", color: .gray)

            VStack(spacing: 2) {
                settingsRow(icon: "arrow.counterclockwise.circle.fill", title: "Пройти онбординг снова", color: .blue) {
                    hasSeenOnboarding = false
                }
            }
            .glassCard(padding: 4)
        }
    }

    private var developerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Разработчик", icon: "hammer.fill", color: .indigo)

            VStack(spacing: 12) {
                developerCard

                VStack(spacing: 8) {
                    socialLink(
                        icon: "paperplane.fill",
                        title: "Telegram",
                        subtitle: "@slehes",
                        color: Color(red: 0.2, green: 0.6, blue: 0.86),
                        url: "https://t.me/slehes"
                    )
                    socialLink(
                        icon: "paperplane.circle.fill",
                        title: "Telegram канал",
                        subtitle: "@slehesQ",
                        color: Color(red: 0.2, green: 0.6, blue: 0.86).opacity(0.8),
                        url: "https://t.me/slehesQ"
                    )
                    socialLink(
                        icon: "chevron.left.forwardslash.chevron.right",
                        title: "GitHub",
                        subtitle: "jutsodev",
                        color: colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.1),
                        url: "https://github.com/jutsodev"
                    )
                }

                Button {
                    showOrderModal = true
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(
                                    LinearGradient(
                                        colors: [.purple, .blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 40, height: 40)
                            Image(systemName: "briefcase.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(.white)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Заказать разработку")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.primary)
                            Text("Приложение, бот, сайт")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(
                                LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                    }
                    .padding(14)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.purple.opacity(0.12), Color.blue.opacity(0.08)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.purple.opacity(0.4), Color.blue.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                        }
                        .shadow(color: .purple.opacity(0.15), radius: 12, x: 0, y: 6)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var developerCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                Text("S")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .shadow(color: .purple.opacity(0.4), radius: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text("slehes")
                    .font(.system(size: 17, weight: .bold))
                Text("iOS & Telegram Bot разработчик")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.blue)
                        .font(.system(size: 12))
                    Text("Верифицированный разработчик")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.blue)
                }
            }
            Spacer()
        }
        .glassCard(padding: 14)
    }

    private var resetSection: some View {
        Button(role: .destructive) {
            UserDefaults.standard.removeObject(forKey: "focusflow_tasks")
            UserDefaults.standard.removeObject(forKey: "focusflow_goals")
            UserDefaults.standard.removeObject(forKey: "focusflow_habits")
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "trash.fill")
                Text("Сбросить все данные")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(.red)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func socialLink(icon: String, title: String, subtitle: String, color: Color, url: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundStyle(color)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(color.opacity(0.15), lineWidth: 1)
            )
        }
    }

    private func settingsRow(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
                    .frame(width: 36)
                Text(title)
                    .font(.system(size: 15))
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
        }
    }

    private var editNameSheet: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                VStack(spacing: 20) {
                    TextField("Твоё имя", text: $editNameText)
                        .font(.system(size: 18))
                        .padding(14)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))

                    Button("Сохранить") {
                        userName = editNameText
                        showEditName = false
                    }
                    .buttonStyle(GlassButton(color: .purple, isProminent: true))
                    .frame(maxWidth: .infinity)
                    Spacer()
                }
                .padding(24)
            }
            .navigationTitle("Изменить имя")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { showEditName = false }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationCornerRadius(28)
    }
}

struct OrderModalView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @State private var selectedService = 0

    let services = [
        ("iphone", "iOS приложение", "Нативное Swift приложение с современным дизайном"),
        ("paperplane.fill", "Telegram бот", "Умный бот с AI, платежами и аналитикой"),
        ("globe", "Веб-сайт", "Лендинг, интернет-магазин или веб-приложение")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                AnimatedBlob(color: .purple, size: 300).offset(x: 100, y: -200)

                ScrollView {
                    VStack(spacing: 24) {
                        headerBlock
                        aboutBlock
                        servicesBlock
                        projectsBlock
                        contactBlock
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Заказать разработку")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть") { dismiss() }
                }
            }
        }
        .presentationCornerRadius(32)
    }

    private var headerBlock: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: .purple.opacity(0.4), radius: 20)
                Text("S")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 6) {
                Text("slehes")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                Text("Full-Stack разработчик")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.secondary)

                HStack(spacing: 6) {
                    ForEach(["iOS", "Telegram", "Web"], id: \.self) { tag in
                        Text(tag)
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                LinearGradient(colors: [.purple.opacity(0.2), .blue.opacity(0.15)], startPoint: .leading, endPoint: .trailing),
                                in: Capsule()
                            )
                            .foregroundStyle(.purple)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    private var aboutBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "person.fill")
                    .foregroundStyle(.purple)
                Text("О разработчике")
                    .font(.system(size: 17, weight: .bold))
            }
            Text("""
Привет! Меня зовут slehes, и я занимаюсь разработкой мобильных приложений, Telegram-ботов и веб-сайтов уже более 2 лет. За это время я создал десятки проектов для клиентов из разных сфер: от стартапов до крупных бизнесов.

Я специализируюсь на создании продуктов с красивым дизайном и продуманным UX, которые не просто работают, но и приносят реальную ценность пользователям. Каждый проект — это моя личная работа с полной отдачей и вниманием к деталям. Я всегда открыт к новым идеям и нестандартным задачам.
""")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .glassCard()
    }

    private var servicesBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.orange)
                Text("Услуги")
                    .font(.system(size: 17, weight: .bold))
            }

            ForEach(Array(services.enumerated()), id: \.offset) { _, service in
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(
                                    colors: [.purple.opacity(0.2), .blue.opacity(0.15)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 42, height: 42)
                        Image(systemName: service.0)
                            .font(.system(size: 18))
                            .foregroundStyle(.purple)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(service.1)
                            .font(.system(size: 15, weight: .semibold))
                        Text(service.2)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .glassCard()
    }

    private var projectsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "folder.fill")
                    .foregroundStyle(.blue)
                Text("Проекты")
                    .font(.system(size: 17, weight: .bold))
            }

            let projects: [(String, String, String, Color)] = [
                ("Focus Flow", "Умный планировщик задач и ежедневник для iOS", "checkmark.circle.fill", .green),
                ("TG Боты", "Автоматизация бизнес-процессов через Telegram", "paperplane.fill", .blue),
                ("Web Apps", "Современные веб-приложения и лендинги", "globe", .purple)
            ]

            ForEach(projects, id: \.0) { project in
                HStack(spacing: 12) {
                    Image(systemName: project.2)
                        .font(.system(size: 20))
                        .foregroundStyle(project.3)
                        .frame(width: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(project.0)
                            .font(.system(size: 14, weight: .semibold))
                        Text(project.1)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                if project.0 != projects.last?.0 { Divider().opacity(0.4) }
            }
        }
        .glassCard()
    }

    private var contactBlock: some View {
        VStack(spacing: 12) {
            Text("Связаться со мной")
                .font(.system(size: 17, weight: .bold))

            Link(destination: URL(string: "https://t.me/slehes")!) {
                HStack(spacing: 12) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.2, green: 0.6, blue: 0.86), Color(red: 0.1, green: 0.5, blue: 0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                        .shadow(color: Color(red: 0.2, green: 0.6, blue: 0.86).opacity(0.5), radius: 8)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Написать в Telegram")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.primary)
                        Text("Отвечаю в течение часа")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(red: 0.2, green: 0.6, blue: 0.86).opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(red: 0.2, green: 0.6, blue: 0.86).opacity(0.3), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(.plain)
        }
        .glassCard()
    }
}
