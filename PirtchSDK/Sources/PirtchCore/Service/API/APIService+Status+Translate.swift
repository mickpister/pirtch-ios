//
//  APIService+Status+Translate.swift
//  Pirtch
//
//  Created by Marcus Kida on 02.12.2022.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {

    public func translateStatus(
        statusID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Translation> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        let targetLanguage = Bundle.main.preferredLocalizations.first

        let response = try await Pirtch.API.Statuses.translate(
            session: session,
            domain: domain,
            statusID: statusID,
            authorization: authorization,
            targetLanguage: targetLanguage
        ).singleOutput()
        
        return response
    }

}
