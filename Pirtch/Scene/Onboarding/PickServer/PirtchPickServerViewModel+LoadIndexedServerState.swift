//
//  PirtchPickServerViewModel+LoadIndexedServerState.swift
//  Pirtch
//
//  Created by Cirno MainasuK on 2021/3/5.
//

import Foundation
import GameplayKit
import PirtchSDK
import PirtchCore

extension PirtchPickServerViewModel {
    class LoadIndexedServerState: GKState {
        weak var viewModel: PirtchPickServerViewModel?
        
        init(viewModel: PirtchPickServerViewModel) {
            self.viewModel = viewModel
        }
    }
}

extension PirtchPickServerViewModel.LoadIndexedServerState {

    class Initial: PirtchPickServerViewModel.LoadIndexedServerState {
        override func isValidNextState(_ stateClass: AnyClass) -> Bool {
            return stateClass == Loading.self
        }
    }
    
    @MainActor
    class Loading: PirtchPickServerViewModel.LoadIndexedServerState {
        override func isValidNextState(_ stateClass: AnyClass) -> Bool {
            return stateClass == Fail.self || stateClass == Idle.self
        }
        
        override func didEnter(from previousState: GKState?) {
            super.didEnter(from: previousState)
            
            guard let viewModel = self.viewModel, let stateMachine = self.stateMachine else { return }
            viewModel.isLoadingIndexedServers.value = true
            APIService.shared.servers(language: nil, category: nil)
                .sink { completion in
                    switch completion {
                    case .failure(let error):
                        // TODO: handle error
                        stateMachine.enter(Fail.self)
                        viewModel.loadingIndexedServersError.value = error
                    case .finished:
                        break
                    }
                } receiveValue: { [weak self] response in
                    guard let _ = self else { return }
                    stateMachine.enter(Idle.self)
                    viewModel.indexedServers.value = response.value
                }
                .store(in: &viewModel.disposeBag)
        }
    }
    
    class Fail: PirtchPickServerViewModel.LoadIndexedServerState {
        override func isValidNextState(_ stateClass: AnyClass) -> Bool {
            return stateClass == Loading.self
        }
        
        override func didEnter(from previousState: GKState?) {
            super.didEnter(from: previousState)
            
            guard let stateMachine = self.stateMachine else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
                guard let _ = self else { return }
                stateMachine.enter(Loading.self)
            }
        }
    }
    
    class Idle: PirtchPickServerViewModel.LoadIndexedServerState {
        override func isValidNextState(_ stateClass: AnyClass) -> Bool {
            return false
        }
        
        override func didEnter(from previousState: GKState?) {
            super.didEnter(from: previousState)
            
            guard let viewModel = self.viewModel else { return }
            viewModel.isLoadingIndexedServers.value = false
        }
    }

}
