//
//  WelcomeViewModel.swift
//  Pirtch
//
//  Created by Cirno MainasuK on 2021-9-15.
//

import Foundation
import Combine
import PirtchCore
import PirtchSDK

@MainActor
final class WelcomeViewModel {
 
    var disposeBag = Set<AnyCancellable>()
    private(set) var defaultServers: [Pirtch.Entity.DefaultServer]?
    var randomDefaultServer: Pirtch.Entity.Server?
    
    // output
    @Published var needsShowDismissEntry = false
    
    init() {
        AuthenticationServiceProvider.shared.$pirtchAuthenticationBoxes
            .map { !$0.isEmpty }
            .assign(to: &$needsShowDismissEntry)
    }

    func downloadDefaultServer(completion: (() -> Void)? = nil) {
        APIService.shared.defaultServers()
            .timeout(.milliseconds(500) , scheduler: DispatchQueue.main)
            .sink { [weak self] result in

                switch result {
                case .finished:
                    if let defaultServers = self?.defaultServers, defaultServers.isEmpty == false {
                        self?.randomDefaultServer = self?.pickRandomDefaultServer()
                    } else {
                        self?.randomDefaultServer = Pirtch.Entity.Server.configuredDefault
                    }
                case .failure(_):
                    self?.randomDefaultServer = Pirtch.Entity.Server.configuredDefault
                }

                completion?()
            } receiveValue: { [weak self] servers in
                self?.defaultServers = servers.value
            }
            .store(in: &disposeBag)
    }

    func pickRandomDefaultServer() -> Pirtch.Entity.Server? {
        guard let defaultServers else { return nil }

        let weightedServers = defaultServers
            .compactMap { [Pirtch.Entity.DefaultServer](repeating: $0, count: $0.weight) }
            .reduce([], +)

        let randomServer = weightedServers.randomElement()
            .map { Pirtch.Entity.Server(domain: $0.domain, instance: Pirtch.Entity.Instance(domain: $0.domain)) }

        return randomServer
    }
}
