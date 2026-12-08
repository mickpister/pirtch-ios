//
//  Pirtch+API+Bookmarks.swift
//  
//
//  Created by ProtoLimit on 2022/07/28.
//

import Combine
import Foundation

extension Pirtch.API.Bookmarks {
    
    static func bookmarksStatusesEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent("bookmarks")
    }
    
    /// Bookmarked statuses
    ///
    /// Using this endpoint to view the bookmarked list for user
    ///
    /// - Since: 3.1.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2022/7/28
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/accounts/bookmarks/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Server` nested in the response
    public static func bookmarkedStatus(
        domain: String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization,
        query: Pirtch.API.Bookmarks.BookmarkStatusesQuery
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Status]>, Error> {
        let url = bookmarksStatusesEndpointURL(domain: domain)
        let request = Pirtch.API.get(url: url, query: query, authorization: authorization)
        RateLimitViewModel.shared.didMakeRequest("get bookmarks")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Status].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public struct BookmarkStatusesQuery: GetQuery, PagedQueryType {
        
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

extension Pirtch.API.Bookmarks {
    
    static func bookmarkActionEndpointURL(domain: String, statusID: String, bookmarkKind: BookmarkKind) -> URL {
        var actionString: String
        switch bookmarkKind {
        case .create:
            actionString = "/bookmark"
        case .destroy:
            actionString = "/unbookmark"
        }
        let pathComponent = "statuses/" + statusID + actionString
        return Pirtch.API.endpointURL(domain: domain).appendingPathComponent(pathComponent)
    }
    
    /// Bookmark / Undo Bookmark
    ///
    /// Add a status to your bookmarks list / Remove a status from your bookmarks list
    ///
    /// - Since: 3.1.0
    /// - Version: 3.3.0
    /// # Last Update
    ///   2022/7/28
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/statuses/)
    /// - Parameters:
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - statusID: Pirtch status id
    ///   - session: `URLSession`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `Server` nested in the response
    public static func bookmarks(
        domain: String,
        statusID: String,
        session: URLSession,
        authorization: Pirtch.API.OAuth.Authorization,
        bookmarkKind: BookmarkKind
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Status>, Error> {
        let url: URL = bookmarkActionEndpointURL(domain: domain, statusID: statusID, bookmarkKind: bookmarkKind)
        var request = Pirtch.API.post(url: url, query: nil, authorization: authorization)
        request.httpMethod = "POST"
        RateLimitViewModel.shared.didMakeRequest("add a bookmark for \(statusID)")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.Status.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }

    public enum BookmarkKind {
        case create
        case destroy
    }

}
