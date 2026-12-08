//
//  APIService+App.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021/2/2.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    #if DEBUG
    private static let clientName = "Pirtch for iOS (Development)"
    #else
    private static let clientName = "Pirtch for iOS"
    #endif

    private static let appWebsite = "https://app.joinmastodon.org/ios"
    
    public func createApplication(domain: String) async throws -> Pirtch.Entity.Application {
        let query = Pirtch.API.App.CreateQuery(
            clientName: APIService.clientName,
            redirectURIs: APIService.oauthCallbackURL,
            website: APIService.appWebsite
        )
        return try await Pirtch.API.App.create(
            session: session,
            domain: domain,
            query: query
        )
    }

}

