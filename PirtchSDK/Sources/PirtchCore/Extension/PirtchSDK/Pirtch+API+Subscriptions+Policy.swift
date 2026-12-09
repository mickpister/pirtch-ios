//
//  Pirtch+API+Subscriptions+Policy.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-4-26.
//

import Foundation
import PirtchSDK
import PirtchAsset
import PirtchLocalization

extension Pirtch.API.Subscriptions.Policy {
    public var title: String {
        switch self {
            case .all:              return L10n.Scene.Settings.Notifications.Policy.anyone
            case .follower:         return L10n.Scene.Settings.Notifications.Policy.followers
            case .followed:         return L10n.Scene.Settings.Notifications.Policy.follow
            case .noone, ._other:    return L10n.Scene.Settings.Notifications.Policy.noone
        }
    }
}
