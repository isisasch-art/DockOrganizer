import AppKit
import SwiftUI

/// Versionsnummer und Links – angezeigt im Hilfe-Menü und in den Optionen.
enum AppInfo {
    static let gitHubURL = URL(string: "https://github.com/isisasch-art/DockOrganizer")!
    static let issuesURL = URL(string: "https://github.com/isisasch-art/DockOrganizer/issues")!

    /// z. B. „1.2“
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    }

    /// z. B. „2“
    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
    }

    /// „Version 1.2 (Build 2)“
    static var versionText: String { String(localized: "Version \(version) (Build \(build))") }
}

/// Einträge im Hilfe-Menü
struct HelpCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .help) {
            Button(AppInfo.versionText) {}
                .disabled(true)
            Divider()
            Button("Dock Organizer auf GitHub") { NSWorkspace.shared.open(AppInfo.gitHubURL) }
            Button("Fehler melden …") { NSWorkspace.shared.open(AppInfo.issuesURL) }
        }
    }
}

/// Abschnitt „Info“ in den Optionen
struct AboutSection: View {
    var body: some View {
        Section("Info") {
            LabeledContent("Version") {
                Text(verbatim: "\(AppInfo.version) (Build \(AppInfo.build))")
                    .textSelection(.enabled)
            }
            Link(destination: AppInfo.gitHubURL) {
                Label("Dock Organizer auf GitHub", systemImage: "arrow.up.right.square")
            }
            Link(destination: AppInfo.issuesURL) {
                Label("Fehler melden …", systemImage: "exclamationmark.bubble")
            }
        }
    }
}
