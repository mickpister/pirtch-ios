//
//  Pirtch+API+Status+Reblog.swift
//  
//
//  Created by MainasuK Cirno on 2021-3-9.
//

import Foundation
import Combine

extension Pirtch.API.Reblog {
 
    static func rebloggedByEndpointURL(domain: String, statusID: Pirtch.Entity.Status.ID) -> URL {
        let pathComponent = "statuses/" + statusID + "/reblogged_by"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Boosted by
    ///
    /// View who boosted a given status.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/3/15
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: id for status
    ///   - authorization: User token. Could be nil if status is public
    /// - Returns: `AnyPublisher` contains `Status` nested in the response
    public static func rebloggedBy(
        session: URLSession,
        domain: String,
        statusID: Pirtch.Entity.Status.ID,
        authorization: Pirtch.API.OAuth.Authorization?
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>  {
        let request = Pirtch.API.get(
            url: rebloggedByEndpointURL(domain: domain, statusID: statusID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch accounts that boosted status \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Status.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}

extension Pirtch.API.Reblog {
 
    static func reblogEndpointURL(domain: String, statusID: Pirtch.Entity.Status.ID) -> URL {
        let pathComponent = "statuses/" + statusID + "/reblog"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Boost
    ///
    /// Reshare a status.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/3/15
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: id for status
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Status` nested in the response
    public static func reblog(
        session: URLSession,
        domain: String,
        statusID: Pirtch.Entity.Status.ID,
        query: ReblogQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>  {
        let request = Pirtch.API.post(
            url: reblogEndpointURL(domain: domain, statusID: statusID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("boost status \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Status.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public typealias Visibility = Pirtch.Entity.Source.Privacy
    
    public struct ReblogQuery: Codable, PostQuery {
        public let visibility: Visibility?
        
        public init(visibility: Visibility?) {
            self.visibility = visibility
        }
    }
    
}

extension Pirtch.API.Reblog {
 
    static func unreblogEndpointURL(domain: String, statusID: Pirtch.Entity.Status.ID) -> URL {
        let pathComponent = "statuses/" + statusID + "/unreblog"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Undo reblog
    ///
    /// Undo a reshare of a status.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/3/9
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: id for status
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Status` nested in the response
    public static func undoReblog(
        session: URLSession,
        domain: String,
        statusID: Pirtch.Entity.Status.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>  {
        let request = Pirtch.API.post(
            url: unreblogEndpointURL(domain: domain, statusID: statusID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("undo boost of status \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Status.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}

extension Pirtch.API.Reblog {
    
    public enum ReblogKind {
        case reblog(query: ReblogQuery)
        case undoReblog
    }
    
    public static func reblog(
        session: URLSession,
        domain: String,
        statusID: Pirtch.Entity.Status.ID,
        reblogKind: ReblogKind,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>  {
        switch reblogKind {
        case .reblog(let query):
            return reblog(session: session, domain: domain, statusID: statusID, query: query, authorization: authorization)
        case .undoReblog:
            return undoReblog(session: session, domain: domain, statusID: statusID, authorization: authorization)
        }
    }
    
}
