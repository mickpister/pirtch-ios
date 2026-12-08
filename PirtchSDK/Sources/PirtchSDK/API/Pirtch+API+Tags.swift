//
//  Mastodin+API+Tags.swift
//  
//
//  Created by Marcus Kida on 23.11.22.
//

import Combine
import Foundation

extension Pirtch.API.Tags {
    static func tagsEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("tags")
    }
    
    /// Tags
    ///
    /// View information about a single tag.
    ///
    /// - Since: 4.0.0
    /// - Version: 4.0.3
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/tags/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - authorization: User token
    ///   - tagId: The Hashtag
    /// - Returns: `AnyPublisher` contains `Tag` nested in the response
    public static func getTagInformation(
        session: URLSession,
        domain: String,
        tagId: String,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Tag>, Error> {
        let request = Pirtch.API.get(
            url: tagsEndpointURL(domain: domain).appendingPathComponent(tagId),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("get info for tag \(tagId)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Tag.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    /// Tags
    ///
    /// Follow a hashtag.
    ///
    /// - Since: 4.0.0
    /// - Version: 4.0.3
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/tags/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - authorization: User token
    ///   - tagId: The Hashtag
    /// - Returns: `AnyPublisher` contains `Tag` nested in the response
    public static func followTag(
        session: URLSession,
        domain: String,
        tagId: String,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Tag>, Error> {
        let request = Pirtch.API.post(
            url: tagsEndpointURL(domain: domain).appendingPathComponent(tagId)
                .appendingPathComponent("follow"),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("follow tag \(tagId)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Tag.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    /// Tags
    ///
    /// Unfollow a hashtag.
    ///
    /// - Since: 4.0.0
    /// - Version: 4.0.3
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/tags/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - authorization: User token
    ///   - tagId: The Hashtag
    /// - Returns: `AnyPublisher` contains `Tag` nested in the response
    public static func unfollowTag(
        session: URLSession,
        domain: String,
        tagId: String,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Tag>, Error> {
        let request = Pirtch.API.post(
            url: tagsEndpointURL(domain: domain).appendingPathComponent(tagId)
                .appendingPathComponent("unfollow"),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("unfollow tag \(tagId)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Tag.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}
