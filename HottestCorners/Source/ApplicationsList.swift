import Foundation

final class ApplicationsList {

    static let shared = ApplicationsList()

    private var apps: [String] = []
    private var favoriteAppNames = [
        "Calculator",
        "Calendar",
        "Launchpad",
        "Mail",
        "Mission Control",
        "Notes",
        "Reminders",
        "Safari",
        "Screenshot",
        "Terminal"
    ]

    var appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as! String
    var favoritesApps: [String] { apps.filter({ favoriteAppNames.contains($0) }) }
    var otherApps: [String] { apps.filter({ !favoriteAppNames.contains($0) && $0 != appName && !$0.contains("Uninstall")}) }

    private init() {}

    func update() {
        let fileManager = FileManager.default
        var directories = fileManager.urls(
            for: .applicationDirectory,
            in: [.systemDomainMask, .localDomainMask]
        )
        // In the sandbox, .userDomainMask points to the app container.
        if let home = getpwuid(getuid())?.pointee.pw_dir {
            directories.append(URL(fileURLWithPath: String(cString: home))
                .appendingPathComponent("Applications", isDirectory: true))
        }

        var names: Set<String> = ["Safari"]
        for directory in directories {
            guard let entries = fileManager.enumerator(
                at: directory,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            ) else { continue }

            for case let url as URL in entries where url.pathExtension == "app" {
                names.insert(url.fileName)
            }
        }
        apps = names.sorted { $0.lowercased() < $1.lowercased() }
    }
}

extension URL {

    var fileName: String {
        deletingPathExtension().lastPathComponent
    }

}
