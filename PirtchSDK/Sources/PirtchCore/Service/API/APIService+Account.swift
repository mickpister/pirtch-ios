//
//  APIService+Account.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021/2/2.
//

import Foundation
import Combine
import PirtchCommon
import PirtchSDK

extension APIService {
    public func accountInfo(_ authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Account {
        let account = try await Pirtch.API.Account.verifyCredentials(session: session, domain: authenticationBox.domain, allowNonfunctional: false, authorization: authenticationBox.userAuthorization)
        
        PersistenceManager.shared.cacheAccount(account, forUserID: authenticationBox.authentication.userIdentifier())
        
        Task { await
            AuthenticationServiceProvider.shared.fetchPreferences(for: authenticationBox)
        }
        return account
    }
    
    public func accountInfo(domain: String, userID: String, authorization: Pirtch.API.OAuth.Authorization) async throws -> Pirtch.Entity.Account {
        let account = try await Pirtch.API.Account.accountInfo(
            session: session,
            domain: domain,
            userID: userID,
            authorization: authorization
        ).singleOutput().value
        return account
    }
    
    public func accountsInfo(userIDs: [String], authenticationBox: PirtchAuthenticationBox) async throws -> [Pirtch.Entity.Account.ID : Pirtch.Entity.Account] {
        let dedupedIds = Array(Set(userIDs))
        let chunkSize = 40
        var accountsDict = [String : Pirtch.Entity.Account]()
        for start in stride(from: 0, to: dedupedIds.count, by: chunkSize) { // asking for too many at once can cause an API error
            let end = min(start + chunkSize, dedupedIds.count)
            let chunk = Array(dedupedIds[start..<end])
            
            let accounts = try await Pirtch.API.Account.accountsInfo(
                session: session,
                domain: authenticationBox.domain,
                userIDs: chunk,
                authorization: authenticationBox.userAuthorization
            ).singleOutput().value
            
            for account in accounts {
                accountsDict[account.id] = account
            }
        }
        return accountsDict
    }
}

extension APIService {
    
    private func saveAndActivateVerifiedUser(account: Pirtch.Entity.Account,
                                             domain: String,
                                             clientID: String,
                                             clientSecret: String,
                                             authorization: Pirtch.API.OAuth.Authorization) async -> PirtchAuthenticationBox {
        let authentication = PirtchAuthentication.createFrom(domain: domain,
                                                               userID: account.id,
                                                               username: account.username,
                                                               appAccessToken: authorization.accessToken,  // TODO: swap app token
                                                               userAccessToken: authorization.accessToken,
                                                               clientID: clientID,
                                                               clientSecret: clientSecret,
                                                               accountCreatedAt: account.createdAt)
        PersistenceManager.shared.cacheAccount(account, forUserID: authentication.userIdentifier())
        let authBox = PirtchAuthenticationBox(authentication: authentication)
        let instance = await InstanceService.shared.updateInstance(authBox: authBox)
        let authenticationWithInstance = authentication.copy(instanceConfiguration: instance)
        let authBoxWithInstance = PirtchAuthenticationBox(authentication: authenticationWithInstance)
        AuthenticationServiceProvider.shared.activateAuthentication(authBoxWithInstance)
        return authBoxWithInstance
    }
    
    public func verifyAndActivateUser(
        domain: String,
        clientID: String,
        clientSecret: String,
        authorization: Pirtch.API.OAuth.Authorization
    ) async throws -> (Pirtch.Entity.Account, PirtchAuthenticationBox) {
        let account = try await Pirtch.API.Account.verifyCredentials(
            session: session,
            domain: domain,
            allowNonfunctional: false,
            authorization: authorization
        )
        let authBox = await self.saveAndActivateVerifiedUser(account: account, domain: domain, clientID: clientID, clientSecret: clientSecret, authorization: authorization)
        Task {
            await AuthenticationServiceProvider.shared.fetchPreferences(for: authBox)
        }
        return (account, authBox)
    }
    
    public func verifyCredentials(domain: String, allowNonfunctional: Bool, authorization: Pirtch.API.OAuth.Authorization) async throws -> Pirtch.Entity.Account {
        try await Pirtch.API.Account.verifyCredentials(session: session, domain: domain, allowNonfunctional: allowNonfunctional, authorization: authorization)
    }
    
    @discardableResult public func savePendingRegistration(account: Pirtch.Entity.Account,
                                                           domain: String,
                                                           clientID: String,
                                                           clientSecret: String,
                                                           authorization: Pirtch.API.OAuth.Authorization
    ) -> PirtchAuthenticationBox {
        let authentication = PirtchAuthentication.createFrom(domain: domain,
                                                               userID: account.id,
                                                               username: account.username,
                                                               appAccessToken: authorization.accessToken, // TODO: this is never actually used, should be deleted
                                                               userAccessToken: authorization.accessToken,
                                                               clientID: clientID,
                                                               clientSecret: clientSecret,
                                                               accountCreatedAt: account.createdAt,
                                                               registrationIsPending: true)
        PersistenceManager.shared.cacheAccount(account, forUserID: authentication.userIdentifier())
        let authBox = PirtchAuthenticationBox(authentication: authentication)
        AuthenticationServiceProvider.shared.addPendingRegistration(authBox)
        return authBox
    }
    
    public func accountUpdateCredentials(
        domain: String,
        query: Pirtch.API.Account.UpdateCredentialQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Account> {
        let response = try await Pirtch.API.Account.updateCredentials(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        ).singleOutput()
        
        PersistenceManager.shared.cacheAccount(response.value, forUserID: PirtchUserIdentifier(domain: domain, userID: response.value.id))
        NotificationCenter.default.post(name: .userFetched, object: nil)
        
        return response
    }
    
    public func accountRegister(
        domain: String,
        query: Pirtch.API.Account.RegisterQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) async throws -> Pirtch.Entity.Token {
        return try await Pirtch.API.Account.register(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        )
    }
    
    public func resendConfirmationEmail(
        domain: String,
        email: String? = nil,
        authorization: Pirtch.API.OAuth.Authorization
    ) async throws {
        try await Pirtch.API.Account.resendConfirmationEmail(session: session, domain: domain, email: email, authorization: authorization)
    }
    
    public func accountLookup(
        domain: String,
        query: Pirtch.API.Account.AccountLookupQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Account>, Error> {
        return Pirtch.API.Account.lookupAccount(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        )
    }
    
}

extension APIService {
    @discardableResult
    public func getFollowedTags(
        query: Pirtch.API.Account.FollowedTagsQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Tag]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let followedTags = try await Pirtch.API.Account.followedTags(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        ).singleOutput()

        return followedTags
    }
    
    public func getLists(authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.List]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let lists = try await Pirtch.API.Lists.getLists(
            session: session,
            domain: domain,
            authorization: authorization
        ).singleOutput()
        
        return lists
    }
}

extension APIService {
    public func fetchNotMeUser(username: String, domain: String, authenticationBox: PirtchAuthenticationBox)
    async throws -> Pirtch.Entity.Account? {
        let query = Pirtch.API.Account.AccountLookupQuery(acct: "\(username)@\(domain)")
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.Account.lookupAccount(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authorization
        ).singleOutput()

        let fetchedAccount = response.value
        
        
        return fetchedAccount
    }
}

extension APIService {
    public func featureAccount(_ accountID: Pirtch.Entity.Account.ID, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.featureAccount(
            session: session,
            domain: authenticationBox.domain,
            accountToFeature: accountID,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        let updatedRelationship = response.value
        return updatedRelationship
    }
    
    public func stopFeaturingAccount(_ accountID: Pirtch.Entity.Account.ID, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.stopFeaturingAccount(
            session: session,
            domain: authenticationBox.domain,
            accountToStopFeaturing: accountID,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        let updatedRelationship = response.value
        return updatedRelationship
    }
    
    public func removeFollower(_ accountID: Pirtch.Entity.Account.ID, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.removeFromFollowers(
            session: session,
            domain: authenticationBox.domain,
            accountToRemove: accountID,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        let updatedRelationship = response.value
        return updatedRelationship
    }
    
    public func setPersonalNote(_ accountID: Pirtch.Entity.Account.ID, note: String, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.setPersonalNote(
            session: session,
            domain: authenticationBox.domain,
            account: accountID,
            note: note,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        let updatedRelationship = response.value
        return updatedRelationship
    }
}

extension APIService {
    public func updateTabDisplaySettings(showFeaturedTab: Bool, showMediaTab: Bool, showMediaReplies: Bool, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Profile {
        let response = try await Pirtch.API.Account.updateTabDisplaySettings(
            session: session,
            domain: authenticationBox.domain,
            query: Pirtch.API.Account.UpdateTabDisplaySettingsQuery(showFeaturedTab:  showFeaturedTab, showMediaTab: showMediaTab, showMediaReplies:  showMediaReplies),
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        let updated = response.value
        return updated
    }
}
