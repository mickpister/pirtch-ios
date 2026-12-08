//
//  Pirtch+API+Account+FollowRequest.swift
//  
//
//  Created by sxiaojian on 2021/4/27.
//

import Foundation
import Combine

// MARK: - Account credentials
extension Pirtch.API.Account {

    static func pendingFollowRequestEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("follow_requests")
    }
    
    static func acceptFollowRequestEndpointURL(domain: String, userID: Pirtch.Entity.Account.ID) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("follow_requests")
            .appendingPathComponent(userID)
            .appendingPathComponent("authorize")
    }
    
    static func rejectFollowRequestEndpointURL(domain: String, userID: Pirtch.Entity.Account.ID) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("follow_requests")
            .appendingPathComponent(userID)
            .appendingPathComponent("reject")
    }

    /// Pending Follow Requests
    ///
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/follow_requests/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - userID: ID of the account in the database
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `[Account]` nested in the response
    public static func pendingFollowRequest(
        session: URLSession,
        domain: String,
        userID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Account]>, Error> {
        let request = Pirtch.API.get(
            url: pendingFollowRequestEndpointURL(domain: domain),
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("pending follow requests")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Account].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }


    /// Accept Follow
    ///
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/follow_requests/#allow)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - userID: ID of the account in the database
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func acceptFollowRequest(
        session: URLSession,
        domain: String,
        userID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error> {
        let request = Pirtch.API.post(
            url: acceptFollowRequestEndpointURL(domain: domain, userID: userID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("accept follow request from \(userID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    /// Reject Follow
    ///
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/follow_requests/#reject)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - userID: ID of the account in the database
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func rejectFollowRequest(
        session: URLSession,
        domain: String,
        userID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error> {
        let request = Pirtch.API.post(
            url: rejectFollowRequestEndpointURL(domain: domain, userID: userID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("reject follow request from \(userID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}

extension Pirtch.API.Account {
 
    public enum FollowRequestQuery {
        case accept
        case reject
    }
    
    public static func followRequest(
        session: URLSession,
        domain: String,
        userID: Pirtch.Entity.Account.ID,
        query: FollowRequestQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error> {
        switch query {
        case .accept:
            return acceptFollowRequest(
                session: session,
                domain: domain,
                userID: userID,
                authorization: authorization
            )
        case .reject:
            return rejectFollowRequest(
                session: session,
                domain: domain,
                userID: userID,
                authorization: authorization
            )
        }   // end switch
    }
    
}
