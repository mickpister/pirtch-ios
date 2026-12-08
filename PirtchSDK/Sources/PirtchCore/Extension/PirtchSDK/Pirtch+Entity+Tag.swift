//
//  Pirtch+Entity+Tag.swift
//  
//
//  Created by MainasuK on 2022-4-13.
//

import Foundation
import PirtchSDK

extension Pirtch.Entity.Tag {
    
    /// the sum of recent 2 days
    public var talkingPeopleCount: Int? {
        return history?
            .prefix(2)
            .compactMap { Int($0.accounts) }
            .reduce(0, +)
    }
    
}
