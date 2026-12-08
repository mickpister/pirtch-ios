// Copyright © 2026 Pirtch gGmbH. All rights reserved.

import Foundation

/// Configurable external endpoints. Each is read from the app's Info.plist and defaults to
/// `http://localhost` when the key is missing. An empty value disables the feature.
///
/// Info.plist keys:
///   - `PirtchDonationCampaignsAPIURL`  donation campaign API (was api.joinpirtch.org)
///   - `PirtchDonationSponsorURL`       donation sponsor site (was sponsor.joinpirtch.org)
///   - `PirtchPushRelayURL`             push notification relay (was app.joinpirtch.org/relay-to/...)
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

    /// True when remote push should be attempted: the relay is configured and is not the local machine.
    public static var isPushRelayConfigured: Bool {
        guard let url = URL(string: pushRelayURLString), let host = url.host?.lowercased(), !host.isEmpty else {
            return false
        }
        return !isLocalHost(host)
    }

    static func isLocalHost(_ host: String) -> Bool {
        ["localhost", "127.0.0.1", "::1", "0.0.0.0"].contains(host)
    }

    /// Joins a base URL string and a path, tolerating a trailing slash on the base. Returns "" when the base is empty.
    public static func appendingPath(_ path: String, to base: String) -> String {
        guard !base.isEmpty else { return "" }
        var b = base
        while b.hasSuffix("/") { b.removeLast() }
        return b + path
    }

    private static func configured(_ key: String) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            return defaultURLString
        }
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
