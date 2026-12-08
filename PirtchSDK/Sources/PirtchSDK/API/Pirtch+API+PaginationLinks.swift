//
//  Pirtch+API+PaginationLinks.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 11/17/25.
//

import Foundation
import Combine

extension Pirtch.API.Timeline {
    public static func statuses(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Status]>, Error>  {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch statuses from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Status].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func accounts(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Account]>, Error> {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch accounts from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Account].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func hashtags(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Tag]>, Error>  {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch hashtags from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Tag].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func links(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Card]>, Error>  {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch links from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Card].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func suggestionAccounts(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.V2.SuggestionAccount]>, Error> {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch suggested accounts from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.V2.SuggestionAccount].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func groupedNotifications(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.GroupedNotificationsResults>, Error>  {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch grouped notifications from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: Pirtch.Entity.GroupedNotificationsResults.self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func notificationRequests(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.NotificationRequest]>, Error> {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch notification requests from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.NotificationRequest].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public static func ungroupedNotifications(
        session: URLSession,
        url: URL,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Notification]>, Error>  {
        let request = Pirtch.API.get(
            fromPrecompiledUrl: url,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("fetch ungrouped notifications from precompiled url")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Notification].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
}
