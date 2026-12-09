//
//  APIService+Report.swift
//  Pirtch
//
//  Created by ihugo on 2021/4/19.
//

import Foundation
import PirtchSDK
import Combine

extension APIService {
 
    public func report(
        query: Pirtch.API.Reports.FileReportQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Bool> {
        let response = try await Pirtch.API.Reports.fileReport(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
}
