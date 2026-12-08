//
//  ServerRuleItem.swift
//  Pirtch
//
//  Created by MainasuK on 2022-1-5.
//

import Foundation
import PirtchSDK

enum ServerRuleItem: Hashable {
    case rule(index: Int, rule: Pirtch.Entity.Instance.Rule)
}
