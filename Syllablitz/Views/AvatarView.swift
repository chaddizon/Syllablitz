import SwiftUI
import UIKit

/// A flat-design "rubberhose" character avatar. Two independent axes:
/// Noggin (head shape, color, pattern, ears/mane) and Face (eyes, nose
/// if applicable, mouth) — any Face works on any Noggin.
struct AvatarView: View {
    let config: AvatarConfig
    var size: CGFloat = 96

    @State private var starryTwinkle = false
    @State private var tieDyeRotation: Double = 0
    @State private var firePulse = false
    @State private var flamesFlicker = false
    @State private var propellerSpin: Double = 0

    private static let ink = Color(hex: "#111827")
    private static let animalNogginColors: [String: String] = [
        "wolf": "#D1D5DB",
        "lion": "#FDE68A",
        "penguin": "#111827",
        "seal": "#A8A29E",
    ]

    private var nogginBaseColorHex: String {
        if config.noggin == "starry" { return "#0F172A" }
        if config.noggin == "tiedye" { return "#F8FAFC" }
        if config.noggin == "ember" { return "#7F1D1D" }
        if config.noggin == "checkerboard" { return "#FFFFFF" }
        if config.noggin == "gold" { return "#D4AF37" }
        if let animalHex = Self.animalNogginColors[config.noggin] { return animalHex }
        return (AvatarNoggins.first(where: { $0.id == config.noggin })?.hex) ?? AvatarNoggins[0].hex ?? "#F87171"
    }

    var body: some View {
        ZStack {
            maneBackdrop
            headShape
            nogginPatternLayer
            faceLayer
            accessoryLayer
        }
        .frame(width: size, height: size)
        .onAppear {
            starryTwinkle = true
            firePulse = true
            flamesFlicker = true
            withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                tieDyeRotation = 360
            }
            withAnimation(.linear(duration: 1.8).repeatForever(autoreverses: false)) {
                propellerSpin = 360
            }
        }
    }

    // MARK: - Noggin: head shape

    @ViewBuilder private var maneBackdrop: some View {
        if config.noggin == "lion" {
            Circle()
                .fill(Color(hex: "#C2410C"))
                .overlay(Circle().stroke(Self.ink, lineWidth: size * 0.028))
                .frame(width: size * 0.92, height: size * 0.92)
                .position(x: size * 0.5, y: size * 0.53)
        }
    }

    @ViewBuilder private var headShape: some View {
        if config.noggin == "penguin" {
            Ellipse()
                .fill(Color(hex: nogginBaseColorHex))
                .overlay(Ellipse().stroke(Self.ink, lineWidth: size * 0.028))
                .frame(width: size * 0.68, height: size * 0.82)
                .position(x: size * 0.5, y: size * 0.54)
        } else {
            Circle()
                .fill(Color(hex: nogginBaseColorHex))
                .overlay(Circle().stroke(Self.ink, lineWidth: size * 0.028))
                .frame(width: size * 0.76, height: size * 0.76)
                .position(x: size * 0.5, y: size * 0.53)
        }
    }

    // MARK: - Noggin: pattern/texture decorations

    private var starPositions: [(CGFloat, CGFloat)] {
        [(0.2, 0.28), (0.8, 0.28), (0.16, 0.52), (0.84, 0.52), (0.26, 0.76), (0.74, 0.76)]
    }

    @ViewBuilder private var nogginPatternLayer: some View {
        switch config.noggin {
        case "starry":
            ForEach(0..<starPositions.count, id: \.self) { i in
                let pos = starPositions[i]
                Circle()
                    .fill(Color(hex: i % 2 == 0 ? "#FDE68A" : "#FFFFFF"))
                    .frame(width: size * 0.045, height: size * 0.045)
                    .position(x: size * pos.0, y: size * pos.1)
                    .opacity(starryTwinkle ? 0.2 : 1)
                    .animation(
                        Animation.easeInOut(duration: 0.9).repeatForever(autoreverses: true).delay(Double(i) * 0.18),
                        value: starryTwinkle
                    )
            }
        case "tiedye":
            tieDyeSwirl
        case "ember":
            fireGlow
        case "checkerboard":
            checkerboardPattern
        case "gold":
            goldShine
        case "wolf":
            ZStack { ear(side: -1); ear(side: 1) }
        default:
            EmptyView()
        }
    }

    private var tieDyeRings: [(r: CGFloat, hex: String, dx: CGFloat, dy: CGFloat)] {
        [
            (size * 0.58, "#7C3AED", 0, 0),
            (size * 0.46, "#2DD4BF", size * 0.09, -size * 0.04),
            (size * 0.35, "#A78BFA", -size * 0.06, size * 0.08),
            (size * 0.25, "#5EEAD4", size * 0.08, size * 0.05),
            (size * 0.16, "#8B5CF6", -size * 0.05, -size * 0.06),
            (size * 0.08, "#14B8A6", size * 0.03, size * 0.04),
        ]
    }

    private var tieDyeSwirl: some View {
        ZStack {
            ForEach(0..<tieDyeRings.count, id: \.self) { i in
                let ring = tieDyeRings[i]
                Circle()
                    .fill(Color(hex: ring.hex))
                    .frame(width: ring.r * 2, height: ring.r * 2)
                    .position(x: size * 0.42 + ring.dx, y: size * 0.46 + ring.dy)
            }
        }
        .rotationEffect(.degrees(tieDyeRotation))
        .mask(
            Circle()
                .frame(width: size * 0.76, height: size * 0.76)
                .position(x: size * 0.5, y: size * 0.53)
        )
    }

    private var fireRings: [(r: CGFloat, hex: String)] {
        [(size * 0.55, "#7F1D1D"), (size * 0.44, "#DC2626"), (size * 0.33, "#F97316"), (size * 0.22, "#FB923C")]
    }

    private var flames: [(x: CGFloat, y: CGFloat, hex: String, delay: Double)] {
        [
            (0.22, 0.1, "#FBBF24", 0), (0.38, 0.02, "#F97316", 0.12), (0.5, 0.06, "#FDE047", 0.24),
            (0.62, 0.02, "#EF4444", 0.36), (0.78, 0.1, "#FB923C", 0.48),
        ]
    }

    private var fireGlow: some View {
        ZStack {
            ZStack {
                ForEach(0..<fireRings.count, id: \.self) { i in
                    let ring = fireRings[i]
                    Circle()
                        .fill(Color(hex: ring.hex))
                        .frame(width: ring.r * 2, height: ring.r * 2)
                        .position(x: size * 0.5, y: size * 0.53)
                }
                Circle()
                    .fill(Color(hex: "#FDE047"))
                    .frame(width: size * 0.26, height: size * 0.26)
                    .position(x: size * 0.5, y: size * 0.53)
                    .scaleEffect(firePulse ? 1.08 : 0.92)
                    .opacity(firePulse ? 1 : 0.75)
                    .animation(Animation.easeInOut(duration: 1.3).repeatForever(autoreverses: true), value: firePulse)
            }
            .mask(
                Circle()
                    .frame(width: size * 0.76, height: size * 0.76)
                    .position(x: size * 0.5, y: size * 0.53)
            )
            ForEach(0..<flames.count, id: \.self) { i in
                let f = flames[i]
                FlameShape()
                    .fill(Color(hex: f.hex))
                    .frame(width: size * 0.064, height: size * 0.1)
                    .position(x: size * f.x, y: size * (f.y + 0.05))
                    .scaleEffect(flamesFlicker ? 1.15 : 0.82)
                    .opacity(flamesFlicker ? 1 : 0.55)
                    .animation(
                        Animation.easeInOut(duration: 0.7).repeatForever(autoreverses: true).delay(f.delay),
                        value: flamesFlicker
                    )
            }
        }
    }

    private var checkerboardPattern: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { row in
                ForEach(0..<8, id: \.self) { col in
                    Rectangle()
                        .fill((row + col) % 2 == 0 ? Self.ink : Color.white)
                        .frame(width: size * 0.095, height: size * 0.095)
                        .position(
                            x: size * (0.12 + CGFloat(col) * 0.095) + size * 0.0475,
                            y: size * (0.15 + CGFloat(row) * 0.095) + size * 0.0475
                        )
                }
            }
        }
        .mask(
            Circle()
                .frame(width: size * 0.76, height: size * 0.76)
                .position(x: size * 0.5, y: size * 0.53)
        )
    }

    private var goldRings: [(r: CGFloat, hex: String)] {
        [(size * 0.55, "#8A6A1F"), (size * 0.44, "#D4AF37"), (size * 0.33, "#F1C232"), (size * 0.22, "#FFD966")]
    }

    private var goldShine: some View {
        ZStack {
            ForEach(0..<goldRings.count, id: \.self) { i in
                let ring = goldRings[i]
                Circle()
                    .fill(Color(hex: ring.hex))
                    .frame(width: ring.r * 2, height: ring.r * 2)
                    .position(x: size * 0.5, y: size * 0.53)
            }
            Ellipse()
                .fill(Color(hex: "#FFF8DC"))
                .opacity(0.75)
                .frame(width: size * 0.28, height: size * 0.18)
                .position(x: size * 0.36, y: size * 0.38)
            Ellipse()
                .fill(Color(hex: "#FFF8DC"))
                .opacity(0.35)
                .frame(width: size * 0.16, height: size * 0.1)
                .position(x: size * 0.62, y: size * 0.66)
        }
        .mask(
            Circle()
                .frame(width: size * 0.76, height: size * 0.76)
                .position(x: size * 0.5, y: size * 0.53)
        )
    }

    private func ear(side: CGFloat) -> some View {
        Path { path in
            let tipX = size * (0.5 + side * 0.34)
            let tipY = size * 0.06
            let baseInnerX = size * (0.5 + side * 0.22)
            let baseOuterX = size * (0.5 + side * 0.40)
            let baseY = size * 0.2
            path.move(to: CGPoint(x: tipX, y: tipY))
            path.addLine(to: CGPoint(x: baseOuterX, y: baseY))
            path.addLine(to: CGPoint(x: baseInnerX, y: baseY))
            path.closeSubpath()
        }
        .fill(Color(hex: "#374151"))
        .overlay(
            Path { path in
                let tipX = size * (0.5 + side * 0.34)
                let tipY = size * 0.06
                let baseInnerX = size * (0.5 + side * 0.22)
                let baseOuterX = size * (0.5 + side * 0.40)
                let baseY = size * 0.2
                path.move(to: CGPoint(x: tipX, y: tipY))
                path.addLine(to: CGPoint(x: baseOuterX, y: baseY))
                path.addLine(to: CGPoint(x: baseInnerX, y: baseY))
                path.closeSubpath()
            }
            .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.02, lineJoin: .round))
        )
    }

    // MARK: - Face: eyes, nose (if applicable), mouth — independent of Noggin

    @ViewBuilder private var faceLayer: some View {
        switch config.face {
        case "happy": happyFace
        case "cool": coolFace
        case "surprised": surprisedFace
        case "focused": focusedFace
        case "wolf_face": wolfFace
        case "lion_face": lionFace
        case "penguin_face": penguinFace
        case "seal_face": sealFace
        default: chillFace
        }
    }

    private var chillFace: some View {
        ZStack { eyes(style: .dot); mouth(style: .flat) }
    }

    private var happyFace: some View {
        ZStack { eyes(style: .dot); mouth(style: .smile) }
    }

    private var coolFace: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.02)
                .fill(Self.ink)
                .frame(width: size * 0.42, height: size * 0.09)
                .position(x: size * 0.5, y: size * 0.45)
            mouth(style: .flat)
        }
    }

    private var surprisedFace: some View {
        ZStack { eyes(style: .wide); mouth(style: .open) }
    }

    private var focusedFace: some View {
        ZStack {
            ForEach([-1, 1], id: \.self) { side in
                Capsule()
                    .fill(Self.ink)
                    .frame(width: size * 0.1, height: size * 0.024)
                    .rotationEffect(.degrees(side == -1 ? 12 : -12))
                    .position(x: size * 0.5 + CGFloat(side) * size * 0.15, y: size * 0.32)
            }
            eyes(style: .dot)
            mouth(style: .flat)
        }
    }

    private var wolfFace: some View {
        ZStack {
            Ellipse()
                .fill(Color(hex: "#F9FAFB"))
                .overlay(Ellipse().stroke(Self.ink, lineWidth: size * 0.024))
                .frame(width: size * 0.34, height: size * 0.24)
                .position(x: size * 0.5, y: size * 0.67)
            Circle()
                .fill(Self.ink)
                .frame(width: size * 0.064, height: size * 0.064)
                .position(x: size * 0.5, y: size * 0.63)
            eyes(style: .amber)
        }
    }

    private var lionFace: some View {
        ZStack {
            eyes(style: .dot)
            Ellipse()
                .fill(Color(hex: "#FEF3C7"))
                .overlay(Ellipse().stroke(Self.ink, lineWidth: size * 0.022))
                .frame(width: size * 0.24, height: size * 0.18)
                .position(x: size * 0.5, y: size * 0.64)
            Circle()
                .fill(Self.ink)
                .frame(width: size * 0.056, height: size * 0.056)
                .position(x: size * 0.5, y: size * 0.67)
        }
    }

    private var penguinFace: some View {
        ZStack {
            Ellipse()
                .fill(Color(hex: "#FFFFFF"))
                .overlay(Ellipse().stroke(Self.ink, lineWidth: size * 0.024))
                .frame(width: size * 0.44, height: size * 0.52)
                .position(x: size * 0.5, y: size * 0.58)
            eyes(style: .dot, yOverride: size * 0.46)
            Path { path in
                path.move(to: CGPoint(x: size * 0.43, y: size * 0.6))
                path.addLine(to: CGPoint(x: size * 0.57, y: size * 0.6))
                path.addLine(to: CGPoint(x: size * 0.5, y: size * 0.72))
                path.closeSubpath()
            }
            .fill(Color(hex: "#F97316"))
            .overlay(
                Path { path in
                    path.move(to: CGPoint(x: size * 0.43, y: size * 0.6))
                    path.addLine(to: CGPoint(x: size * 0.57, y: size * 0.6))
                    path.addLine(to: CGPoint(x: size * 0.5, y: size * 0.72))
                    path.closeSubpath()
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.02, lineJoin: .round))
            )
        }
    }

    private var sealFace: some View {
        ZStack {
            eyes(style: .big)
            Ellipse()
                .fill(Self.ink)
                .frame(width: size * 0.064, height: size * 0.048)
                .position(x: size * 0.5, y: size * 0.61)
            whiskers(side: -1)
            whiskers(side: 1)
        }
    }

    private func whiskers(side: CGFloat) -> some View {
        ZStack {
            ForEach(0..<2, id: \.self) { i in
                Path { path in
                    let startX = size * (0.5 + side * 0.3)
                    let y = size * (0.61 + CGFloat(i) * 0.045)
                    path.move(to: CGPoint(x: startX, y: y))
                    path.addQuadCurve(
                        to: CGPoint(x: startX + side * size * 0.18, y: y + size * 0.012),
                        control: CGPoint(x: startX + side * size * 0.09, y: y - size * 0.025)
                    )
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.014, lineCap: .round))
            }
        }
    }

    // MARK: - Shared feature primitives

    private enum EyeStyle { case dot, wide, amber, big }

    private func eyes(style: EyeStyle, yOverride: CGFloat? = nil, pupilColor: Color = AvatarView.ink) -> some View {
        let y = yOverride ?? size * 0.44
        let r: CGFloat
        switch style {
        case .dot: r = size * 0.1
        case .wide: r = size * 0.12
        case .amber: r = size * 0.095
        case .big: r = size * 0.135
        }
        let pupilR = r * 0.42
        return ZStack {
            ForEach([-1, 1], id: \.self) { side -> AnyView in
                let cx = size * 0.5 + CGFloat(side) * size * 0.15
                let pupilCx = cx + CGFloat(side) * pupilR * 0.35
                let pupilCy = y + pupilR * 0.3
                return AnyView(
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .overlay(Circle().stroke(Self.ink, lineWidth: size * 0.02))
                            .frame(width: r * 2, height: r * 2)
                            .position(x: cx, y: y)
                        Circle()
                            .fill(pupilColor)
                            .frame(width: pupilR * 2, height: pupilR * 2)
                            .position(x: pupilCx, y: pupilCy)
                        Circle()
                            .fill(Color.white)
                            .frame(width: pupilR * 0.6, height: pupilR * 0.6)
                            .position(x: pupilCx - pupilR * 0.32, y: pupilCy - pupilR * 0.32)
                    }
                )
            }
        }
    }

    private enum MouthStyle { case flat, smile, open }

    private func mouth(style: MouthStyle) -> some View {
        Group {
            switch style {
            case .flat:
                Capsule()
                    .fill(Self.ink)
                    .frame(width: size * 0.22, height: size * 0.032)
                    .position(x: size * 0.5, y: size * 0.65)
            case .smile:
                Path { path in
                    let midY = size * 0.62, w = size * 0.24
                    path.move(to: CGPoint(x: size * 0.5 - w / 2, y: midY))
                    path.addQuadCurve(
                        to: CGPoint(x: size * 0.5 + w / 2, y: midY),
                        control: CGPoint(x: size * 0.5, y: midY + size * 0.08)
                    )
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.026, lineCap: .round))
            case .open:
                Circle()
                    .fill(Color(hex: "#7C2D12"))
                    .overlay(Circle().stroke(Self.ink, lineWidth: size * 0.02))
                    .frame(width: size * 0.1, height: size * 0.1)
                    .position(x: size * 0.5, y: size * 0.665)
            }
        }
    }

    // MARK: - Accessories

    @ViewBuilder private var accessoryLayer: some View {
        switch config.accessory {
        case "heart_glasses": heartGlassesAccessory
        case "aviators": aviatorsAccessory
        case "round_glasses": roundGlassesAccessory
        case "propeller": propellerAccessory
        case "bandana": bandanaAccessory
        case "crown": crownAccessory
        default: EmptyView()
        }
    }

    private var heartGlassesAccessory: some View {
        ZStack {
            ForEach([-1, 1], id: \.self) { side in
                HeartShape()
                    .fill(Color(hex: "#F43F5E").opacity(0.85))
                    .overlay(HeartShape().stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.02, lineJoin: .round)))
                    .frame(width: size * 0.5, height: size * 0.5)
                    .position(x: size * 0.5 + CGFloat(side) * size * 0.15, y: size * 0.475)
            }
            Capsule()
                .fill(Self.ink)
                .frame(width: size * 0.16, height: size * 0.02)
                .position(x: size * 0.5, y: size * 0.465)
            ForEach([-1, 1], id: \.self) { side in
                Path { path in
                    path.move(to: CGPoint(x: size * 0.5 + CGFloat(side) * size * 0.37, y: size * 0.47))
                    path.addLine(to: CGPoint(x: size * 0.5 + CGFloat(side) * size * 0.49, y: size * 0.44))
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.017, lineCap: .round))
            }
        }
    }

    private var aviatorsAccessory: some View {
        ZStack {
            ForEach([-1, 1], id: \.self) { side in
                Ellipse()
                    .fill(Color(hex: "#7DD3FC").opacity(0.55))
                    .overlay(Ellipse().stroke(Color(hex: "#CA8A04"), lineWidth: size * 0.018))
                    .frame(width: size * 0.28, height: size * 0.32)
                    .position(x: size * 0.5 + CGFloat(side) * size * 0.15, y: size * 0.45)
            }
            Capsule()
                .fill(Color(hex: "#CA8A04"))
                .frame(width: size * 0.14, height: size * 0.014)
                .position(x: size * 0.5, y: size * 0.432)
            ForEach([-1, 1], id: \.self) { side in
                Path { path in
                    path.move(to: CGPoint(x: size * 0.5 + CGFloat(side) * size * 0.29, y: size * 0.44))
                    path.addLine(to: CGPoint(x: size * 0.5 + CGFloat(side) * size * 0.41, y: size * 0.41))
                }
                .stroke(Color(hex: "#CA8A04"), style: StrokeStyle(lineWidth: size * 0.016, lineCap: .round))
            }
        }
    }

    private var roundGlassesAccessory: some View {
        ZStack {
            ForEach([-1, 1], id: \.self) { side in
                Circle()
                    .fill(Color(hex: "#1F2937").opacity(0.9))
                    .overlay(Circle().stroke(Self.ink, lineWidth: size * 0.02))
                    .frame(width: size * 0.32, height: size * 0.32)
                    .position(x: size * 0.5 + CGFloat(side) * size * 0.15, y: size * 0.45)
            }
            Capsule()
                .fill(Self.ink)
                .frame(width: size * 0.12, height: size * 0.016)
                .position(x: size * 0.5, y: size * 0.44)
            ForEach([-1, 1], id: \.self) { side in
                Path { path in
                    path.move(to: CGPoint(x: size * 0.5 + CGFloat(side) * size * 0.31, y: size * 0.45))
                    path.addLine(to: CGPoint(x: size * 0.5 + CGFloat(side) * size * 0.43, y: size * 0.42))
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.018, lineCap: .round))
            }
        }
    }

    private var propellerAccessory: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: size * 0.28, y: size * 0.2))
                path.addQuadCurve(to: CGPoint(x: size * 0.72, y: size * 0.2), control: CGPoint(x: size * 0.5, y: size * 0.02))
                path.addLine(to: CGPoint(x: size * 0.72, y: size * 0.26))
                path.addLine(to: CGPoint(x: size * 0.28, y: size * 0.26))
                path.closeSubpath()
            }
            .fill(Color(hex: "#3B82F6"))
            .overlay(
                Path { path in
                    path.move(to: CGPoint(x: size * 0.28, y: size * 0.2))
                    path.addQuadCurve(to: CGPoint(x: size * 0.72, y: size * 0.2), control: CGPoint(x: size * 0.5, y: size * 0.02))
                    path.addLine(to: CGPoint(x: size * 0.72, y: size * 0.26))
                    path.addLine(to: CGPoint(x: size * 0.28, y: size * 0.26))
                    path.closeSubpath()
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.02, lineJoin: .round))
            )
            Path { path in
                path.move(to: CGPoint(x: size * 0.5, y: size * 0.04))
                path.addLine(to: CGPoint(x: size * 0.58, y: size * 0.22))
                path.addLine(to: CGPoint(x: size * 0.42, y: size * 0.22))
                path.closeSubpath()
            }
            .fill(Color(hex: "#FBBF24").opacity(0.85))
            Rectangle()
                .fill(Color(hex: "#78716C"))
                .frame(width: size * 0.016, height: size * 0.06)
                .position(x: size * 0.5, y: size * -0.02)
            ZStack {
                Capsule()
                    .fill(Color(hex: "#EF4444"))
                    .overlay(Capsule().stroke(Self.ink, lineWidth: size * 0.008))
                    .frame(width: size * 0.18, height: size * 0.024)
                Capsule()
                    .fill(Color(hex: "#3B82F6"))
                    .overlay(Capsule().stroke(Self.ink, lineWidth: size * 0.008))
                    .frame(width: size * 0.024, height: size * 0.18)
            }
            .rotationEffect(.degrees(propellerSpin))
            .position(x: size * 0.5, y: size * -0.02)
            Circle()
                .fill(Color(hex: "#EF4444"))
                .overlay(Circle().stroke(Self.ink, lineWidth: size * 0.01))
                .frame(width: size * 0.04, height: size * 0.04)
                .position(x: size * 0.5, y: size * -0.02)
        }
    }

    private var paisleyMotifs: [(x: CGFloat, y: CGFloat, rot: Double)] {
        [
            (0.32, 0.65, -15), (0.5, 0.68, 25), (0.68, 0.65, -35),
            (0.38, 0.79, 40), (0.62, 0.79, -20), (0.5, 0.89, 10),
        ]
    }

    private var bandanaAccessory: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: size * 0.14, y: size * 0.58))
                path.addQuadCurve(to: CGPoint(x: size * 0.86, y: size * 0.58), control: CGPoint(x: size * 0.5, y: size * 0.46))
                path.addQuadCurve(to: CGPoint(x: size * 0.5, y: size * 0.96), control: CGPoint(x: size * 0.8, y: size * 0.9))
                path.addQuadCurve(to: CGPoint(x: size * 0.14, y: size * 0.58), control: CGPoint(x: size * 0.2, y: size * 0.9))
                path.closeSubpath()
            }
            .fill(Color.white)
            .overlay(
                Path { path in
                    path.move(to: CGPoint(x: size * 0.14, y: size * 0.58))
                    path.addQuadCurve(to: CGPoint(x: size * 0.86, y: size * 0.58), control: CGPoint(x: size * 0.5, y: size * 0.46))
                    path.addQuadCurve(to: CGPoint(x: size * 0.5, y: size * 0.96), control: CGPoint(x: size * 0.8, y: size * 0.9))
                    path.addQuadCurve(to: CGPoint(x: size * 0.14, y: size * 0.58), control: CGPoint(x: size * 0.2, y: size * 0.9))
                    path.closeSubpath()
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.024, lineJoin: .round))
            )
            ForEach(0..<paisleyMotifs.count, id: \.self) { i in
                let m = paisleyMotifs[i]
                PaisleyShape()
                    .fill(Self.ink)
                    .frame(width: size * 0.064, height: size * 0.064)
                    .rotationEffect(.degrees(m.rot))
                    .position(x: size * m.x, y: size * m.y)
            }
            ForEach([-1, 1], id: \.self) { side in
                Path { path in
                    path.move(to: CGPoint(x: size * (0.5 + side * 0.32), y: size * 0.58))
                    path.addLine(to: CGPoint(x: size * (0.5 + side * 0.46), y: size * 0.53))
                }
                .stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.022, lineCap: .round))
            }
        }
    }

    private var crownAccessory: some View {
        let s = Double(size)
        let chordWidth = s * 0.7
        let sagitta = s * 0.08
        let topY = s * 0.04
        let R = (chordWidth * chordWidth / 4 + sagitta * sagitta) / (2 * sagitta)
        let arcCx = s * 0.5, arcCy = topY + R
        let halfAngleDeg = asin((chordWidth / 2) / R) * 180 / Double.pi
        let angleStart = -90 - halfAngleDeg, angleEnd = -90 + halfAngleDeg

        func toXY(_ r: Double, _ deg: Double) -> CGPoint {
            let rad = deg * Double.pi / 180
            return CGPoint(x: CGFloat(arcCx + r * cos(rad)), y: CGFloat(arcCy + r * sin(rad)))
        }

        let spikeCount = 5
        let baseR = R * 0.97
        let innerR = R * 0.88
        let valleyR = R * 1.03
        let extraHeights: [Double] = [s * 0.09, s * 0.15, s * 0.19, s * 0.15, s * 0.09]
        let jewelColors = ["#DC2626", "#2563EB", "#DC2626", "#16A34A", "#DC2626"]

        var points: [CGPoint] = []
        points.append(toXY(baseR, angleStart))
        for i in 0..<spikeCount {
            let t = Double(i) / Double(spikeCount - 1)
            let peakAngle = angleStart + t * (angleEnd - angleStart)
            points.append(toXY(R + extraHeights[i], peakAngle))
            if i < spikeCount - 1 {
                let nextT = (Double(i) + 0.5) / Double(spikeCount - 1)
                let valleyAngle = angleStart + nextT * (angleEnd - angleStart)
                points.append(toXY(valleyR, valleyAngle))
            }
        }
        points.append(toXY(baseR, angleEnd))
        let bottomSteps = 6
        for i in stride(from: bottomSteps, through: 0, by: -1) {
            let t = Double(i) / Double(bottomSteps)
            let angle = angleStart + t * (angleEnd - angleStart)
            points.append(toXY(innerR, angle))
        }

        let crownPath = Path { path in
            path.move(to: points[0])
            for p in points.dropFirst() { path.addLine(to: p) }
            path.closeSubpath()
        }

        return ZStack {
            crownPath.fill(Color(hex: "#FBBF24"))
            crownPath.stroke(Self.ink, style: StrokeStyle(lineWidth: size * 0.022, lineJoin: .round))
            ForEach(0..<extraHeights.count, id: \.self) { i in
                let t = Double(i) / Double(spikeCount - 1)
                let angle = angleStart + t * (angleEnd - angleStart)
                let jewelPoint = toXY(R + extraHeights[i] * 0.55, angle)
                Circle()
                    .fill(Color(hex: jewelColors[i]))
                    .overlay(Circle().stroke(Self.ink, lineWidth: size * 0.008))
                    .frame(width: size * 0.044, height: size * 0.044)
                    .position(jewelPoint)
            }
        }
    }
}

// MARK: - Custom shapes

struct FlameShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width / 2, topY = rect.minY, botY = rect.maxY, midX = rect.midX, midY = (topY + botY) / 2
        path.move(to: CGPoint(x: midX, y: topY))
        path.addQuadCurve(to: CGPoint(x: midX, y: botY), control: CGPoint(x: midX - w, y: midY))
        path.addQuadCurve(to: CGPoint(x: midX, y: topY), control: CGPoint(x: midX + w, y: midY))
        path.closeSubpath()
        return path
    }
}

struct PaisleyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let size = min(rect.width, rect.height) / 2
        let cx = rect.midX, cy = rect.midY
        var path = Path()
        path.move(to: CGPoint(x: cx, y: cy - size))
        path.addQuadCurve(
            to: CGPoint(x: cx + size * 0.4, y: cy + size * 0.6),
            control: CGPoint(x: cx + size * 1.1, y: cy - size * 0.3)
        )
        path.addQuadCurve(
            to: CGPoint(x: cx - size * 0.6, y: cy + size * 0.4),
            control: CGPoint(x: cx, y: cy + size * 1.1)
        )
        path.addQuadCurve(
            to: CGPoint(x: cx - size * 0.2, y: cy - size * 0.35),
            control: CGPoint(x: cx - size * 0.9, y: cy)
        )
        path.addQuadCurve(
            to: CGPoint(x: cx, y: cy - size),
            control: CGPoint(x: cx, y: cy - size * 0.6)
        )
        path.closeSubpath()
        return path
    }
}

struct HeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width / 2
        let cx = rect.midX, cy = rect.midY
        var path = Path()
        path.move(to: CGPoint(x: cx, y: cy + w * 0.3))
        path.addCurve(
            to: CGPoint(x: cx, y: cy - w * 0.5),
            control1: CGPoint(x: cx - w, y: cy - w * 0.4),
            control2: CGPoint(x: cx - w * 0.5, y: cy - w * 1.1)
        )
        path.addCurve(
            to: CGPoint(x: cx, y: cy + w * 0.3),
            control1: CGPoint(x: cx + w * 0.5, y: cy - w * 1.1),
            control2: CGPoint(x: cx + w, y: cy - w * 0.4)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Hex color helper

extension Color {
    init(hex: String) {
        var sanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        sanitized = sanitized.replacingOccurrences(of: "#", with: "")
        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
