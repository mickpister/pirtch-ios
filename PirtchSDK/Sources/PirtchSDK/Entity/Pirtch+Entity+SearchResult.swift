//
//  File.swift
//  
//
//  Created by sxiaojian on 2021/3/31.
//

import Foundation
extension Pirtch.Entity {
    public struct SearchResult: Codable, Sendable {
        public init(accounts: [Pirtch.Entity.Account], statuses: [Pirtch.Entity.Status], hashtags: [Pirtch.Entity.Tag]) {
            self.accounts = accounts
            self.statuses = statuses
            self.hashtags = hashtags
        }
        
        public let accounts: [Pirtch.Entity.Account]
        public let statuses: [Pirtch.Entity.Status]
        public let hashtags: [Pirtch.Entity.Tag]
    }
    
}
