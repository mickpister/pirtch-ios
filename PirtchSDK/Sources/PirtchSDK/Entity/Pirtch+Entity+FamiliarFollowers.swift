//
//  Pirtch+Entity+FamiliarFollowers.swift
//  
//
//  Created by MainasuK on 2022-5-16.
//

import Foundation

extension Pirtch.Entity {
    
    /// FamiliarFollowers
    ///
    /// - Since: 3.5.2
    /// - Version: 3.5.2
    /// # Last Update
    ///   2022/5/16
    /// # Reference
    ///  [Document](TBD)
    public class FamiliarFollowers: Codable, Sendable {
        public let id: Pirtch.Entity.Account.ID
        public let accounts: [Pirtch.Entity.Account]
    }
}
