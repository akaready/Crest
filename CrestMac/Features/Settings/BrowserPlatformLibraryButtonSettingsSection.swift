import SwiftUI

/// Where the sidebar shows the Library button, and whether it shows the button
/// that hides the sidebar. The choices are this device's, for every Space and
/// window.
struct BrowserPlatformLibraryButtonSettingsSection: View {
    // MARK: - Variables

    @Bindable private var appearance = BrowserDeviceAppearanceStore.shared

    var body: some View {
        let location = CrestSettingValue(
            $appearance.libraryButtonLocation, default: BrowserLookAndFeelDefaults.libraryButtonLocation)
        let showsButton = CrestSettingValue(
            $appearance.showsSidebarButton, default: BrowserLookAndFeelDefaults.showsSidebarButton)
        let showsButtonSetting = showsButton.resettable("Show sidebar button")
        let locationSetting = location.resettable("Library button location")
        CrestSettingsGroup("Sidebar", settings: [showsButtonSetting, locationSetting]) {
            CrestSettingRow("Show sidebar button", setting: showsButtonSetting) {
                Toggle("Show sidebar button", isOn: showsButton.binding)
                    .labelsHidden()
                    .accessibilityIdentifier("shows-sidebar-button")
            }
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
