//
//  APIService+Instance.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-2-5.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    public func instance(
        domain: String,
        authenticationBox: PirtchAuthenticationBox?
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Instance>, Error> {
        return Pirtch.API.Instance.instance(session: session, authorization: authenticationBox?.userAuthorization, domain: domain)
    }
    
    public func instance(
        domain: String,
        authenticationBox: PirtchAuthenticationBox?
    ) async throws -> Pirtch.Entity.Instance {
        return try await Pirtch.API.Instance.instance(session: session, authorization: authenticationBox?.userAuthorization, domain: domain)
    }
    
    public func instanceV2(
        domain: String,
        authenticationBox: PirtchAuthenticationBox?
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.V2.Instance>, Error> {
        return Pirtch.API.V2.Instance.instance(session: session, authorization: authenticationBox?.userAuthorization, domain: domain)
    }
    public func instanceV2(
        domain: String,
        authenticationBox: PirtchAuthenticationBox?
    ) async throws -> Pirtch.Entity.V2.Instance {
        return try await Pirtch.API.V2.Instance.instance(session: session, authorization: authenticationBox?.userAuthorization, domain: domain)
    }

    public func extendedDescription(
        domain: String,
        authenticationBox: PirtchAuthenticationBox?
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.ExtendedDescription>, Error> {
        return Pirtch.API.Instance.extendedDescription(session: session, authorization: authenticationBox?.userAuthorization, domain: domain)
    }
    
    public func translationLanguages(
        domain: String,
        authenticationBox: PirtchAuthenticationBox?
    ) -> AnyPublisher<Pirtch.Response.Content<TranslationLanguages>, Error> {
        return Pirtch.API.Instance.translationLanguages(session: session, authorization: authenticationBox?.userAuthorization, domain: domain)
    }
}
