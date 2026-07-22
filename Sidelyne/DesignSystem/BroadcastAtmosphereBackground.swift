import SwiftUI

/// Screen-sized broadcast atmosphere. Never uses an unconstrained Image in a ZStack
/// (large bitmaps with scaledToFill inflate layout and shove content off-screen).
struct BroadcastAtmosphereBackground: View {
    var intensity: Double = 1

    var body: some View {
        GeometryReader { geo in
            ZStack {
                AppColor.background

                LinearGradient(
                    colors: [
                        AppColor.cyan.opacity(0.12 * intensity),
                        .clear,
                        AppColor.accent.opacity(0.10 * intensity)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Soft floodlight cones
                ForEach([-0.28, 0.0, 0.28], id: \.self) { offset in
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppColor.accent.opacity(0.16 * intensity),
                                    AppColor.accent.opacity(0.04 * intensity),
                                    .clear
                                ],
                                center: .top,
                                startRadius: 8,
                                endRadius: geo.size.height * 0.55
                            )
                        )
                        .frame(width: geo.size.width * 0.42, height: geo.size.height * 0.9)
                        .position(
                            x: geo.size.width * (0.5 + offset),
                            y: geo.size.height * 0.28
                        )
                        .blur(radius: 18)
                }

                // Subtle LED grid
                Canvas { context, size in
                    let step: CGFloat = 28
                    var path = Path()
                    stride(from: 0, through: size.width, by: step).forEach { x in
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    stride(from: 0, through: size.height, by: step).forEach { y in
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    context.stroke(
                        path,
                        with: .color(AppColor.cyan.opacity(0.05 * intensity)),
                        lineWidth: 1
                    )
                }

                // Bottom ticker bar glow
                VStack {
                    Spacer()
                    LinearGradient(
                        colors: [AppColor.cyan.opacity(0.18 * intensity), .clear],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                    .frame(height: 90)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
