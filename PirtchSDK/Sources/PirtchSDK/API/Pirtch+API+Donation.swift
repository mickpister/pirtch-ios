// Copyright © 2024 Mastodon gGmbH. All rights reserved.

import Foundation
import PirtchCommon

extension Pirtch.API {

    public static var donationsEndpoint: URL {
        // Configurable via Info.plist key PirtchDonationCampaignsAPIURL (default http://localhost).
        let base = ExternalEndpoints.donationCampaignsAPIURLString
        return URL(string: ExternalEndpoints.appendingPath("/v1/donations/campaigns/active", to: base))
            ?? URL(string: "http://localhost/v1/donations/campaigns/active")!
    }

    public struct GetDonationCampaignsQuery: GetQuery {
        let seed: Int
        let source: String?

        public init(seed: Int, source: String?) {
            self.seed = seed
            self.source = source
        }

        var queryItems: [URLQueryItem]? {
            let locale = Locale.current.identifier
            var queryItems = [
                URLQueryItem(name: "platform", value: "ios"),
                URLQueryItem(name: "locale", value: locale),
                URLQueryItem(name: "seed", value: "\(seed)"),
            ]
            if UserDefaults.standard.useStagingForDonations {
                queryItems.append(
                    URLQueryItem(name: "environment", value: "staging"))
            }

            if let source, !source.isEmpty {
                queryItems.append(URLQueryItem(name: "source", value: source))
            }

            return queryItems
        }
    }

    public static func getDonationCampaign(
        session: URLSession,
        query: GetDonationCampaignsQuery
    ) async throws
        -> Pirtch.Response.Content<Pirtch.Entity.DonationCampaign>
    {
        let url = donationsEndpoint

        let request = Pirtch.API.get(url: url, query: query)
        RateLimitViewModel.shared.didMakeRequest("donation campaign")
        let (data, response) = try await session.data(for: request)

        let value = try Pirtch.API.decode(
            type: Pirtch.Entity.DonationCampaign.self, from: data,
            response: response)
        return Pirtch.Response.Content(value: value, response: response)
    }
}
