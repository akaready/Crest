import SwiftUI

/// Where the sidebar shows the Library button. The choice is this device's, for
/// every Space and window.
struct BrowserPlatformLibraryButtonSettingsSection: View {
    // MARK: - Variables

    @Bindable private var appearance = BrowserDeviceAppearanceStore.shared

    var body: some View {
        let location = CrestSettingValue(
            $appearance.libraryButtonLocation, default: BrowserLookAndFeelDefaults.libraryButtonLocation)
        let locationSetting = location.resettable("Library button location")
        CrestSettingsGroup("Sidebar", settings: [locationSetting]) {
            CrestSettingRow("Library button location", setting: locationSetting) {
                Picker("Library button location", selection: location.binding) {
                    ForEach(BrowserLibraryButtonLocation.all) { candidate in
                        Text(candidate.title).tag(candidate)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .accessibilityIdentifier("library-button-location")
            }
        }
    }
}
