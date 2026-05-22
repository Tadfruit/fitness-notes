import SwiftUI

struct PaywallView: View {
    @ObservedObject var purchaseManager: PurchaseManager

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 12) {
                Image(systemName: "dumbbell.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.orange)

                Text("健身笔记")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("记录每一次进步")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                Text("14 天试用期已结束")
                    .font(.subheadline)
                    .foregroundStyle(.red)
                    .padding(.top, 4)
            }

            Spacer().frame(height: 40)

            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(icon: "checkmark.circle.fill", text: "无限训练记录，告别纸质笔记本")
                FeatureRow(icon: "checkmark.circle.fill", text: "训练计划模板，推拉腿一键开始")
                FeatureRow(icon: "checkmark.circle.fill", text: "力量趋势图表，进步可视化")
                FeatureRow(icon: "checkmark.circle.fill", text: "1RM估算 + 热身组计算器")
                FeatureRow(icon: "checkmark.circle.fill", text: "智能休息计时器，专注训练")
                FeatureRow(icon: "checkmark.circle.fill", text: "全部训练类型支持（力量/有氧/器械/自重）")
            }
            .padding(.horizontal, 32)

            Spacer()

            VStack(spacing: 16) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("¥38")
                        .font(.system(size: 40, weight: .bold))
                    Text("终身买断")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let error = purchaseManager.purchaseError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Button {
                    if let product = purchaseManager.products.first {
                        Task {
                            await purchaseManager.purchase(product)
                        }
                    }
                } label: {
                    if purchaseManager.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("终身购买")
                            .font(.headline)
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.orange, in: RoundedRectangle(cornerRadius: 12))
                .disabled(purchaseManager.isLoading || purchaseManager.products.isEmpty)

                Button {
                    Task {
                        await purchaseManager.restorePurchases()
                    }
                } label: {
                    Text("恢复购买")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                #if DEBUG
                Button {
                    purchaseManager.debugUnlock()
                } label: {
                    Text("调试模式：跳过购买")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                .padding(.top, 8)
                #endif
            }
            .padding(.horizontal, 32)

            Spacer().frame(height: 40)
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.orange)
            Text(text)
                .font(.subheadline)
        }
    }
}
