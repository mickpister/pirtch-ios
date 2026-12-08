//
//  APIService+Settings.swift
//  Pirtch
//
//  Created by ihugo on 2021/4/9.
//

import Combine
import Foundation
import PirtchSDK

extension APIService {
 
    public func subscribeToPushNotifications(
        query: Pirtch.API.Subscriptions.CreateSubscriptionQuery,
        pirtchAuthenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Subscription {
        let authorization = pirtchAuthenticationBox.userAuthorization
        let domain = pirtchAuthenticationBox.domain
        
        let responseContent = try await Pirtch.API.Subscriptions.createSubscription(
            session: session,
            domain: domain,
            authorization: authorization,
            query: query
        )
        
        let newSubscription = responseContent.value
        return newSubscription
    }
    
    func cancelSubscription(
        domain: String,
        authorization: Pirtch.API.OAuth.Authorization
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.EmptySubscription> {
        let response = try await Pirtch.API.Subscriptions.removeSubscription(
            session: session,
            domain: domain,
            authorization: authorization
        ).singleOutput()
        
        return response
    }

}

