// Copyright © 2026 Mastodon gGmbH. All rights reserved.

import Foundation

/// Configurable external endpoints. Each is read from the app's Info.plist and defaults to
/// `http://localhost` when the key is missing. An empty value disables the feature.
///
/// Info.plist keys:
///   - `PirtchDonationCampaignsAPIURL`  donation campaign API (was api.joinmastodon.org)
///   - `PirtchDonationSponsorURL`       donation sponsor site (was sponsor.joinmastodon.org)
///   - `PirtchPushRelayURL`             push notification relay (was app.joinmastodon.org/relay-to/...)
///   - `PirtchAppWebsiteURL`            website sent when registering the OAuth app (was app.joinmastodon.org/ios)
///   - `PirtchPrivacyPolicyURL`         app privacy policy shown during onboarding (was joinmastodon.org/ios/privacy)
///   - `PirtchCommunityURL`             feedback / community forum (was community.joinmastodon.org)
///   - `PirtchHelpURL`                  help / documentation site (was docs.joinmastodon.org)
///   - `PirtchDefaultServer`            server suggested during onboarding (was mastodon.social); default `localhost`
///   - `ExtServerDirectoryURL`          server directory API (live external service: api.joinmastodon.org)
///
/// The values come from `Endpoints.xcconfig` (see `make configure-endpoints`). A value pointing at the
/// local machine counts as "not configured": the matching feature is hidden or skipped.
public enum ExternalEndpoints {
    public static let defaultURLString = "http://localhost"

    public static var donationCampaignsAPIURLString: String {
        configured("PirtchDonationCampaignsAPIURL")
    }

    public static var donationSponsorURLString: String {
        configured("PirtchDonationSponsorURL")
    }

    public static var pushRelayURLString: String {
        configured("PirtchPushRelayURL")
    }

    public static var appWebsiteURLString: String {
        configured("PirtchAppWebsiteURL")
    }

    public static var privacyPolicyURLString: String {
        configured("PirtchPrivacyPolicyURL")
    }

    public static var communityURLString: String {
        configured("PirtchCommunityURL")
    }

    public static var helpURLString: String {
        configured("PirtchHelpURL")
    }

    /// Domain of the server suggested during onboarding, or `nil` while it is the local placeholder.
    public static var defaultServerDomain: String? {
        let value = configured("PirtchDefaultServer", default: "localhost")
        let host = (URL(string: value.contains("://") ? value : "https://\(value)")?.host ?? "").lowercased()
        guard !host.isEmpty, !isLocalHost(host) else { return nil }
        return host
    }

    public static let defaultServerDirectoryURLString = "https://api.joinmastodon.org/"

    /// Server directory API. Falls back to the live public directory when unset.
    public static var serverDirectoryURL: URL {
        let value = configured("ExtServerDirectoryURL", default: defaultServerDirectoryURLString)
        return URL(string: value.isEmpty ? defaultServerDirectoryURLString : value)
            ?? URL(string: defaultServerDirectoryURLString)!
    }

    public static var isServerDirectoryEnabled: Bool {
        isEnabled(serverDirectoryURL.absoluteString)
    }

    /// True when remote push should be attempted: the relay is configured and is not the local machine.
    public static var isPushRelayConfigured: Bool {
        isEnabled(pushRelayURLString)
    }

    /// True when the URL string has a host that is not the local machine.
    public static func isEnabled(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString), let host = url.host?.lowercased(), !host.isEmpty else {
            return false
        }
        return !isLocalHost(host)
    }

    /// The URL for a configured endpoint, or `nil` while it is empty or points at the local machine.
    public static func enabledURL(_ urlString: String) -> URL? {
        isEnabled(urlString) ? URL(string: urlString) : nil
    }

    static func isLocalHost(_ host: String) -> Bool {
        let h = host.trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
        return ["localhost", "::1", "0.0.0.0"].contains(h) || h.hasSuffix(".localhost") || h.hasPrefix("127.")
    }

    /// Joins a base URL string and a path, tolerating a trailing slash on the base. Returns "" when the base is empty.
    public static func appendingPath(_ path: String, to base: String) -> String {
        guard !base.isEmpty else { return "" }
        var b = base
        while b.hasSuffix("/") { b.removeLast() }
        return b + path
    }

    private static func configured(_ key: String, default fallback: String = defaultURLString) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            return fallback
        }
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
