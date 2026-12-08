//
//  APIService+Media.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-18.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {

    public func uploadMedia(
        domain: String,
        query: Pirtch.API.Media.UploadMediaQuery,
        pirtchAuthenticationBox: PirtchAuthenticationBox,
        needsFallback: Bool
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Attachment>, Error> {
        if needsFallback {
            return uploadMediaV1(domain: domain, query: query, pirtchAuthenticationBox: pirtchAuthenticationBox)
        } else {
            return uploadMediaV2(domain: domain, query: query, pirtchAuthenticationBox: pirtchAuthenticationBox)
        }
    }
 
    private func uploadMediaV1(
        domain: String,
        query: Pirtch.API.Media.UploadMediaQuery,
        pirtchAuthenticationBox: PirtchAuthenticationBox
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Attachment>, Error> {
        let authorization = pirtchAuthenticationBox.userAuthorization

        return Pirtch.API.Media.uploadMedia(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        )
    }

    private func uploadMediaV2(
        domain: String,
        query: Pirtch.API.Media.UploadMediaQuery,
        pirtchAuthenticationBox: PirtchAuthenticationBox
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Attachment>, Error> {
        let authorization = pirtchAuthenticationBox.userAuthorization

        return Pirtch.API.V2.Media.uploadMedia(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        )
        .eraseToAnyPublisher()
    }

}

extension APIService {

    public func getMedia(
        attachmentID: Pirtch.Entity.Attachment.ID,
        pirtchAuthenticationBox: PirtchAuthenticationBox
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Attachment>, Error> {
        let authorization = pirtchAuthenticationBox.userAuthorization

        return Pirtch.API.Media.getMedia(
            session: session,
            domain: pirtchAuthenticationBox.domain,
            attachmentID: attachmentID,
            authorization: authorization
        )
        .eraseToAnyPublisher()
    }
    
}

extension APIService {
    
    public func updateMedia(
        domain: String,
        attachmentID: Pirtch.Entity.Attachment.ID,
        query: Pirtch.API.Media.UpdateMediaQuery,
        pirtchAuthenticationBox: PirtchAuthenticationBox
    ) -> AnyPublisher<Pirtch.Response.Content<Pirtch.Entity.Attachment>, Error> {
        let authorization = pirtchAuthenticationBox.userAuthorization

        return Pirtch.API.Media.updateMedia(
            session: session,
            domain: domain,
            attachmentID: attachmentID,
            query: query,
            authorization: authorization
        )
    }
    
}
