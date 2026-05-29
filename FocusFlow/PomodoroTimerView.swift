import SwiftUI

enum TimerMode {
    case work, shortBreak, longBreak

    var label: String {
        switch self {
        case .work: return "Фокус"
        case .shortBreak: return "Короткий перерыв"
        case .longBreak: return "Длинный перерыв"
        }
    }

    var duration: Int {
        switch self {
        case .work: return 25 * 60
        case .shortBreak: return 5 * 60
        case .longBreak: return 15 * 60
        }
    }

    var color: Color {
        switch self {
        case .work: return .orange
        case .shortBreak: return .green
        case .longBreak: return .blue
        }
    }

    var icon: String {
        switch self {
        case .work: return "brain.head.profile"
        case .shortBreak: return "cup.and.saucer.fill"
        case .longBreak: return "figure.walk"
        }
    }
}

struct PomodoroTimerView: View {
    @State private var mode: TimerMode = .work
    @State private var timeLeft: Int = TimerMode.work.duration
    @State private var isRunning = false
    @State private var completedPomodoros = 0
    @State private var timer: Timer? = nil
    @State private var ringAngle: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @EnvironmentObject var store: TaskStore

    var progress: Double {
        1.0 - Double(timeLeft) / Double(mode.duration)
    }

    var timeString: String {
        let m = timeLeft / 60
        let s = timeLeft % 60
        return String(format: "%02d:%02d", m, s)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidGlassBackground()
                AnimatedBlob(color: mode.color, size: 350).offset(x: 80, y: -200)
                AnimatedBlob(color: mode.color.opacity(0.5), size: 200).offset(x: -100, y: 200)

                VStack(spacing: 32) {
                    modeSelector

                    Spacer()

                    timerRing

                    Spacer()

                    controls

                    pomodoroTracker

                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 100)
            }
            .navigationTitle("Таймер")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var modeSelector: some View {
        HStack(spacing: 8) {
            ForEach([TimerMode.work, .shortBreak, .longBreak], id: \.label) { m in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        switchMode(m)
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: m.icon)
                            .font(.system(size: 12))
                        Text(m.label)
                            .font(.system(size: 12, weight: .semibold))
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(mode.label == m.label ? m.color.opacity(0.2) : Color.secondary.opacity(0.1))
                            .overlay(
                                Capsule()
                                    .stroke(mode.label == m.label ? m.color.opacity(0.5) : Color.clear, lineWidth: 1)
                            )
                    )
                    .foregroundStyle(mode.label == m.label ? m.color : .secondary)
                }
            }
        }
        .padding(.top, 8)
    }

    private var timerRing: some View {
        ZStack {
            Circle()
                .fill(mode.color.opacity(0.06))
                .frame(width: 280, height: 280)
                .blur(radius: 30)
                .scaleEffect(pulseScale)

            Circle()
                .stroke(mode.color.opacity(0.12), lineWidth: 18)
                .frame(width: 240, height: 240)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [mode.color.opacity(0.5), mode.color]),
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .frame(width: 240, height: 240)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 1), value: progress)

            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 200, height: 200)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.6), mode.color.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: mode.color.opacity(0.2), radius: 20, x: 0, y: 8)

            VStack(spacing: 6) {
                Image(systemName: mode.icon)
                    .font(.system(size: 22))
                    .foregroundStyle(mode.color)
                Text(timeString)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                Text(mode.label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var controls: some View {
        HStack(spacing: 20) {
            Button {
                withAnimation(.spring(response: 0.3)) {
                    resetTimer()
                }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(mode.color)
            }
            .buttonStyle(GlassCircleButton(size: 56, color: mode.color))

            Button {
                withAnimation(.spring(response: 0.3)) {
                    toggleTimer()
                }
            } label: {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 72, height: 72)
                    .background(
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [mode.color, mode.color.opacity(0.75)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            Circle()
                                .stroke(Color.white.opacity(0.35), lineWidth: 1)
                        }
                        .shadow(color: mode.color.opacity(0.5), radius: 16, x: 0, y: 6)
                    )
            }
            .scaleEffect(isRunning ? 1.05 : 1.0)

            Button {
                withAnimation(.spring(response: 0.3)) {
                    skipSession()
                }
            } label: {
                Image(systemName: "forward.end.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(mode.color)
            }
            .buttonStyle(GlassCircleButton(size: 56, color: mode.color))
        }
    }

    private var pomodoroTracker: some View {
        VStack(spacing: 12) {
            Text("Сеансов выполнено: \(completedPomodoros)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach(0..<8, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 5)
                        .fill(i < completedPomodoros ? mode.color : Color.secondary.opacity(0.15))
                        .frame(width: 28, height: 10)
                        .animation(.spring(response: 0.3).delay(Double(i) * 0.04), value: completedPomodoros)
                }
            }
        }
        .glassCard(padding: 16)
    }

    private func toggleTimer() {
        if isRunning {
            timer?.invalidate()
            timer = nil
            isRunning = false
            withAnimation(.easeInOut(duration: 1.5).repeatForever()) {
                pulseScale = 1.0
            }
        } else {
            isRunning = true
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulseScale = 1.06
            }
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if timeLeft > 0 {
                    timeLeft -= 1
                } else {
                    completeSession()
                }
            }
        }
    }

    private func resetTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        pulseScale = 1.0
        timeLeft = mode.duration
    }

    private func skipSession() {
        completeSession()
    }

    private func completeSession() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        pulseScale = 1.0
        if mode == .work {
            completedPomodoros += 1
            mode = completedPomodoros % 4 == 0 ? .longBreak : .shortBreak
        } else {
            mode = .work
        }
        timeLeft = mode.duration
    }

    private func switchMode(_ newMode: TimerMode) {
        timer?.invalidate()
        timer = nil
        isRunning = false
        pulseScale = 1.0
        mode = newMode
        timeLeft = newMode.duration
    }
}
