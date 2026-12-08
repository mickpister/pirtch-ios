// Copyright © 2026 Mastodon gGmbH. All rights reserved.

import PirtchSDK

public enum ProfileType {
    case me(Pirtch.Entity.Account)
    case notMe(me: Pirtch.Entity.Account, displayAccount: Pirtch.Entity.Account, relationship: Pirtch.Entity.Relationship?)
    
    var isMe: Bool {
        switch self {
        case .me:
            return true
        case .notMe:
            return false
        }
    }
    
    var accountToDisplay: Pirtch.Entity.Account {
        switch self {
        case .me(let account):
            return account
        case .notMe(_, let account, _):
            return account
        }
    }
    
    var myAccount: Pirtch.Entity.Account {
        switch self {
        case .me(let account):
            return account
        case .notMe(let myAccount, _, _):
            return myAccount
        }
    }
    
    var myRelationshipToDisplayedAccount: Pirtch.Entity.Relationship? {
        switch self {
        case .me:
            return nil
        case .notMe(_, _, let relationship):
            return relationship
        }
    }
    
    var canEditProfile: Bool {
        switch self {
        case .me: return true
        case .notMe: return false
        }
    }
}
