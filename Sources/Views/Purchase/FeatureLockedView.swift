import SwiftUI

struct FeatureLockedView: View {
    let featureName: String
    let description: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: 48))
                .foregroundStyle(.orange)

            Text("需要解锁完整版")
                .font(.title3)
                .fontWeight(.semibold)

            Text("购买终身会员后可使用「\(featureName)」功能")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                // 显示付费墙
            } label: {
                Text("了解详情")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 10))
            }

            Spacer()
        }
        .padding()
    }
}
