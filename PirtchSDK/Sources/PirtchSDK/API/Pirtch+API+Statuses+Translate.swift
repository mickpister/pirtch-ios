//
//  Pirtch+API+Statuses+Translate.swift
//
//
//  Created by Marcus Kida on 02.12.2022.
//

import Foundation
import Combine

extension Pirtch.API.Statuses {
    
    private static func translateEndpointURL(domain: String, statusID: Pirtch.Entity.Status.ID) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("statuses")
            .appendingPathComponent(statusID)
            .appendingPathComponent("translate")
    }

    public struct TranslateQuery: Codable, PostQuery {
        public let lang: String
    }

    /// Translate Status
    ///
    /// Translate a given Status.
    ///
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: id for status
    ///   - authorization: User token. Could be nil if status is public
    /// - Returns: `AnyPublisher` contains `Status` nested in the response
    public static func translate(
        session: URLSession,
        domain: String,
        statusID: Pirtch.Entity.Status.ID,
        authorization: Pirtch.API.OAuth.Authorization?,
        targetLanguage: String?
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Translation>, Error> {

        let query: TranslateQuery?

        if let targetLanguage {
            query = TranslateQuery(lang: targetLanguage)
        } else {
            query = nil
        }

        let request = Pirtch.API.post(
            url: translateEndpointURL(domain: domain, statusID: statusID),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("translate status \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Translation.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}
