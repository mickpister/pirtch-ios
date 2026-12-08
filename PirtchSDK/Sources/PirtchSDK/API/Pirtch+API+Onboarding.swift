//
//  Pirtch+API+Onboarding.swift
//  
//
//  Created by MainasuK Cirno on 2021-2-18.
//

import Foundation
import Combine

extension Pirtch.API.Onboarding {
    
    static var serversEndpointURL: URL { Pirtch.API.joinPirtchEndpointURL.appendingPathComponent("servers") }
    static var categoriesEndpointURL: URL { Pirtch.API.joinPirtchEndpointURL.appendingPathComponent("categories") }
    static var languagesEndpointURL: URL { Pirtch.API.joinPirtchEndpointURL.appendingPathComponent("languages") }
    static var defaultServersEndpointURL: URL { Pirtch.API.joinPirtchEndpointURL.appendingPathComponent("default-servers") }
 
    /// Fetch server list
    ///
    /// Using this endpoint to fetch booked servers
    ///
    /// # Last Update
    ///   2021/2/19
    /// # Reference
    ///   undocumented
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - query: `ServerQuery`
    /// - Returns: `AnyPublisher` contains `Server` nested in the response
    public static func servers(
        session: URLSession,
        query: ServersQuery
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Server]>, Error>  {
        let request = Pirtch.API.get(
            url: serversEndpointURL,
            query: query,
            authorization: nil
        )
        RateLimitViewModel.shared.didMakeRequest("fetch server list")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Server].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    /// Fetch server categories
    ///
    /// Using this endpoint to fetch booked categories
    ///
    /// # Last Update
    ///   2021/2/19
    /// # Reference
    ///   undocumented
    /// - Parameters:
    ///   - session: `URLSession`
    /// - Returns: `AnyPublisher` contains `Category` nested in the response
    public static func categories(
        session: URLSession
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Category]>, Error>  {
        let request = Pirtch.API.get(
            url: categoriesEndpointURL,
            query: nil,
            authorization: nil
        )
        RateLimitViewModel.shared.didMakeRequest("fetch server categories")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Category].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }

    /// Fetch server languages
    ///
    /// Using this endpoint to fetch booked languages
    ///
    /// # Last Update
    ///   2022/12/19
    /// # Reference
    ///   undocumented
    /// - Parameters:
    ///   - session: `URLSession`
    /// - Returns: `AnyPublisher` contains `Language` nested in the response
    public static func languages(
        session: URLSession
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Language]>, Error>  {
        let request = Pirtch.API.get(
            url: languagesEndpointURL,
            query: nil,
            authorization: nil
        )
        RateLimitViewModel.shared.didMakeRequest("fetch server languages")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Language].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }

    /// Fetch default servers
    ///
    /// Using this endpoint to fetch default servers
    ///
    /// # Last Update
    ///   2023/07/02
    /// # Reference
    ///   undocumented
    /// - Parameters:
    ///   - session: `URLSession`
    /// - Returns: `AnyPublisher` contains `Language` nested in the response
    public static func defaultServers(
        session: URLSession
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.DefaultServer]>, Error>  {
        let request = Pirtch.API.get(url: defaultServersEndpointURL)
        RateLimitViewModel.shared.didMakeRequest("fetch default servers")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.DefaultServer].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }

}

extension Pirtch.API.Onboarding {

    public struct ServersQuery: GetQuery {
        public let language: String?
        public let category: String?
        /// Check if registrations need to be manually approved or not (or it doesn't matter)
        public let registrations: String?
        
        public init(language: String?, category: String?, registrations: String?) {
            self.language = language
            self.category = category
            self.registrations = registrations
        }
        
        var queryItems: [URLQueryItem]? {
            var items: [URLQueryItem] = []
            language.flatMap { items.append(URLQueryItem(name: "language", value: $0)) }
            category.flatMap { items.append(URLQueryItem(name: "category", value: $0)) }
            registrations.flatMap { items.append(URLQueryItem(name: "registrations", value: $0)) }
            guard !items.isEmpty else { return nil }
            return items
        }
    }
    
}
