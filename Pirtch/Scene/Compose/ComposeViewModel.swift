//
//  ComposeViewModel.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-11.
//

import PirtchSDK
import PirtchAsset
import PirtchCore
import PirtchLocalization
import PirtchUI
import SwiftUI

final class ComposeViewModel {

    enum Context {
        case composeStatus(quoting: (Pirtch.Entity.Status, ()->AnyView)?)
        case editStatus(status: Pirtch.Entity.Status, statusSource: Pirtch.Entity.StatusSource, quoting: (()->AnyView)?)
        case mentioning(account: Pirtch.Entity.Account, privately: Bool)
    }

    let id = UUID()
    
    // input
    let authenticationBox: PirtchAuthenticationBox
    let composeContext: Context
    let destination: ComposeContentViewModel.Destination
    let initialContent: String

    // output
    let postPublishCompletion: ((PublishCompletionStatus)->())?
    
    // UI & UX
    @Published var title: String
    
    init(
        authenticationBox: PirtchAuthenticationBox,
        composeContext: ComposeViewModel.Context,
        destination: ComposeContentViewModel.Destination,
        initialContent: String = "",
        completion: ((PublishCompletionStatus)->())? = nil
    ) {
        self.authenticationBox = authenticationBox
        self.destination = destination
        self.initialContent = initialContent
        self.composeContext = composeContext
        // end init
        
        let title: String
        
        switch composeContext {
        case .composeStatus:
            switch destination {
            case .topLevel:
                title = L10n.Scene.Compose.Title.newPost
            case .reply:
                title = L10n.Scene.Compose.Title.newReply
            }
        case .editStatus:
            title = L10n.Scene.Compose.Title.editPost
        case .mentioning:
            title = L10n.Scene.Compose.Title.newPost
        }
        
        self.title = title
        
        self.postPublishCompletion = completion
    }
}
