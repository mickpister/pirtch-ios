// Copyright © 2023 Pirtch gGmbH. All rights reserved.

import Foundation
import PirtchCommon

public extension FileManager {
    var documentsDirectory: URL? {
        urls(for: .documentDirectory, in: .userDomainMask).first
    }

    var cachesDirectory: URL? {
        urls(for: .cachesDirectory, in: .userDomainMask).first
    }

    var sharedDirectory: URL? {
        containerURL(forSecurityApplicationGroupIdentifier: AppName.groupID)
    }
}
