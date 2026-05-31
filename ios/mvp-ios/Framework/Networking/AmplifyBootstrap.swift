import Foundation

#if canImport(Amplify)
import Amplify
import AWSCognitoAuthPlugin
#endif

enum AmplifyBootstrap {
    private static var configured = false

    static func configureIfNeeded() {
        guard !configured else { return }
        configured = true

#if canImport(Amplify)
        do {
            try Amplify.add(plugin: AWSCognitoAuthPlugin())

            // BASE-SAMPLE style: include `amplifyconfiguration.json` in Xcode target.
            guard let configFileURL = Bundle.main.url(forResource: "amplifyconfiguration", withExtension: "json") else {
                print("Amplify configure skipped: amplifyconfiguration.json not found in app bundle.")
                return
            }
            let data = try Data(contentsOf: configFileURL)
            let cfg = try JSONDecoder().decode(AmplifyConfiguration.self, from: data)
            try Amplify.configure(cfg)
        } catch {
            // If config fails, app can still run but auth will not work.
            // We intentionally avoid crashing so users can open the project immediately.
            print("Amplify configure failed: \(error)")
        }
#endif
    }
}

