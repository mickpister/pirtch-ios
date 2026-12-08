//
//  APIService+Marker.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 2/24/25.
//

import PirtchSDK

extension APIService {
    
    public func lastReadMarkers(
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Marker {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.Marker.lastReadMarkers(domain: domain, session: session, authorization: authorization)

        return response
    }
}
