//
//  Pirtch+API+CustomEmojis.swift
//  
//
//  Created by MainasuK Cirno on 2021-3-15.
//

import Foundation
import Combine

extension Pirtch.API.CustomEmojis {

    static func customEmojisEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("custom_emojis")
    }

    /// Custom emoji
    ///
    /// Returns custom emojis that are available on the server.
    ///
    /// - Since: 2.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/3/15
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/instance/custom_emojis/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    /// - Returns: `AnyPublisher` contains [`Emoji`] nested in the response
    public static func customEmojis(
        session: URLSession,
        domain: String,
        authorization: Pirtch.API.OAuth.Authorization?
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Emoji]>, Error> {
        let request = Pirtch.API.get(
            url: customEmojisEndpointURL(domain: domain),
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("get custom emojis for \(domain)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Emoji].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}
