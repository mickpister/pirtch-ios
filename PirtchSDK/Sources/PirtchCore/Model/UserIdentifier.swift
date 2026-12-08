//
//  UserIdentifier.swift
//  
//
//  Created by MainasuK on 2022-5-13.
//

import Foundation
import PirtchSDK

public protocol UserIdentifier {
    var domain: String { get }
    var userID: Pirtch.Entity.Account.ID { get }
}

fileprivate let tabCustomizationPrefix = "tabCustomization-"
func isUserDefaultsTabCustomizationKey(_ key: String) -> Bool {
    return key.hasPrefix(tabCustomizationPrefix)
}

public extension UserIdentifier {
    var globallyUniqueUserIdentifier: String {
        "\(userID)@\(domain)"
    }
    
    var tabCustomizationDefaultsKey: String {
        "\(tabCustomizationPrefix)\(globallyUniqueUserIdentifier)"
    }
}

public struct PirtchUserIdentifier: UserIdentifier {
    public let domain: String
    public var userID: Pirtch.Entity.Account.ID
    
    
    public init(
        domain: String,
        userID: Pirtch.Entity.Account.ID
    ) {
        self.domain = domain
        self.userID = userID
    }
    
    public init(authenticationBox: PirtchAuthenticationBox) {
        self.domain = authenticationBox.domain
        self.userID = authenticationBox.userID
    }
}
