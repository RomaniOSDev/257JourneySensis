import Foundation

enum AppLinks: String {
    case privacyPolicy = "https://journey257sensis.site/privacy/334"
    case termsOfUse = "https://journey257sensis.site/terms/334"

    var url: URL? {
        URL(string: rawValue)
    }
}
