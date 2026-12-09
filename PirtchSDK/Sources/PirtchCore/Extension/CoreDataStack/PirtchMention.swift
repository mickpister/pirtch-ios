//
//  PirtchMention.swift
//  Pirtch
//
//  Created by MainasuK on 2022-1-17.
//

import Foundation
import CoreDataStack // for PirtchMention, which is not an NSManagedObject
import PirtchSDK

extension PirtchMention {
    public convenience init(mention: Pirtch.Entity.Mention) {
        self.init(
            id: mention.id,
            username: mention.username,
            acct: mention.acct,
            url: mention.url
        )
    }
}
