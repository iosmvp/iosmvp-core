import SwiftUI

enum BrandAssets {
    /// Logo mark only — small placements without the wordmark.
    static let transparentLogo = "icon-transparent"
    /// Full banner with title baked in — splash, auth header, etc.
    static let banner = "banner"
}

/// Full-width banner image (includes title). Crops excess vertical padding in the asset.
struct BrandBanner: View {
    var maxWidth: CGFloat = 260
    var centered: Bool = false

    /// The PNG is 2:1 with large empty bands above/below the wordmark — show the content band only.
    private var displayHeight: CGFloat {
        maxWidth * 0.5 * 0.42
    }

    var body: some View {
        Group {
            if centered {
                HStack(spacing: 0) {
                    Spacer(minLength: 0)
                    bannerImage
                    Spacer(minLength: 0)
                }
            } else {
                bannerImage
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var bannerImage: some View {
        Image(BrandAssets.banner)
            .resizable()
            .scaledToFill()
            .frame(width: maxWidth, height: displayHeight, alignment: .center)
            .clipped()
            .accessibilityLabel("MVP Starter")
    }
}

/// Logo mark only — use when the banner is too large (e.g. tab bar, list rows).
struct BrandLogoMark: View {
    var size: CGFloat = 72

    var body: some View {
        Image(BrandAssets.transparentLogo)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel("MVP Stack")
    }
}

#Preview("Banner") {
    BrandBanner(maxWidth: 300)
        .padding()
        .background(Color(.systemGroupedBackground))
}

#Preview("Mark") {
    BrandLogoMark(size: 72)
        .padding()
}
