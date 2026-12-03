import SwiftUI

// MARK: - Home / Birth Input 共用组件
// 「Imperial Night」落地页与排盘表单的共享构建块。
// 仅服务于 HomeView / BirthInputView，勿在此堆积业务逻辑。

/// 主 CTA：金色渐变胶囊按钮，可带中文小注与加载态。
/// 用法：HomeView「Cast My Chart」、BirthInputView「Cast Chart」。
struct PrimaryGoldButton: View {
    let title: String
    var chinese: String? = nil
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading { ProgressView().tint(Theme.bgTop) }
                Text(isLoading ? LocalizedStringKey("Casting…") : LocalizedStringKey(title))
                    .font(.body.weight(.semibold))
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 12)
            .foregroundStyle(Theme.bgTop)
            .background(Theme.gold, in: RoundedRectangle(cornerRadius: Radius.m))
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .opacity(isLoading ? 0.72 : 1)
    }
}

/// 输入控件统一描边：暗玻璃底 + 金色发丝描边。
/// 用于 TextField / Picker / DatePicker 等表单控件。
struct FieldChrome: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.cardStroke, lineWidth: 0.8)
            )
    }
}

extension View {
    /// 表单控件统一暗玻璃描边
    func fieldChrome() -> some View { modifier(FieldChrome()) }
}

/// 表单标签：英文主标签 + 小号金色中文点缀 + 可选说明。
struct FieldLabel: View {
    let english: String
    var chinese: String? = nil
    var note: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(english)
                .font(AppFont.body(13, weight: .medium))
                .foregroundColor(Theme.textSecondary)
            if let chinese {
                Text(chinese)
                    .font(AppFont.cjk(11))
                    .foregroundColor(Theme.gold.opacity(0.75))
            }
            if let note {
                Text(note)
                    .font(AppFont.caption(10))
                    .foregroundColor(Theme.textTertiary)
            }
        }
    }
}
