// Copyright © 2023 Mastodon gGmbH. All rights reserved.

import Foundation
import Combine

extension Pirtch.API.Instance {
    
    static func translationLanguagesEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("instance/translation_languages")
    }
    
    public static func translationLanguages(
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization?,
        domain: String
    ) -> AnyPublisher<Pirtch.Response.Content<TranslationLanguages>, Error>  {
        let request = Pirtch.API.get(url: translationLanguagesEndpointURL(domain: domain), authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("translation languages available on \(domain)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: TranslationLanguages.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}
