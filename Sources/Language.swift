import AppKit
import SwiftUI

/// Sprache der Oberfläche. macOS liest sie beim Start aus „AppleLanguages“ der App –
/// ein Wechsel greift deshalb erst nach einem Neustart.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system, de, en
    var id: String { rawValue }

    private static let key = "AppleLanguages"

    /// Was in den Einstellungen der App steht (nicht die systemweite Liste)
    static var current: AppLanguage {
        let domain = UserDefaults.standard.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "") ?? [:]
        guard let first = (domain[key] as? [String])?.first else { return .system }
        return first.hasPrefix("de") ? .de : first.hasPrefix("en") ? .en : .system
    }

    /// Sprache, mit der die App gerade läuft
    static var running: AppLanguage {
        Bundle.main.preferredLocalizations.first?.hasPrefix("de") == true ? .de : .en
    }

    static func set(_ lang: AppLanguage) {
        if lang == .system {
            UserDefaults.standard.removeObject(forKey: key)
        } else {
            UserDefaults.standard.set([lang.rawValue], forKey: key)
        }
    }

    /// Beendet die App und öffnet sie neu, sobald sie wirklich beendet ist.
    @MainActor
    static func relaunch() {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "while kill -0 \"$1\" 2>/dev/null; do sleep 0.2; done; /usr/bin/open \"$0\"",
                       Bundle.main.bundleURL.path, String(ProcessInfo.processInfo.processIdentifier)]
        try? p.run()
        NSApp.terminate(nil)
    }
}

struct LanguageSection: View {
    @State private var selection = AppLanguage.current
    /// Systemweite Sprachliste – ohne die Einstellung der App
    private static var systemLanguages: [String] {
        UserDefaults.standard.persistentDomain(forName: UserDefaults.globalDomain)?["AppleLanguages"] as? [String] ?? []
    }
    /// Sprache, die beim nächsten Start gilt
    private var pending: AppLanguage {
        selection == .system
            ? (Self.systemLanguages.first(where: { $0.hasPrefix("de") || $0.hasPrefix("en") })?.hasPrefix("de") == true ? .de : .en)
            : selection
    }

    var body: some View {
        Section("Sprache") {
            Picker("Sprache der App", selection: $selection) {
                Text("Wie System").tag(AppLanguage.system)
                Text(verbatim: "Deutsch").tag(AppLanguage.de)
                Text(verbatim: "English").tag(AppLanguage.en)
            }
            .onChange(of: selection) { _, new in AppLanguage.set(new) }
            if pending != AppLanguage.running {
                HStack {
                    Text("Die neue Sprache gilt nach einem Neustart der App.")
                        .font(.caption).foregroundStyle(.orange)
                    Spacer()
                    Button("Jetzt neu starten") { AppLanguage.relaunch() }
                }
            }
        }
    }
}
