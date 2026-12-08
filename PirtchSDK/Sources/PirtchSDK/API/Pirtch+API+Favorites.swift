//
//  Pirtch+API+Favorites.swift
//
//
//  Created by sxiaojian on 2021/2/7.
//

import Combine
import Foundation

extension Pirtch.API.Favorites {
    
    static func favoritesStatusesEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("favourites")
    }

    /// Favourited statuses
    ///
    /// Using this endpoint to view the favourited list for user
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/3/3
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/favourites/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Server` nested in the response
    public static func favoritedStatus(
        domain: String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization,
        query: Pirtch.API.Favorites.FavoriteStatusesQuery
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Status]>, Error> {
        let url = favoritesStatusesEndpointURL(domain: domain)
        let request = Pirtch.API.get(url: url, query: query, authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("get favorites")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Status].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public struct FavoriteStatusesQuery: GetQuery, PagedQueryType {
        
        public var limit: Int?
        public var minID: String?
        public var maxID: String?
        public var sinceID: Pirtch.Entity.Status.ID?
        
        public init(limit: Int? = nil, minID: String? = nil, maxID: String? = nil, sinceID: String? = nil) {
            self.limit = limit
            self.minID = minID
            self.maxID = maxID
            self.sinceID = sinceID
        }
        
        var queryItems: [URLQueryItem]? {
            var items: [URLQueryItem] = []
            if let limit = self.limit {
                items.append(URLQueryItem(name: "limit", value: String(limit)))
            }
            if let minID = self.minID {
                items.append(URLQueryItem(name: "min_id", value: minID))
            }
            if let maxID = self.maxID {
                items.append(URLQueryItem(name: "max_id", value: maxID))
            }
            if let sinceID = self.sinceID {
                items.append(URLQueryItem(name: "since_id", value: sinceID))
            }
            guard !items.isEmpty else { return nil }
            return items
        }
    }
    
}

extension Pirtch.API.Favorites {
    
    static func favoriteActionEndpointURL(domain: String, statusID: String, favoriteKind: FavoriteKind) -> URL {
        var actionString: String
        switch favoriteKind {
        case .create:
            actionString = "/favourite"
        case .destroy:
            actionString = "/unfavourite"
        }
        let pathComponent = "statuses/" + statusID + actionString
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }

    /// Favourite / Undo Favourite
    ///
    /// Add a status to your favourites list / Remove a status from your favourites list
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/3/3
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: Pirtch status id
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Server` nested in the response
    public static func favorites(
        domain: String,
        statusID: String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization,
        favoriteKind: FavoriteKind
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Status>, Error> {
        let url: URL = favoriteActionEndpointURL(domain: domain, statusID: statusID, favoriteKind: favoriteKind)
        var request = Pirtch.API.post(url: url, query: nil, authorization: authorization)
        request.httpMethod = "POST"
        switch favoriteKind {
        case .create:
            RateLimitViewModel.shared.didMakeRequest("add to favorites \(statusID)")
        case .destroy:
            RateLimitViewModel.shared.didMakeRequest("remove from favorites \(statusID)")
        }
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Status.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public enum FavoriteKind {
        case create
        case destroy
    }
    
}

extension Pirtch.API.Favorites {
    
    static func favoriteByUserListsEndpointURL(domain: String, statusID: String) -> URL {
        let pathComponent = "statuses/" + statusID + "/favourited_by"
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }

    /// Favourited by
    ///
    /// View who favourited a given status.
    ///
    /// - Since: 0.0.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2021/3/3
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: Pirtch status id
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Server` nested in the response
    public static func favoriteBy(
        domain: String,
        statusID: String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Account]>, Error> {
        let url = favoriteByUserListsEndpointURL(domain: domain, statusID: statusID)
        let request = Pirtch.API.get(url: url, query: nil, authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("get list of who favorited \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Account].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
}
