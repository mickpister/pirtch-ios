//
//  PirtchLoginViewModel.swift
//  Pirtch
//
//  Created by Nathan Mattes on 11.11.22.
//

import Foundation
import PirtchSDK
import PirtchCore
import Combine

protocol PirtchLoginViewModelDelegate: AnyObject {
  func serversUpdated(_ viewModel: PirtchLoginViewModel)
}

@MainActor
class PirtchLoginViewModel {

  private var serverList: [Pirtch.Entity.Server] = []
  var filteredServers: [Pirtch.Entity.Server] = []

  weak var delegate: PirtchLoginViewModelDelegate?
  var disposeBag = Set<AnyCancellable>()

  func updateServers() {
      APIService.shared.servers(registrations: "all").sink(receiveCompletion: { [weak self] completion in
      switch completion {
        case .finished:
          guard let self = self else { return }

          self.delegate?.serversUpdated(self)
        case .failure(let error):
          print(error)
      }
    }, receiveValue: { content in
      let servers = content.value
      self.serverList = servers
    }).store(in: &disposeBag)
  }

  func filterServers(withText query: String?) {
    guard let query else {
      filteredServers = serverList
      delegate?.serversUpdated(self)
      return
    }

    filteredServers = serverList.filter { $0.domain.lowercased().contains(query) }.sorted {$0.totalUsers > $1.totalUsers }
    delegate?.serversUpdated(self)
  }
}
