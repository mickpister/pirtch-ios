//
//  Pirtch+API+V2+Suggestions.swift
//  
//
//  Created by sxiaojian on 2021/4/20.
//

import Combine
import Foundation

extension Pirtch.API.V2.Suggestions {
    static func suggestionsURL(domain: String) -> URL {
        Pirtch.API.endpointV2URL(domain: domain).appendingPathComponent("suggestions")
    }

    /// Follow suggestions, No document for now
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - query: query
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `AccountsSuggestion` nested in the response
    public static func accounts(
        session: URLSession,
        domain: String,
        query: Pirtch.API.Suggestions.Query?,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.V2.SuggestionAccount]>, Error> {
        let request = Pirtch.API.get(
            url: suggestionsURL(domain: domain),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("get follow suggestions v2")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.V2.SuggestionAccount].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}
