import SwiftUI

#if canImport(AuthenticationServices)
import AuthenticationServices
#endif

#if canImport(UIKit)
import UIKit
#endif

enum PresentationAnchorProvider {
    static func anchor() -> ASPresentationAnchor {
#if canImport(UIKit)
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? UIWindow()
#else
        return ASPresentationAnchor()
#endif
    }
}

