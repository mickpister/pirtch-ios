//
//  APIService+Collections.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 4/29/26.
//

import PirtchSDK

extension APIService {
    
    public func collections(
        accountID: Pirtch.Entity.Account.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.CollectionsList> {
        let authorization = authenticationBox.userAuthorization
        let response = try await Pirtch.API.Collections.getCollectionsFromAccount(
            session: session,
            domain: authenticationBox.domain,
            accountID: accountID,
            authorization: authorization
        )
        
        return response
    }
    
    public func removeFromCollection(
        collectionID: Pirtch.Entity.Collection.ID,
        collectionMemberID: Pirtch.Entity.CollectionMember.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws {
        let authorization = authenticationBox.userAuthorization
        try await Pirtch.API.Collections.removeFromCollection(
            session: session,
            domain: authenticationBox.domain,
            collectionID: collectionID,
            itemID: collectionMemberID,
            authorization: authorization
        )
    }
    
    public func createCollection(
        _ query: Pirtch.API.Collections.CreateCollectionQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Collection> {
        let authorization = authenticationBox.userAuthorization
        let response = try await Pirtch.API.Collections.createCollection(session: session,
                                                                           domain: authenticationBox.domain,
                                                                           query: query,
                                                                           authorization: authorization)
        return response
    }
    
    public func collection(
        id: Pirtch.Entity.Collection.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.CollectionWithAccounts> {
        try await Pirtch.API.Collections.getCollection(session: session, domain: authenticationBox.domain, collectionID: id, authorization: authenticationBox.userAuthorization)
    }
    
    public func updateCollection(
        collectionID: Pirtch.Entity.Collection.ID,
        query: Pirtch.API.Collections.UpdateCollectionQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Collection> {
        try await Pirtch.API.Collections.updateCollection(session: session, domain: authenticationBox.domain, collectionID: collectionID, query: query, authorization: authenticationBox.userAuthorization)
    }
    
    public func addAccountToCollection(
        collectionID: Pirtch.Entity.Collection.ID,
        accountID: Pirtch.Entity.Account.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.CollectionMember> {
        try await Pirtch.API.Collections.addAccountToCollection(session: session, domain: authenticationBox.domain, collectionID: collectionID, accountID: accountID, authorization: authenticationBox.userAuthorization)
    }
    
    public func deleteCollectionItem(
        collectionID: Pirtch.Entity.Collection.ID,
        itemID: Pirtch.Entity.CollectionMember.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws {
        try await Pirtch.API.Collections.deleteCollectionItem(session: session, domain: authenticationBox.domain, collectionID: collectionID, itemID: itemID, authorization: authenticationBox.userAuthorization)
    }
    
    public func deleteCollection(
        collectionID: Pirtch.Entity.Collection.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws {
        try await Pirtch.API.Collections.deleteCollection(session: session, domain: authenticationBox.domain, collectionID: collectionID, authorization: authenticationBox.userAuthorization)
    }
}
