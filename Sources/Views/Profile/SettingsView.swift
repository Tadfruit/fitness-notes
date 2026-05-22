import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var purchaseManager: PurchaseManager
    @AppStorage("defaultRestTime") private var defaultRestTime = 90
    @AppStorage("useKg") private var useKg = true
    @AppStorage("soundEnabled") private var soundEnabled = true
    @AppStorage("hapticEnabled") private var hapticEnabled = true

    var body: some View {
        List {
            // 训练设置
            Section("训练设置") {
                Picker("默认休息时间", selection: $defaultRestTime) {
                    Text("60 秒").tag(60)
                    Text("90 秒").tag(90)
                    Text("120 秒").tag(120)
                    Text("180 秒").tag(180)
                }

                Picker("重量单位", selection: $useKg) {
                    Text("千克 (kg)").tag(true)
                    Text("磅 (lb)").tag(false)
                }

                Toggle("计时器音效", isOn: $soundEnabled)
                Toggle("触觉反馈", isOn: $hapticEnabled)
            }

            // 数据管理
            Section("数据") {
                Button("导出训练数据") {}

                Button("删除所有数据", role: .destructive) {}
            }

            // 购买
            Section("购买") {
                if !purchaseManager.isPurchased {
                    Text("状态：试用中")
                        .foregroundStyle(.orange)

                    Button("恢复购买") {
                        Task { await purchaseManager.restorePurchases() }
                    }
                } else {
                    Text("状态：已购买（终身）")
                        .foregroundStyle(.green)

                    Button("恢复购买") {
                        Task { await purchaseManager.restorePurchases() }
                    }
                    .foregroundStyle(.secondary)
                }
            }

            // 法律与合规
            Section("法律与合规") {
                NavigationLink("隐私政策") {
                    PrivacyPolicyView()
                }
                NavigationLink("免责声明") {
                    DisclaimerDetailView()
                }
                NavigationLink("联系我们") {
                    ContactView()
                }
            }

            // 关于
            Section("关于") {
                HStack {
                    Text("版本")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("我的")
    }
}

// MARK: - Privacy Policy

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("隐私政策")
                    .font(.title)
                    .fontWeight(.bold)

                Text("最后更新日期：2026年5月23日")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                privacySection("1. 数据收集",
                    "健身笔记不会收集、上传或分享您的任何个人数据。所有训练记录、动作数据、设置偏好均存储在您设备的本地数据库中，不会发送至任何服务器。")

                privacySection("2. 数据使用",
                    "您的健身和健康数据仅用于在 App 内为您提供训练追踪、统计分析等核心功能。我们不会将您的数据用于广告、营销、数据挖掘或任何其他目的。")

                privacySection("3. 数据存储",
                    "所有数据仅存储在您的设备上（通过 Apple SwiftData 框架）。如果您启用了 iCloud 同步（未来功能），数据将通过您的个人 iCloud 账户同步。我们不会将健康或健身数据存储在 iCloud 以外的云端服务中。")

                privacySection("4. 数据分享",
                    "我们不会与任何第三方分享您的数据。App 不包含任何第三方分析工具、广告 SDK 或数据追踪服务。")

                privacySection("5. 数据删除",
                    "您可以在 App 的「设置」页面中随时删除所有数据。删除后数据将不可恢复。")

                privacySection("6. 儿童隐私",
                    "本 App 不面向 13 岁以下儿童。我们不会有意收集儿童的个人信息。")

                privacySection("7. 联系我们",
                    "如有任何隐私相关问题，请通过 App 内「设置 > 联系我们」页面或发送邮件至 support@example.com 与我们联系。")
            }
            .padding(24)
        }
        .navigationTitle("隐私政策")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func privacySection(_ title: String, _ content: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            Text(content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
    }
}

// MARK: - Disclaimer Detail

struct DisclaimerDetailView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("免责声明")
                    .font(.title)
                    .fontWeight(.bold)

                VStack(alignment: .leading, spacing: 12) {
                    Text("非医疗建议")
                        .font(.headline)
                    Text("健身笔记是一款训练记录工具，不提供医疗诊断、治疗或健康建议。App 中的所有计算（1RM 估算、热身组建议等）基于公开的运动科学公式，仅供参考。在开始任何新的训练计划或改变运动强度前，请咨询专业医生或持证教练。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)

                    Text("数据准确性")
                        .font(.headline)
                    Text("1RM 估算使用 Epley、Brzycki 和 Lombardi 公式，这些公式基于统计学模型，可能与您的实际极限重量存在偏差。热身组计算基于百分比递减法，请根据自身体感和训练经验调整。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)

                    Text("训练安全")
                        .font(.headline)
                    Text("使用本 App 进行训练时，请始终将安全放在首位。确保动作规范、选择合适的重量、必要时请训练伙伴保护。本 App 开发者不对因使用本 App 导致的任何伤害、损失或损害承担责任。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
            }
            .padding(24)
        }
        .navigationTitle("免责声明")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Contact

struct ContactView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("如有任何问题、建议或反馈，欢迎联系我们：")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack {
                        Image(systemName: "envelope.fill")
                            .foregroundStyle(.orange)
                        Text("support@example.com")
                    }

                    Text("我们会在 48 小时内回复您的邮件。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle("联系我们")
        .navigationBarTitleDisplayMode(.inline)
    }
}
