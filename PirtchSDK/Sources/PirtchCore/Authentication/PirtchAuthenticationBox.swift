//
//  PirtchAuthenticationBox.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-7-20.
//

import Foundation
import PirtchSDK

public protocol AuthContextProvider {
    var authenticationBox: PirtchAuthenticationBox { get }
}

public struct PirtchAuthenticationBox: UserIdentifier {
    public let authentication: PirtchAuthentication
    public var domain: String { authentication.domain }
    public var userID: String { authentication.userID }
    public var appAuthorization: Pirtch.API.OAuth.Authorization {
        Pirtch.API.OAuth.Authorization(accessToken: authentication.appAccessToken, domain: domain)
    }
    public var userAuthorization: Pirtch.API.OAuth.Authorization {
        Pirtch.API.OAuth.Authorization(accessToken: authentication.userAccessToken, domain: domain)
    }
    
    public init(authentication: PirtchAuthentication) {
        self.authentication = authentication
    }
    
    @MainActor
    public var cachedAccount: Pirtch.Entity.Account? {
        return authentication.cachedAccount()
    }
    
    @MainActor
    public var hasAdminPermissions: Bool {
        guard let permissions = cachedAccount?.role?.rolePermissions() else { return false }
        return permissions.contains(.administrator) || permissions.contains(.manageReports) || permissions.contains(.manageUsers)
    }
}

extension PirtchAuthenticationBox: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(domain)
        hasher.combine(userID)
    }
}
