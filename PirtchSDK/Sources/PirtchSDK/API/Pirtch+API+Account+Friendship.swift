//
//  Pirtch+API+Account+Friendship.swift
//  
//
//  Created by MainasuK Cirno on 2021-4-1.
//

import Foundation
import Combine

extension Pirtch.API.Account {
    
    static func accountsRelationshipsEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("accounts/relationships")
    }

    /// Check relationships to other accounts
    ///
    /// Find out whether a given account is followed, blocked, muted, etc.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/#perform-actions-on-an-account/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - query: `RelationshipQuery`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `[Relationship]` nested in the response
    public static func relationships(
        session: URLSession,
        domain: String,
        query: RelationshipQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Relationship]>, Error> {
        let request = Pirtch.API.get(
            url: accountsRelationshipsEndpointURL(domain: domain),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch \(query.ids.count) relationships")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Relationship].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public struct RelationshipQuery: GetQuery {
        public let ids: [Pirtch.Entity.Account.ID]
        
        public init(ids: [Pirtch.Entity.Account.ID]) {
            self.ids = ids
        }
        
        var queryItems: [URLQueryItem]? {
            var items: [URLQueryItem] = []
            for id in ids {
                items.append(URLQueryItem(name: "id[]", value: id))
            }
            guard !items.isEmpty else { return nil }
            return items
        }
    }
    
}

extension Pirtch.API.Account {

    public enum FollowQueryType {
        case follow(query: FollowQuery)
        case unfollow
    }
    
    public static func follow(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        followQueryType: FollowQueryType,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        switch followQueryType {
        case .follow(let query):
            return follow(session: session, domain: domain, accountID: accountID, query: query, authorization: authorization)
        case .unfollow:
            return unfollow(session: session, domain: domain, accountID: accountID, authorization: authorization)
        }
    }

}

extension Pirtch.API.Account {
 
    static func followEndpointURL(domain: String, accountID: Pirtch.Entity.Account.ID) -> URL {
        let pathComponent = "accounts/" + accountID + "/follow"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Follow
    ///
    /// Follow the given account. Can also be used to update whether to show reblogs or enable notifications.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - accountID: id for account
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func follow(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        query: FollowQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        let request = Pirtch.API.post(
            url: followEndpointURL(domain: domain, accountID: accountID),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("follow \(accountID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public struct FollowQuery: Codable, PostQuery {
        public let reblogs: Bool?
        public let notify: Bool?
        
        public init(reblogs: Bool? = nil , notify: Bool? = nil) {
            self.reblogs = reblogs
            self.notify = notify
        }
    }
    
}

extension Pirtch.API.Account {
 
    static func unfollowEndpointURL(domain: String, accountID: Pirtch.Entity.Account.ID) -> URL {
        let pathComponent = "accounts/" + accountID + "/unfollow"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Unfollow
    ///
    /// Unfollow the given account.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - accountID: id for account
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func unfollow(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        let request = Pirtch.API.post(
            url: unfollowEndpointURL(domain: domain, accountID: accountID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("unfollow \(accountID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    /// Force an account to unfollow you.
    ///
    /// - Since: 3.5.0
    /// - Version: 3.5.0
    /// # Last Update
    ///   2026/03/09
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/#remove_from_followers)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - accountToRemove: The account id to remove from followers
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Pirtch.Entity.Relationship` nested in the response
    public static func removeFromFollowers(
        session: URLSession,
        domain: String,
        accountToRemove: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error> {
        let url = Pirtch.API.Account.accountsEndpointURL(domain: domain).appending(components: accountToRemove, "remove_from_followers")
        let request = Pirtch.API.post(
            url: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("remove \(accountToRemove) from my followers")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    /// Set a personal note on an account.
    ///
    /// - Since: 3.5.0
    /// - Version: 3.5.0
    /// # Last Update
    ///   2026/03/09
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/#note)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - account: The account id to set a note about
    ///   - note: The note to set
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Pirtch.Entity.Relationship` nested in the response
    public static func setPersonalNote(
        session: URLSession,
        domain: String,
        account: Pirtch.Entity.Account.ID,
        note: String,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error> {
        let url = Pirtch.API.Account.accountsEndpointURL(domain: domain).appending(components: account, "note")
        let query = NoteQuery(comment: note)
        let request = Pirtch.API.post(
            url: url,
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("set personal note for account \(account)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public struct NoteQuery: Codable, PostQuery {
        public let comment: String
    }
}

extension Pirtch.API.Account {

    public enum BlockQueryType {
        case block
        case unblock
    }
    
    public static func block(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        blockQueryType: BlockQueryType,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        switch blockQueryType {
        case .block:
            return block(session: session, domain: domain, accountID: accountID, authorization: authorization)
        case .unblock:
            return unblock(session: session, domain: domain, accountID: accountID, authorization: authorization)
        }
    }

}

public extension Pirtch.API.Account {
 
    static func blocksEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("blocks")
    }
    
    /// Block
    ///
    /// Block the given account. Clients should filter statuses from this account if received (e.g. due to a boost in the Home timeline).
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/blocks/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    static func blocks(
        session: URLSession,
        domain: String,
        sinceID: Pirtch.Entity.Status.ID?,
        limit: Int?,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Account]>, Error>  {
        let request = Pirtch.API.get(
            url: blocksEndpointURL(domain: domain),
            query: BlocksQuery(sinceID: sinceID, limit: limit),
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("block user since status \(sinceID ?? "(none)")")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Account].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    private struct BlocksQuery: GetQuery {
        private let sinceID: Pirtch.Entity.Status.ID?
        private let limit: Int?

        public init(
            sinceID: Pirtch.Entity.Status.ID?,
            limit: Int?
        ) {
            self.sinceID = sinceID
            self.limit = limit
        }

        var queryItems: [URLQueryItem]? {
            var items: [URLQueryItem] = []
            sinceID.flatMap { items.append(URLQueryItem(name: "since_id", value: $0)) }
            limit.flatMap { items.append(URLQueryItem(name: "limit", value: String($0))) }
            guard !items.isEmpty else { return nil }
            return items
        }
    }
    
}

extension Pirtch.API.Account {
 
    static func blockEndpointURL(domain: String, accountID: Pirtch.Entity.Account.ID) -> URL {
        let pathComponent = "accounts/" + accountID + "/block"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Block
    ///
    /// Block the given account. Clients should filter statuses from this account if received (e.g. due to a boost in the Home timeline).
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - accountID: id for account
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func block(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        let request = Pirtch.API.post(
            url: blockEndpointURL(domain: domain, accountID: accountID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("block \(accountID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}

extension Pirtch.API.Account {
 
    static func unblockEndpointURL(domain: String, accountID: Pirtch.Entity.Account.ID) -> URL {
        let pathComponent = "accounts/" + accountID + "/unblock"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Unblock
    ///
    /// Unblock the given account.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - accountID: id for account
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func unblock(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        let request = Pirtch.API.post(
            url: unblockEndpointURL(domain: domain, accountID: accountID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("unblock \(accountID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}

extension Pirtch.API.Account {

    public enum MuteQueryType {
        case mute
        case unmute
    }
    
    public static func mute(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        muteQueryType: MuteQueryType,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        switch muteQueryType {
        case .mute:
            return mute(session: session, domain: domain, accountID: accountID, authorization: authorization)
        case .unmute:
            return unmute(session: session, domain: domain, accountID: accountID, authorization: authorization)
        }
    }

}

extension Pirtch.API.Account {
 
    static func mutekEndpointURL(domain: String, accountID: Pirtch.Entity.Account.ID) -> URL {
        let pathComponent = "accounts/" + accountID + "/mute"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Mute
    ///
    /// Mute the given account. Clients should filter statuses and notifications from this account, if received (e.g. due to a boost in the Home timeline).
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - accountID: id for account
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func mute(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        let request = Pirtch.API.post(
            url: mutekEndpointURL(domain: domain, accountID: accountID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("mute \(accountID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}

extension Pirtch.API.Account {
 
    static func unmutekEndpointURL(domain: String, accountID: Pirtch.Entity.Account.ID) -> URL {
        let pathComponent = "accounts/" + accountID + "/unmute"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Unmute
    ///
    /// Unmute the given account.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/4/1
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - accountID: id for account
    ///   - authorization: User token.
    /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
    public static func unmute(
        session: URLSession,
        domain: String,
        accountID: Pirtch.Entity.Account.ID,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Relationship>, Error>  {
        let request = Pirtch.API.post(
            url: unmutekEndpointURL(domain: domain, accountID: accountID),
            query: nil,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("unmute \(accountID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Relationship.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}

extension Pirtch.API.Account {
    
       static func mutesEndpointURL(
        domain: String
       ) -> URL {
           return Pirtch.API.endpointURL(domain: domain)
               .appendingPathComponent("mutes")
       }
       
       /// View all mutes
       ///
       /// View your mutes. See also accounts/:id/{mute,unmute}.
       ///
       /// - Since: 0.0.0
       /// - Version: 3.3.0
       /// # Last Update
       ///   2021/4/1
       /// # Reference
       ///   [Document](https://docs.joinmastodon.org/methods/accounts/)
       /// - Parameters:
       ///   - session: `URLSession`
       ///   - domain: Pirtch instance domain. e.g. "example.com"
       ///   - accountID: id for account
       ///   - authorization: User token.
       /// - Returns: `AnyPublisher` contains `Relationship` nested in the response
       public static func mutes(
           session: URLSession,
           domain: String,
           sinceID: Pirtch.Entity.Status.ID? = nil,
           limit: Int?,
           authorization: Pirtch.API.OAuth.Authorization
       ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Account]>, Error>  {
           let request = Pirtch.API.get(
                url: mutesEndpointURL(domain: domain),
                query: MutesQuery(sinceID: sinceID, limit: limit),
                authorization: authorization
           )
           RateLimitViewModel.shared.didMakeRequest("get list of mutes")
           return session.dataTaskPublisher(for: request)
               .tryMap { data, response in
                   let value = try Pirtch.API.decode(type: [Pirtch.Entity.Account].self, from: data, response: response)
                   return Pirtch.Response.Content(value: value, response: response)
               }
               .eraseToAnyPublisher()
           
           struct MutesQuery: GetQuery {
               private let sinceID: Pirtch.Entity.Status.ID?
               private let limit: Int?

               public init(
                   sinceID: Pirtch.Entity.Status.ID?,
                   limit: Int?
               ) {
                   self.sinceID = sinceID
                   self.limit = limit
               }

               var queryItems: [URLQueryItem]? {
                   var items: [URLQueryItem] = []
                   sinceID.flatMap { items.append(URLQueryItem(name: "since_id", value: $0)) }
                   limit.flatMap { items.append(URLQueryItem(name: "limit", value: String($0))) }
                   guard !items.isEmpty else { return nil }
                   return items
               }
           }
       }
}
