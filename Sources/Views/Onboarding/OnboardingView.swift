import SwiftUI

struct OnboardingView: View {
    @Binding var hasLaunchedBefore: Bool
    @State private var currentPage = 0
    @State private var disclaimerAccepted = false

    private let pages: [(title: String, subtitle: String, icon: String)] = [
        ("记录每一次训练", "轻松记录组数、次数、重量\n支持力量、有氧、器械、自重所有类型", "dumbbell.fill"),
        ("追踪力量增长", "可视化图表展示你的进步\n1RM估算和力量趋势一目了然", "chart.line.uptrend.xyaxis"),
        ("训练计划模板", "创建你的专属训练计划\n推拉腿、五分化一键开始", "list.bullet.clipboard.fill"),
        ("专注训练", "智能休息计时器\n每组完成自动倒计时，训练不中断", "timer")
    ]

    var body: some View {
        VStack {
            if currentPage < pages.count {
                // 功能介绍页
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        VStack(spacing: 24) {
                            Image(systemName: pages[index].icon)
                                .font(.system(size: 80))
                                .foregroundStyle(.orange)

                            Text(pages[index].title)
                                .font(.title)
                                .fontWeight(.bold)

                            Text(pages[index].subtitle)
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .padding(.horizontal, 40)
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                HStack {
                    Button("跳过") {
                        currentPage = pages.count
                    }
                    .foregroundStyle(.secondary)

                    Spacer()

                    Button {
                        withAnimation {
                            currentPage = min(currentPage + 1, pages.count)
                        }
                    } label: {
                        Text("继续")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(Color.orange, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            } else {
                // 免责声明页
                DisclaimerView(
                    disclaimerAccepted: $disclaimerAccepted,
                    hasLaunchedBefore: $hasLaunchedBefore
                )
            }
        }
    }
}

// MARK: - Disclaimer

private struct DisclaimerView: View {
    @Binding var disclaimerAccepted: Bool
    @Binding var hasLaunchedBefore: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.orange)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)

                Text("健康与数据声明")
                    .font(.title2)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 16) {
                    DisclaimerItem(
                        title: "非医疗建议",
                        content: "本 App 仅用于记录和追踪训练数据，不提供医疗诊断、治疗或健康建议。在开始任何新的训练计划前，请咨询专业医生。"
                    )
                    DisclaimerItem(
                        title: "数据准确性",
                        content: "1RM 估算和热身重量计算基于公开的运动科学公式（Epley、Brzycki、Lombardi），仅供参考。实际训练重量请根据自身情况调整。"
                    )
                    DisclaimerItem(
                        title: "数据隐私",
                        content: "所有训练数据仅存储在您的设备本地，不会上传至任何服务器。我们不会收集、分享或出售您的任何个人数据。"
                    )
                    DisclaimerItem(
                        title: "数据安全",
                        content: "健康与健身数据不会被用于广告、营销或数据挖掘目的。您可以在设置中随时导出或删除所有数据。"
                    )
                }

                VStack(spacing: 12) {
                    Button {
                        disclaimerAccepted.toggle()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: disclaimerAccepted ? "checkmark.square.fill" : "square")
                                .font(.title3)
                                .foregroundStyle(disclaimerAccepted ? .orange : .secondary)
                            Text("我已阅读并理解上述声明")
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                        }
                    }
                    .buttonStyle(.plain)

                    Button {
                        hasLaunchedBefore = true
                    } label: {
                        Text("开始使用")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                disclaimerAccepted ? Color.orange : Color.gray,
                                in: RoundedRectangle(cornerRadius: 12)
                            )
                    }
                    .disabled(!disclaimerAccepted)
                }
                .padding(.top, 8)
            }
            .padding(32)
        }
    }
}

private struct DisclaimerItem: View {
    let title: String
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
            Text(content)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineSpacing(2)
        }
    }
}
