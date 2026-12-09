// Copyright © 2023 Mastodon gGmbH. All rights reserved.

import Foundation
import PirtchSDK

extension APIService {

    public func getStatusSource(
        forStatusID statusID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Response.Content<Pirtch.Entity.StatusSource> {
            let domain = authenticationBox.domain
            let authorization = authenticationBox.userAuthorization

            let response = try await Pirtch.API.Statuses.statusSource(
                forStatusID: statusID,
                session: session,
                domain: domain,
                authorization: authorization).singleOutput()

            return response
        }

    public func getHistory(
        forStatusID statusID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Response.Content<[Pirtch.Entity.StatusEdit]> {
            let domain = authenticationBox.domain
            let authorization = authenticationBox.userAuthorization

            let response = try await Pirtch.API.Statuses.editHistory(
                forStatusID: statusID,
                session: session,
                domain: domain,
                authorization: authorization).singleOutput()

            return response
        }
    
    public func publishStatusEdit(
        forStatusID statusID: Pirtch.Entity.Status.ID,
        editStatusQuery: Pirtch.API.Statuses.EditStatusQuery,
        authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Response.Content<Pirtch.Entity.Status> {
            let domain = authenticationBox.domain
            let authorization = authenticationBox.userAuthorization
            
            let response = try await Pirtch.API.Statuses.editStatus(
                forStatusID: statusID,
                editStatusQuery: editStatusQuery,
                session: session,
                domain: domain,
                authorization: authorization).singleOutput()

            return response
        }
}
