import Foundation

enum AppConfig {
    /// The Cloudflare Worker backend was shut down in December 2026 and there
    /// is no API server any more. TransLinkClient is being replaced by an
    /// on-device timetable plus TransLink's realtime feed (1.1); until then
    /// its requests fail and screens show their error states.
    static let apiBaseURL = URL(string: "http://localhost:8787")!

    /// Privacy policy page, hosted on GitHub Pages from docs/.
    static let privacyURL = URL(string: "https://kedarkokate.github.io/translink-qld/privacy.html")!
}
