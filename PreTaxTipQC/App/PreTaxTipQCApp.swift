import SwiftUI

@main
struct PreTaxTipQCApp: App {
    @AppStorage(StorageKeys.themePreference)
    private var themeRawValue: String = ThemePreference.system.rawValue

    private var theme: ThemePreference {
        ThemePreference(rawValue: themeRawValue) ?? .system
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(theme.colorScheme)
        }
    }
}
