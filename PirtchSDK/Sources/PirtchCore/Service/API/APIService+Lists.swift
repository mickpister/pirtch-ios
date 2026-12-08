//
//  APIService+Lists.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 8/13/26.
//

import Foundation
import Combine
import PirtchSDK

extension Notification.Name {
    public static let listsDidChange = Notification.Name(rawValue: "org.joinpirtch.app.lists-changed")
}

extension APIService {
    public func createList(
        authenticationBox: PirtchAuthenticationBox,
        listName: String,
        repliesPolicy: Pirtch.Entity.ReplyPolicy,
        removeFromHomeFeed: Bool
    ) async throws -> Pirtch.Entity.List {
        
        let response = try await Pirtch.API.Lists.createList(
            listName: listName,
            replyPolicy: repliesPolicy,
            removeFromHome: removeFromHomeFeed,
            session: .shared,
            domain: authenticationBox.domain,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        NotificationCenter.default.post(name: .listsDidChange, object: nil)
        
        return response.value
    }
}
