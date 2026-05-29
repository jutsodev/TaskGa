import SwiftUI

struct LiquidGlassBackground: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            if colorScheme == .dark {
                Color.black
            } else {
                Color(red: 0.96, green: 0.96, blue: 0.98)
            }
            RadialGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.15),
                    Color.purple.opacity(0.08),
                    Color.clear
                ]),
                center: .topLeading,
                startRadius: 0,
                endRadius: 600
            )
            RadialGradient(
                gradient: Gradient(colors: [
                    Color.pink.opacity(0.10),
                    Color.orange.opacity(0.06),
                    Color.clear
                ]),
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 500
            )
        }
        .ignoresSafeArea()
    }
}

struct GlassCard: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(colorScheme == .dark
                            ? Color.white.opacity(0.07)
                            : Color.white.opacity(0.75))
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(colorScheme == .dark ? 0.25 : 0.9),
                                    Color.white.opacity(colorScheme == .dark ? 0.05 : 0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.4 : 0.08), radius: 16, x: 0, y: 8)
            )
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct GlassButton: ButtonStyle {
    @Environment(\.colorScheme) var colorScheme
    var color: Color = .blue
    var isProminent: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 13)
            .background(
                ZStack {
                    if isProminent {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [color, color.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(colorScheme == .dark
                                ? Color.white.opacity(0.1)
                                : color.opacity(0.12))
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.5),
                                        color.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                }
            )
            .foregroundStyle(isProminent ? .white : color)
            .shadow(color: isProminent ? color.opacity(0.4) : Color.clear, radius: 10, x: 0, y: 5)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct GlassCircleButton: ButtonStyle {
    @Environment(\.colorScheme) var colorScheme
    var size: CGFloat = 52
    var color: Color = .blue

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: size, height: size)
            .background(
                ZStack {
                    Circle()
                        .fill(colorScheme == .dark
                            ? Color.white.opacity(0.12)
                            : color.opacity(0.13))
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.6), color.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .shadow(color: color.opacity(0.25), radius: 10, x: 0, y: 5)
            )
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

struct LiquidProgressBar: View {
    var progress: Double
    var color: Color = .blue
    var height: CGFloat = 8

    @State private var animatedProgress: Double = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(Color.gray.opacity(0.15))
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * animatedProgress)
                    .shadow(color: color.opacity(0.4), radius: 4, x: 0, y: 2)
            }
        }
        .frame(height: height)
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newVal in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                animatedProgress = newVal
            }
        }
    }
}

struct FloatingBlobShape: Shape {
    var phase: Double

    var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height) * 0.4
        let points = 8
        path.move(to: CGPoint(x: cx + r, y: cy))
        for i in 0..<points {
            let angle = Double(i) / Double(points) * .pi * 2
            let noise = sin(angle * 3 + phase) * 0.18 + 1.0
            let x = cx + r * noise * cos(angle)
            let y = cy + r * noise * sin(angle)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.closeSubpath()
        return path
    }
}

struct AnimatedBlob: View {
    @State private var phase: Double = 0
    var color: Color
    var size: CGFloat = 200

    var body: some View {
        FloatingBlobShape(phase: phase)
            .fill(color.opacity(0.15))
            .blur(radius: 20)
            .frame(width: size, height: size)
            .onAppear {
                withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                    phase = .pi * 2
                }
            }
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 20, padding: CGFloat = 16) -> some View {
        self.modifier(GlassCard(cornerRadius: cornerRadius, padding: padding))
    }
}
