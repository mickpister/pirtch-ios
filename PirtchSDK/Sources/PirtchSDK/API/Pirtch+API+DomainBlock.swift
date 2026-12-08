//
//  File.swift
//
//
//  Created by sxiaojian on 2021/4/29.
//

import Foundation
import Combine

extension Pirtch.API.DomainBlock {
    static func domainBlockEndpointURL(domain: String) -> URL {
        Pirtch.API.endpointURL(domain: domain).appendingPathComponent("domain_blocks")
    }

    /// Fetch domain blocks
    ///
    /// - Since: 1.4.0
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/domain_blocks/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `String` nested in the response
    public static func getDomainblocks(
        domain: String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization,
        query: Pirtch.API.DomainBlock.Query
    ) -> AnyPublisher<Pirtch.Response.Content<[String]>, Error> {
        let url = domainBlockEndpointURL(domain: domain)
        let request = Pirtch.API.get(url: url, query: query, authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("get domain block list")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [String].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }

    /// Block a domain
    ///
    /// - Since: 1.4.0
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/domain_blocks/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `String` nested in the response
    public static func blockDomain(
        domain: String,
        blockDomain:String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Empty>, Error> {
        let query = Pirtch.API.DomainBlock.BlockQuery(domain: blockDomain)
        let request = Pirtch.API.post(
            url: domainBlockEndpointURL(domain: domain),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("block domain \(blockDomain)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Empty.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    /// Unblock a domain
    ///
    /// - Since: 1.4.0
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/domain_blocks/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `String` nested in the response
    public static func unblockDomain(
        domain: String,
        blockDomain:String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Empty>, Error> {
        let query = Pirtch.API.DomainBlock.BlockDeleteQuery(domain: blockDomain)
        let request = Pirtch.API.delete(
            url: domainBlockEndpointURL(domain: domain),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("unblock domain \(blockDomain)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Empty.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}

extension Pirtch.API.DomainBlock {
    public struct Query: GetQuery {
        public let maxID: Pirtch.Entity.Status.ID?
        public let sinceID: Pirtch.Entity.Status.ID?
        public let limit: Int?

        public init(
            maxID: Pirtch.Entity.Status.ID?,
            sinceID: Pirtch.Entity.Status.ID?,
            limit: Int?
        ) {
            self.maxID = maxID
            self.sinceID = sinceID
            self.limit = limit
        }

        var queryItems: [URLQueryItem]? {
            var items: [URLQueryItem] = []
            maxID.flatMap { items.append(URLQueryItem(name: "max_id", value: $0)) }
            sinceID.flatMap { items.append(URLQueryItem(name: "since_id", value: $0)) }
            limit.flatMap { items.append(URLQueryItem(name: "limit", value: String($0))) }
            guard !items.isEmpty else { return nil }
            return items
        }
    }
    
    public struct BlockDeleteQuery: Codable, DeleteQuery {
        
        public let domain: String
        
        public init(domain: String) {
            self.domain = domain
        }
    }
    
    public struct BlockQuery: Codable, PostQuery {
        
        public let domain: String
        
        public init(domain: String) {
            self.domain = domain
        }
    }
}
