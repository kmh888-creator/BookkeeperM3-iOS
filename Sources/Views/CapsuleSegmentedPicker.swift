import SwiftUI

/// iOS 18 风格胶囊分段选择器：胶囊轨道 + 滑动高亮胶囊（非 iOS 16 块状分段控件）
struct CapsuleSegmentedPicker: View {
    @Binding var selection: Bool
    let falseTitle: String
    let trueTitle: String

    private let controlHeight: CGFloat = 34

    var body: some View {
        GeometryReader { geo in
            let half = geo.size.width / 2
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color(.secondarySystemFill))

                Capsule()
                    .fill(Color.m3Primary)
                    .frame(width: half - 8, height: geo.size.height - 8)
                    .padding(.horizontal, 4)
                    .offset(x: selection ? half : 0)
                    .animation(.easeInOut(duration: 0.22), value: selection)

                HStack(spacing: 0) {
                    segment(title: falseTitle, isOn: !selection)
                    segment(title: trueTitle, isOn: selection)
                }
            }
        }
        .frame(height: controlHeight)
    }

    private func segment(title: String, isOn: Bool) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.22)) {
                selection = isOn
            }
        } label: {
            Text(title)
                .font(.subheadline.weight(.medium))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundColor(isOn ? Color.white : Color.secondary)
        }
    }
}
