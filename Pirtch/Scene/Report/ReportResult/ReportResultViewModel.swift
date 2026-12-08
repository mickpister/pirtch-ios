//
//  ReportResultViewModel.swift
//  Pirtch
//
//  Created by MainasuK on 2022-2-8.
//

import Combine
import Foundation
import PirtchSDK
import UIKit
import PirtchAsset
import PirtchCore
import PirtchUI
import PirtchLocalization

class ReportResultViewModel: ObservableObject {
    // input
    let authenticationBox: PirtchAuthenticationBox
    let account: Pirtch.Entity.Account
    private(set) var relationship: Pirtch.Entity.Relationship
    let isReported: Bool
    
    var headline: String {
        isReported ? L10n.Scene.Report.reportSentTitle : L10n.Scene.Report.StepFinal.dontWantToSeeThis
    }
    @Published var bottomPaddingHeight: CGFloat = .zero
    @Published var backgroundColor: UIColor = Asset.Scene.Report.background.color
    
    @Published var isRequestFollow = false
    @Published var isRequestMute = false
    @Published var isRequestBlock = false
    
    // output
    @Published var avatarURL: URL?
    @Published var username: String = ""

    let muteActionPublisher = PassthroughSubject<Void, Never>()
    let followActionPublisher = PassthroughSubject<Void, Never>()
    let blockActionPublisher = PassthroughSubject<Void, Never>()
    
    init(
        authenticationBox: PirtchAuthenticationBox,
        account: Pirtch.Entity.Account,
        relationship: Pirtch.Entity.Relationship,
        isReported: Bool
    ) {
        self.authenticationBox = authenticationBox
        self.account = account
        self.relationship = relationship
        self.isReported = isReported
        // end init
        
        Task { @MainActor in
            
            self.avatarURL = account.avatarImageURL()
            self.username = account.username

        }   // end Task
    }

    func updateRelationship(_ newRelationship: Pirtch.Entity.Relationship) {
        relationship = newRelationship
        FeedCoordinator.shared.publishUpdate(.relationship(PirtchAccount.Relationship.isNotMe(.init(newRelationship, fetchedAt: .now))))
    }
}


