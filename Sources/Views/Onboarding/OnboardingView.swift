import SwiftUI

struct OnboardingView: View {
    @Binding var hasLaunchedBefore: Bool
    @State private var currentPage = 0

    private let pages: [(title: String, subtitle: String, icon: String)] = [
        ("记录每一次训练", "轻松记录组数、次数、重量\n支持力量、有氧、器械、自重所有类型", "dumbbell.fill"),
        ("追踪力量增长", "可视化图表展示你的进步\n1RM估算和力量趋势一目了然", "chart.line.uptrend.xyaxis"),
        ("训练计划模板", "创建你的专属训练计划\n推拉腿、五分化一键开始", "list.bullet.clipboard.fill"),
        ("专注训练", "智能休息计时器\n每组完成自动倒计时，训练不中断", "timer")
    ]

    var body: some View {
        VStack {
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

            Button {
                hasLaunchedBefore = true
            } label: {
                Text(currentPage == pages.count - 1 ? "开始使用" : "跳过")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
}
