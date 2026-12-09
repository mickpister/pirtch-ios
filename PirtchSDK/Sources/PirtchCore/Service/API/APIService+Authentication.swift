//
//  APIService+Authentication.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021/2/2.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
 
    public func userAccessToken(
        domain: String,
        clientID: String,
        clientSecret: String,
        redirectURI: String,
        code: String
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Token>, Error> {
        let query = Pirtch.API.OAuth.AccessTokenQuery(
            clientID: clientID,
            clientSecret: clientSecret,
            redirectURI: redirectURI,
            code: code,
            grantType: "authorization_code"
        )
        return Pirtch.API.OAuth.accessToken(
            session: session,
            domain: domain,
            query: query
        )
    }
    
    public func applicationAccessToken(
        domain: String,
        clientID: String,
        clientSecret: String,
        redirectURI: String
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Token>, Error> {
        let query = Pirtch.API.OAuth.AccessTokenQuery(
            clientID: clientID,
            clientSecret: clientSecret,
            redirectURI: redirectURI,
            code: nil,
            grantType: "client_credentials"
        )
        return Pirtch.API.OAuth.accessToken(
            session: session,
            domain: domain,
            query: query
        )
    }

    public func userAccessToken(
        domain: String,
        clientID: String,
        clientSecret: String,
        redirectURI: String,
        code: String
    ) async throws -> Pirtch.Entity.Token {
        let query = Pirtch.API.OAuth.AccessTokenQuery(
            clientID: clientID,
            clientSecret: clientSecret,
            redirectURI: redirectURI,
            code: code,
            grantType: "authorization_code"
        )
        return try await Pirtch.API.OAuth.accessToken(
            session: session,
            domain: domain,
            query: query
        )
    }
    
    public func applicationAccessToken(
        domain: String,
        clientID: String,
        clientSecret: String,
        redirectURI: String
    ) async throws -> Pirtch.Entity.Token {
        let query = Pirtch.API.OAuth.AccessTokenQuery(
            clientID: clientID,
            clientSecret: clientSecret,
            redirectURI: redirectURI,
            code: nil,
            grantType: "client_credentials"
        )
        return try await Pirtch.API.OAuth.accessToken(
            session: session,
            domain: domain,
            query: query
        )
    }
    
}
