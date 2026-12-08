//
//  ReportStatusViewModel.swift
//  Pirtch
//
//  Created by MainasuK on 2022-5-10.
//

import Combine
import Foundation
import GameplayKit
import PirtchSDK
import OrderedCollections
import UIKit
import PirtchCore
import SwiftUI

class ReportStatusViewModel {
    
    var disposeBag = Set<AnyCancellable>()

    weak var delegate: ReportStatusViewControllerDelegate?
    
    // input
    let context: AppContext
    let authenticationBox: PirtchAuthenticationBox
    let account: Pirtch.Entity.Account
    let status: PirtchStatus?
    let dataController: StatusDataController

    @Published var isSkip = false
    @Published var selectStatuses = OrderedSet<PirtchStatus>()
    
    private var postViewModels = [Pirtch.Entity.Status.ID : PirtchPostViewModel]()
    
    // output
    var diffableDataSource: UITableViewDiffableDataSource<ReportSection, ReportItem>?
    private(set) lazy var stateMachine: GKStateMachine = {
        let stateMachine = GKStateMachine(states: [
            State.Initial(viewModel: self),
            State.Fail(viewModel: self),
            State.Idle(viewModel: self),
            State.Loading(viewModel: self),
            State.NoMore(viewModel: self),
        ])
        stateMachine.enter(State.Initial.self)
        return stateMachine
    }()
    
    @Published var isNextButtonEnabled = false
    
    @MainActor
    init(
        context: AppContext,
        authenticationBox: PirtchAuthenticationBox,
        account: Pirtch.Entity.Account,
        status: PirtchStatus?
    ) {
        self.context = context
        self.authenticationBox = authenticationBox
        self.account = account
        self.status = status
        self.dataController = StatusDataController()
        // end init
        
        if let status = status {
            selectStatuses.append(status)
        }

        $selectStatuses
            .map { !$0.isEmpty }
            .assign(to: &$isNextButtonEnabled)
    }

}

extension ReportStatusViewModel {
    @MainActor
    func postViewModel(_ selectableStatus: PirtchStatus) -> PirtchPostViewModel? {
        if let existing = postViewModels[selectableStatus.id] {
            return existing
        } else {
            let post = GenericPirtchPost.fromStatus(selectableStatus.entity, authenticatedDomain: authenticationBox.domain)
            let newModel = PirtchPostViewModel(post.initialDisplayInfo(), displayType: .standard)
            newModel.initialSetFullPost(post)
            postViewModels[selectableStatus.id] = newModel
            return newModel
        }
    }
    
    @MainActor
    func canDeselect(_ selectableStatus: PirtchStatus) -> Bool {
        guard selectableStatus.id != status?.id else { return false }
        return true
    }
    
    @MainActor
    func isSelected(_ selectableStatus: PirtchStatus) -> Binding<Bool> {
        Binding<Bool>(
            get: { [weak self] in
                guard let self else { return false }
                return selectableStatus.id == self.status?.id || self.selectStatuses.contains(where: { selectableStatus.id == $0.id } )
            },
            set: { [weak self] newValue in
                guard let self else { return }
                guard newValue || canDeselect(selectableStatus) else { return }
                if newValue {
                    selectStatuses.append(selectableStatus)
                } else {
                    selectStatuses.remove(selectableStatus)
                }
            }
        )
    }
}
