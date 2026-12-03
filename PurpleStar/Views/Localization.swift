import Foundation
import SwiftUI

/// App 内语言：默认跟随系统，可手动覆盖（9 种主流语言）。
/// 实现：Localize-Swift 式 Bundle 重定向 —— 切换后立即生效（根视图 .id() 强制重建）。
enum AppLanguage: String, CaseIterable, Identifiable {
    case system = "system"
    case english = "en"
    case simplifiedChinese = "zh-Hans"
    case traditionalChinese = "zh-Hant"
    case japanese = "ja"
    case korean = "ko"
    case spanish = "es"
    case portuguese = "pt-BR"
    case french = "fr"
    case german = "de"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return "System Default 跟随系统"
        case .english: return "English"
        case .simplifiedChinese: return "简体中文"
        case .traditionalChinese: return "繁體中文"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .spanish: return "Español"
        case .portuguese: return "Português (BR)"
        case .french: return "Français"
        case .german: return "Deutsch"
        }
    }
}

final class LocaleManager: ObservableObject {
    static let shared = LocaleManager()

    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "purplestar_app_language")
            Bundle.applyLanguage(language == .system ? nil : language.rawValue)
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: "purplestar_app_language") ?? "system"
        language = AppLanguage(rawValue: saved) ?? .system
        if language != .system {
            Bundle.applyLanguage(language.rawValue)
        }
    }
}

// MARK: - Bundle 语言重定向（Localize-Swift 经典方案）

private var bundleKey: UInt8 = 0

extension Bundle {
    /// 切换 App 显示语言；传 nil 恢复系统语言。
    static func applyLanguage(_ code: String?) {
        object_setClass(Bundle.main, BundleEx.self)
        let bundle: Bundle? = code.flatMap {
            Bundle(path: Bundle.main.path(forResource: $0, ofType: "lproj") ?? "")
        }
        objc_setAssociatedObject(Bundle.main, &bundleKey, bundle, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}

private class BundleEx: Bundle, @unchecked Sendable {
    override func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        guard let bundle = objc_getAssociatedObject(self, &bundleKey) as? Bundle else {
            return super.localizedString(forKey: key, value: value, table: tableName)
        }
        return bundle.localizedString(forKey: key, value: value, table: tableName)
    }
}

// MARK: - 语言选择页

struct LanguageView: View {
    @ObservedObject private var locale = LocaleManager.shared

    var body: some View {
        List {
            Section {
                ForEach(AppLanguage.allCases) { lang in
                    Button {
                        locale.language = lang
                    } label: {
                        HStack {
                            Text(lang.displayName)
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                            if locale.language == lang {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Theme.gold)
                            }
                        }
                    }
                }
            } footer: {
                Text("Default follows your device language. 排盘术语（星曜/宫位）保留中文原名作为文化标识。")
                    .font(AppFont.caption(11))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.bgBottom.ignoresSafeArea())
        .navigationTitle("Language 语言")
        .navigationBarTitleDisplayMode(.inline)
    }
}
