import Combine
import Foundation
import PirtchSDK

extension APIService {

    public func getDonationCampaign(
        seed: Int,
        source: Pirtch.Entity.DonationCampaign.DonationCampaignRequestSource
    ) async throws
        -> Pirtch.Response.Content<Pirtch.Entity.DonationCampaign>
    {
        let campaign = try await Pirtch.API.getDonationCampaign(
            session: session, query: .init(seed: seed, source: source.queryValue))
        guard campaign.value.isValid else {
            throw Pirtch.Entity.DonationError.campaignInvalid
        }
        return campaign
    }

}
