import SwiftUI

struct SettingsView: View {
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
                Button("导出训练数据") {
                    // 导出功能
                }

                Button("删除所有数据", role: .destructive) {
                    // 确认后删除
                }
            }

            // 购买
            Section("购买") {
                Button("恢复购买") {
                    // 恢复购买逻辑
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

                Link("隐私政策", destination: URL(string: "https://example.com/privacy")!)
                Link("用户协议", destination: URL(string: "https://example.com/terms")!)
            }
        }
        .navigationTitle("我的")
    }
}
