//
//  APIService+Preferences.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 10/14/26.
//

import PirtchSDK

extension APIService {
    public func preferences(authBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Preferences {
        return try await Pirtch.API.Preferences.preferences(domain: authBox.domain, session: session, authorization: authBox.userAuthorization)
    }
}
