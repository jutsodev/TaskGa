import SwiftUI

struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
    let description: String
    let color: Color
    let bgColor: Color
}

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0
    @State private var animateIcon = false
    @State private var animateText = false

    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "hand.wave.fill",
            title: "Добро пожаловать\nв Focus Flow",
            subtitle: "Твой умный ежедневник",
            description: "Организуй свои задачи, цели и привычки в одном красивом приложении. Достигай большего каждый день.",
            color: .blue,
            bgColor: Color.blue.opacity(0.12)
        ),
        OnboardingPage(
            icon: "checkmark.circle.fill",
            title: "Задачи\nпо шагам",
            subtitle: "Разбивай цели на этапы",
            description: "Создавай задачи с подзадачами, устанавливай приоритеты и отслеживай прогресс в реальном времени.",
            color: .purple,
            bgColor: Color.purple.opacity(0.12)
        ),
        OnboardingPage(
            icon: "timer",
            title: "Pomodoro\nтаймер",
            subtitle: "Фокусируйся и отдыхай",
            description: "Встроенный таймер Pomodoro поможет тебе работать в ритме: 25 минут концентрации, затем короткий перерыв.",
            color: .orange,
            bgColor: Color.orange.opacity(0.12)
        ),
        OnboardingPage(
            icon: "flame.fill",
            title: "Привычки\nи цели",
            subtitle: "Строй лучшую версию себя",
            description: "Отслеживай ежедневные привычки, следи за своей серией дней и наблюдай как маленькие шаги дают большой результат.",
            color: .pink,
            bgColor: Color.pink.opacity(0.12)
        ),
        OnboardingPage(
            icon: "chart.bar.fill",
            title: "Статистика\nи прогресс",
            subtitle: "Видь своё развитие",
            description: "Наглядная статистика покажет твой прогресс за неделю и месяц. Ты увидишь насколько продуктивным становишься.",
            color: .green,
            bgColor: Color.green.opacity(0.12)
        )
    ]

    var body: some View {
        ZStack {
            LiquidGlassBackground()

            AnimatedBlob(color: pages[currentPage].color, size: 350)
                .offset(x: -80, y: -150)
                .animation(.easeInOut(duration: 0.5), value: currentPage)

            AnimatedBlob(color: pages[currentPage].color.opacity(0.6), size: 250)
                .offset(x: 120, y: 200)
                .animation(.easeInOut(duration: 0.5), value: currentPage)

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button("Пропустить") {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                hasSeenOnboarding = true
                            }
                        }
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.trailing, 20)
                        .padding(.top, 8)
                    }
                }

                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index], isActive: currentPage == index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.5, dampingFraction: 0.85), value: currentPage)

                VStack(spacing: 28) {
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Capsule()
                                .fill(currentPage == index ? pages[currentPage].color : Color.gray.opacity(0.3))
                                .frame(width: currentPage == index ? 28 : 8, height: 8)
                                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPage)
                        }
                    }

                    HStack(spacing: 12) {
                        if currentPage > 0 {
                            Button(action: {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    currentPage -= 1
                                }
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 16, weight: .semibold))
                                    Text("Назад")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .buttonStyle(GlassButton(color: pages[currentPage].color))
                        }

                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                if currentPage < pages.count - 1 {
                                    currentPage += 1
                                } else {
                                    hasSeenOnboarding = true
                                }
                            }
                        }) {
                            HStack(spacing: 8) {
                                Text(currentPage < pages.count - 1 ? "Далее" : "Начать")
                                    .font(.system(size: 17, weight: .bold))
                                Image(systemName: currentPage < pages.count - 1 ? "chevron.right" : "checkmark")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(GlassButton(color: pages[currentPage].color, isProminent: true))
                        .frame(maxWidth: currentPage > 0 ? .none : .infinity)
                    }
                    .padding(.horizontal, 24)

                    Text("\(currentPage + 1) / \(pages.count)")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.tertiary)
                }
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isActive: Bool

    @State private var iconScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0
    @State private var iconRotation: Double = -15

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .fill(page.bgColor)
                    .frame(width: 160, height: 160)
                    .blur(radius: 20)

                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 130, height: 130)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.8), page.color.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: page.color.opacity(0.3), radius: 25, x: 0, y: 10)

                Image(systemName: page.icon)
                    .font(.system(size: 54, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [page.color, page.color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: page.color.opacity(0.4), radius: 10)
            }
            .scaleEffect(iconScale)
            .rotationEffect(.degrees(iconRotation))

            Spacer().frame(height: 48)

            VStack(spacing: 12) {
                Text(page.title)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text(page.subtitle)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(page.color)

                Spacer().frame(height: 4)

                Text(page.description)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, 32)
            }
            .opacity(textOpacity)

            Spacer()
        }
        .onAppear {
            if isActive { triggerAnimation() }
        }
        .onChange(of: isActive) { _, newVal in
            if newVal { triggerAnimation() }
        }
    }

    private func triggerAnimation() {
        iconScale = 0.5
        iconRotation = -15
        textOpacity = 0
        withAnimation(.spring(response: 0.6, dampingFraction: 0.65)) {
            iconScale = 1.0
            iconRotation = 0
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.15)) {
            textOpacity = 1.0
        }
    }
}
