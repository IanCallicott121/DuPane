import SwiftUI
import AppKit

struct SettingsView: View {
    private enum Section: String, CaseIterable, Identifiable {
        case general, display, appearance, sidebar, network, startup

        var id: String { rawValue }

        var title: String {
            switch self {
            case .general: return "General"
            case .display: return "Display"
            case .appearance: return "Appearance"
            case .sidebar: return "Sidebar"
            case .network: return "Network"
            case .startup: return "Startup"
            }
        }

        var subtitle: String {
            switch self {
            case .general: return "File operations and command runner"
            case .display: return "File list, dates, and toolbar"
            case .appearance: return "Theme and colour mode"
            case .sidebar: return "Sections and favourite places"
            case .network: return "Mounted volumes and servers"
            case .startup: return "Folders opened at launch"
            }
        }

        var icon: String {
            switch self {
            case .general: return "gearshape"
            case .display: return "rectangle.grid.1x2"
            case .appearance: return "circle.lefthalf.filled"
            case .sidebar: return "sidebar.left"
            case .network: return "network"
            case .startup: return "arrow.up.forward.app"
            }
        }
    }

    @ObservedObject var settings: AppSettings
    @FocusState private var focusedStartupPath: String?
    @State private var selectedSection: Section = .general

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            detail
        }
        .frame(minWidth: 820, minHeight: 620)
        .background(Color(nsColor: .windowBackgroundColor))
        .onChange(of: focusedStartupPath) { focusedPane in
            if focusedPane != nil { TextFieldFocusSupport.selectAllCurrentEditor() }
        }
        .background(
            Button("") { NSApp.sendAction(#selector(NSWindow.performClose(_:)), to: nil, from: nil) }
                .keyboardShortcut(.escape, modifiers: [])
                .opacity(0)
                .allowsHitTesting(false)
        )
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 5) {
                Text("DuPane")
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                Text("Settings")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.top, 24)
            .padding(.bottom, 18)

            VStack(spacing: 4) {
                ForEach(Section.allCases) { section in
                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) { selectedSection = section }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: section.icon)
                                .font(.system(size: 15, weight: .semibold))
                                .frame(width: 22)
                            Text(section.title)
                                .font(.system(size: 14, weight: selectedSection == section ? .semibold : .medium))
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .bold))
                                .opacity(selectedSection == section ? 0.7 : 0)
                        }
                        .foregroundStyle(selectedSection == section ? Color.accentColor : .primary)
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .fill(selectedSection == section ? Color.accentColor.opacity(0.13) : .clear)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("settings-section-\(section.rawValue)")
                    .padding(.horizontal, 10)
                }
            }

            Spacer(minLength: 20)

            Text("Preferences are saved automatically")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 18)
                .padding(.bottom, 22)
        }
        .frame(width: 220)
        .background(Color(nsColor: .underPageBackgroundColor))
    }

    private var detail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(selectedSection.title)
                        .font(.system(size: 29, weight: .bold, design: .rounded))
                    Text(selectedSection.subtitle)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                sectionContent
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 30)
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .scrollIndicators(.automatic)
    }

    @ViewBuilder
    private var sectionContent: some View {
        switch selectedSection {
        case .general: generalContent
        case .display: displayContent
        case .appearance: appearanceContent
        case .sidebar: sidebarContent
        case .network: networkContent
        case .startup: startupContent
        }
    }

    private var generalContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsCard(title: "File operations", subtitle: "Choose when DuPane should ask before making changes.", icon: "doc.on.doc") {
                settingsToggle(icon: "doc.text", title: "Confirm before deleting files", detail: "Ask for confirmation before moving files to the Trash.", isOn: $settings.fileDeleteNoConfirm, invertBinding: true)
                settingsToggle(icon: "folder", title: "Confirm before deleting folders", detail: "Ask for confirmation before moving folders to the Trash.", isOn: $settings.directoryDeleteNoConfirm, invertBinding: true, divided: true)
            }

            SettingsCard(title: "Command Runner", subtitle: "Control the warning shown for custom shell commands.", icon: "terminal") {
                settingsToggle(icon: "exclamationmark.triangle", title: "Show custom command warning", detail: "Warn before running a command that was entered manually.", isOn: $settings.showCustomShellCommandNotice)
            }
        }
    }

    private var displayContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsCard(title: "File list", subtitle: "Choose what appears in both file panes.", icon: "list.bullet.rectangle") {
                settingsToggle(icon: "eye.slash", title: "Show hidden files", detail: "Include dot-files in file lists.", isOn: $settings.showHiddenFiles)
                settingsToggle(icon: "folder.badge.questionmark", title: "Show hidden folders", detail: "Include dot-folders in file lists.", isOn: $settings.showHiddenFolders, divided: true)
                settingsToggle(icon: "textformat", title: "Show file name extensions", detail: "Keep extensions visible for files whose names have them.", isOn: $settings.showFileExtensions, divided: true)
                settingsToggle(icon: "arrow.up.arrow.down", title: "Sort folders before files", detail: "Keep folders at the top of each file list.", isOn: $settings.foldersFirst, divided: true)
                settingsRow(icon: "textformat.size", title: "File list font size", detail: "Adjust the text size used in both panes.", divided: true) {
                    HStack(spacing: 10) {
                        Text("\(settings.listFontSize) pt")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .frame(minWidth: 46, alignment: .trailing)
                            .monospacedDigit()
                        Stepper("", value: $settings.listFontSize, in: 11...16)
                            .labelsHidden()
                            .controlSize(.small)
                    }
                }
            }

            SettingsCard(title: "Dates", subtitle: "Control how file dates are formatted.", icon: "calendar") {
                settingsRow(icon: "calendar", title: "Date format", detail: "The calendar style used for modified and added dates.") {
                    Picker("Date format", selection: $settings.dateFormatStyle) {
                        ForEach(DateFormatStyle.allCases, id: \.self) { style in Text(style.label).tag(style) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .frame(maxWidth: 220, alignment: .trailing)
                }
                settingsRow(icon: "clock", title: "Time in modified date", detail: "Optionally include the time alongside the date.", divided: true) {
                    Picker("Time in modified date", selection: $settings.timeFormatStyle) {
                        ForEach(TimeFormatStyle.allCases, id: \.self) { style in Text(style.label).tag(style) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .frame(maxWidth: 220, alignment: .trailing)
                }
            }

            SettingsCard(title: "Toolbar", subtitle: "Keep the main actions compact or descriptive.", icon: "menubar.rectangle") {
                settingsToggle(icon: "text.alignleft", title: "Show toolbar button labels", detail: "Display text labels alongside toolbar icons.", isOn: $settings.showToolbarLabels)
            }
        }
    }

    private var appearanceContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsCard(title: "Interface style", subtitle: "Set DuPane's colour palette and light/dark appearance.", icon: "paintpalette") {
                settingsRow(icon: "paintbrush", title: "Colour theme", detail: "Choose the accent palette used throughout DuPane.") {
                    Picker("Colour theme", selection: $settings.appColorScheme) {
                        ForEach(AppColorScheme.allCases, id: \.self) { scheme in Text(scheme.label).tag(scheme) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .frame(maxWidth: 170, alignment: .trailing)
                }
                settingsRow(icon: "sun.max", title: "Appearance mode", detail: "Follow macOS or always use light or dark mode.", divided: true) {
                    Picker("Appearance mode", selection: $settings.appColorMode) {
                        ForEach(AppColorMode.allCases, id: \.self) { mode in Text(mode.label).tag(mode) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .frame(maxWidth: 170, alignment: .trailing)
                }
            }

            SettingsCard(title: "Preview", subtitle: "Your selected theme is applied immediately.", icon: "sparkles") {
                HStack(spacing: 14) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(settings.appColorScheme.accentColor ?? .accentColor)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("DuPane is ready to use")
                            .font(.system(size: 14, weight: .semibold))
                        Text("The file manager follows these choices across both panes.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
        }
    }

    private var sidebarContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsCard(title: "Sidebar sections", subtitle: "Choose which groups appear in the navigation sidebar.", icon: "sidebar.left") {
                settingsToggle(icon: "mappin.and.ellipse", title: "Show Places", detail: "Show your selected folders and volumes.", isOn: $settings.showSidebarPlaces)
                settingsToggle(icon: "clock", title: "Show Recents", detail: "Show recently visited folders.", isOn: $settings.showSidebarRecents, divided: true)
                settingsToggle(icon: "network", title: "Show Network", detail: "Show mounted volumes and network servers.", isOn: $settings.showNetworkSection, divided: true)
            }

            SettingsCard(title: "Places", subtitle: "Choose the locations shown in the Places section.", icon: "folder.badge.gearshape") {
                ForEach(availablePlaces, id: \.self) { place in
                    settingsToggle(icon: placeIcon(for: place), title: place, detail: "Show \(place) in the sidebar.", isOn: placeBinding(place), divided: place != availablePlaces.last)
                }
            }
        }
    }

    private var networkContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsCard(title: "Network sidebar", subtitle: "Control how DuPane discovers and reconnects to servers.", icon: "network") {
                settingsToggle(icon: "network", title: "Show Network section", detail: "Display network locations in the sidebar.", isOn: $settings.showNetworkSection)
            }

            SettingsCard(title: "Network locations", subtitle: settings.showNetworkSection ? "Choose which network details are visible." : "Turn on Show Network section to use these options.", icon: "server.rack") {
                settingsToggle(icon: "externaldrive.connected.to.line.below", title: "Show mounted volumes", detail: "List network volumes currently mounted on this Mac.", isOn: $settings.networkShowMountedVolumes)
                settingsToggle(icon: "circle.fill", title: "Show connection status", detail: "Display an online or offline status indicator.", isOn: $settings.networkStatusIndicator, divided: true)
                settingsToggle(icon: "pin", title: "Show pinned servers", detail: "Keep servers you have pinned in the sidebar.", isOn: $settings.networkPinnedLocations, divided: true)
                settingsToggle(icon: "dot.radiowaves.left.and.right", title: "Discover servers automatically", detail: "Use Bonjour in the Connect sheet and sidebar.", isOn: $settings.networkBonjourDiscovery, divided: true)
                settingsToggle(icon: "arrow.clockwise", title: "Reconnect pinned servers on launch", detail: "Try to reconnect to pinned servers when DuPane starts.", isOn: $settings.networkAutoReconnect, divided: true)
            }
            .opacity(settings.showNetworkSection ? 1 : 0.55)
            .disabled(!settings.showNetworkSection)
        }
    }

    private var startupContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsCard(title: "Startup folders", subtitle: "Choose where each pane begins when DuPane opens.", icon: "arrow.up.forward.app") {
                startupRow(label: "Left pane", mode: $settings.leftStartupMode, fixedPath: $settings.leftFixedPath, pane: "left")
                Divider().padding(.leading, 62)
                startupRow(label: "Right pane", mode: $settings.rightStartupMode, fixedPath: $settings.rightFixedPath, pane: "right")
            }

            SettingsCard(title: "How it works", subtitle: "These choices affect new launches and do not move an already-open pane.", icon: "info.circle") {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "lightbulb")
                        .foregroundStyle(.secondary)
                        .frame(width: 22)
                    Text("Use Remember last folder to reopen the locations from your previous session, or choose Fixed folder… to always start in a specific directory.")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
            }
        }
    }

    @ViewBuilder
    private func settingsToggle(icon: String, title: String, detail: String, isOn: Binding<Bool>, invertBinding: Bool = false, divided: Bool = false) -> some View {
        let binding = invertBinding
            ? Binding<Bool>(get: { !isOn.wrappedValue }, set: { isOn.wrappedValue = !$0 })
            : isOn
        settingsRow(icon: icon, title: title, detail: detail, divided: divided) {
            Toggle(title, isOn: binding)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .accessibilityIdentifier("settings-toggle-\(settingsIdentifier(for: title))")
        }
    }

    private func settingsIdentifier(for title: String) -> String {
        title
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
    }

    @ViewBuilder
    private func settingsRow<Control: View>(icon: String, title: String, detail: String, divided: Bool = false, @ViewBuilder control: () -> Control) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                SettingsIcon(systemName: icon)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                    Text(detail)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 12)
                control()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)

            if divided {
                Divider().padding(.leading, 62).padding(.trailing, 16)
            }
        }
    }

    @ViewBuilder
    private func startupRow(label: String, mode: Binding<StartupFolderMode>, fixedPath: Binding<String>, pane: String) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 12) {
                SettingsIcon(systemName: pane == "left" ? "rectangle.split.2.left" : "rectangle.split.2.right")
                VStack(alignment: .leading, spacing: 3) {
                    Text(label)
                        .font(.system(size: 14, weight: .semibold))
                    Text("Folder opened when this pane starts")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }

            Picker("Startup location", selection: mode) {
                ForEach(StartupFolderMode.allCases, id: \.self) { item in Text(item.label).tag(item) }
            }
            .pickerStyle(.radioGroup)
            .labelsHidden()
            .padding(.leading, 50)

            if mode.wrappedValue == .fixed {
                HStack(spacing: 8) {
                    Image(systemName: "folder")
                        .foregroundStyle(.secondary)
                    TextField("Choose a folder path…", text: fixedPath)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 11, design: .monospaced))
                        .focused($focusedStartupPath, equals: pane)
                    Button("Browse…") { chooseStartupFolder(label: label, path: fixedPath) }
                        .controlSize(.small)
                }
                .padding(.leading, 50)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var availablePlaces: [String] {
        var places = ["Home", "Applications", "Desktop", "Documents", "Downloads"]
        let home = NSHomeDirectory()
        if FileManager.default.fileExists(atPath: home + "/Library/Mobile Documents/com~apple~CloudDocs") { places.append("iCloud Drive") }
        if FileManager.default.fileExists(atPath: home + "/OneDrive") { places.append("OneDrive") }
        return places
    }

    private func placeBinding(_ name: String) -> Binding<Bool> {
        Binding(
            get: { settings.enabledPlaces.contains(name) },
            set: { enabled in
                if enabled { settings.enabledPlaces.insert(name) }
                else { settings.enabledPlaces.remove(name) }
            }
        )
    }

    private func placeIcon(for name: String) -> String {
        switch name {
        case "Home": return "house"
        case "Applications": return "square.grid.2x2"
        case "Desktop": return "menubar.dock.rectangle"
        case "Documents": return "doc.text"
        case "Downloads": return "arrow.down.circle"
        case "iCloud Drive": return "icloud"
        case "OneDrive": return "cloud"
        default: return "folder"
        }
    }

    private func chooseStartupFolder(label: String, path: Binding<String>) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.title = "Choose \(label) Startup Folder"
        if panel.runModal() == .OK, let url = panel.url { path.wrappedValue = url.path }
    }
}

private struct SettingsCard<Content: View>: View {
    let title: String
    let subtitle: String
    let icon: String
    @ViewBuilder let content: () -> Content

    init(title: String, subtitle: String, icon: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                SettingsIcon(systemName: icon, prominent: true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 6)

            content()
        }
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(nsColor: .controlBackgroundColor).opacity(0.82)))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.primary.opacity(0.08), lineWidth: 1))
        .shadow(color: .black.opacity(0.035), radius: 10, y: 3)
    }
}

private struct SettingsIcon: View {
    let systemName: String
    var prominent = false

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: prominent ? 16 : 14, weight: .semibold))
            .foregroundStyle(Color.accentColor)
            .frame(width: prominent ? 32 : 24, height: prominent ? 32 : 24)
            .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: prominent ? 9 : 7, style: .continuous))
    }
}
