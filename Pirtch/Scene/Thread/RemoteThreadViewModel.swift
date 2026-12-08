//
//  RemoteThreadViewModel.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-4-12.
//

import UIKit
import PirtchCore
import PirtchSDK

public enum RemoteThreadType {
    case status(Pirtch.Entity.Status.ID)
    case notification(Pirtch.Entity.Notification.ID)
}
