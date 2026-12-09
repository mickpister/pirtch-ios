// Copyright © 2024 Mastodon gGmbH. All rights reserved.

import Foundation

extension Pirtch.API {
    public static func disputesEndpoint(domain: String, strikeId: String) -> URL {
        return Pirtch.API.webURL(domain: domain).appendingPathComponent("disputes/strikes/\(strikeId)")
    }
}
