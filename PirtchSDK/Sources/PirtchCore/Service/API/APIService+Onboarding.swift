//
//  APIService+Onboarding.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-2-19.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
 
    public func servers(
        language: String? = nil,
        category: String? = nil,
        registrations: String? = nil
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Server]>, Error> {
        let query = Pirtch.API.Onboarding.ServersQuery(language: language, category: category, registrations: registrations)
        return Pirtch.API.Onboarding.servers(session: session, query: query)
    }
    
    public func categories() -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Category]>, Error> {
        return Pirtch.API.Onboarding.categories(session: session)
    }
    
    public static func stubCategories() -> [Pirtch.Entity.Category] {
        return Pirtch.Entity.Category.Kind.allCases.map { kind in
            return Pirtch.Entity.Category(category: kind.rawValue, serversCount: 0)
        }
    }

    public func languages() -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Language]>, Error> {
        return Pirtch.API.Onboarding.languages(session: session)
    }

    public func defaultServers() -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.DefaultServer]>, Error> {
        return Pirtch.API.Onboarding.defaultServers(session: session)
    }
}
