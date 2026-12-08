//
//  PirtchConfirmEmailViewModel.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/2/23.
//

import Foundation
import PirtchCore
import PirtchSDK

final class PirtchConfirmEmailViewModel {
    // input
    var email: String?  // nil for web sign ups
    let authenticateInfo: AuthenticationViewModel.AuthenticateInfo
    let userToken: Pirtch.Entity.Token
    let updateCredentialQuery: Pirtch.API.Account.UpdateCredentialQuery?

    let timestampUpdatePublisher = Timer.publish(every: 4.0, on: .main, in: .common)
        .autoconnect()
        .share()
        .eraseToAnyPublisher()

    init(
        email: String?,
        authenticateInfo: AuthenticationViewModel.AuthenticateInfo,
        userToken: Pirtch.Entity.Token,
        updateCredentialQuery: Pirtch.API.Account.UpdateCredentialQuery?
    ) {
        self.email = email
        self.authenticateInfo = authenticateInfo
        self.userToken = userToken
        self.updateCredentialQuery = updateCredentialQuery
    }

    #if DEBUG || SNAPSHOT
    init() {
        self.email = "example.com"
        self.authenticateInfo = AuthenticationViewModel.AuthenticateInfo(
            domain: "",
            application: Pirtch.Entity.Application(name: "", website: nil, vapidKey: nil, redirectURI: nil, clientID: "clientID", clientSecret: "clientSecret")
        )!
        self.userToken = Pirtch.Entity.Token(accessToken: "", tokenType: "", scope: "", createdAt: Date())
        self.updateCredentialQuery = Pirtch.API.Account.UpdateCredentialQuery(discoverable: nil, bot: nil, displayName: nil, note: nil, avatar: nil, header: nil, locked: nil, source: nil, fieldsAttributes: nil)
    }
    #endif
}
