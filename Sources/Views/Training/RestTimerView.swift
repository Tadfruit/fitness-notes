import SwiftUI

struct RestTimerView: View {
    let timeRemaining: Int
    let onSkip: () -> Void
    let onAddTime: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("休息时间")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.8))

                ZStack {
                    // 环形进度条
                    Circle()
                        .stroke(Color.white.opacity(0.15), lineWidth: 8)
                        .frame(width: 160, height: 160)

                    Circle()
                        .trim(from: 0, to: CGFloat(timeRemaining) / 90.0)
                        .stroke(Color.orange, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 160, height: 160)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: timeRemaining)

                    Text("\(timeRemaining)")
                        .font(.system(size: 48, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                    + Text("秒")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.7))
                }

                HStack(spacing: 24) {
                    Button(action: onAddTime) {
                        Text("+15秒")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(.white.opacity(0.15), in: Capsule())
                    }

                    Button(action: onSkip) {
                        Text("跳过休息")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.orange, in: Capsule())
                    }
                }
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
            .padding(40)
        }
    }
}
