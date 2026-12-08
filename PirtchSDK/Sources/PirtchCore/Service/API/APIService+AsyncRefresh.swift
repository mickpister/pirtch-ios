//
//  APIService+AsyncRefresh.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 11/21/25.
//
import PirtchSDK

extension APIService {
    public func fetchAsyncRefreshUpdate(
        forAsyncRefreshID refreshID: String,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.AsyncRefresh {
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.AsyncRefresh>, Error>
        do {
            let response = try await Pirtch.API.AsyncRefresh.updatedAsyncRefresh(
                domain: authenticationBox.domain,
                asyncRefreshID: refreshID,
                session: session,
                authorization: authenticationBox.userAuthorization,
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response.value
    }
}
