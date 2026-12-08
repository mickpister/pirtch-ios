//
//  PirtchFollowRequestState.swift
//  
//
//  Created by MainasuK on 2022-6-29.
//

import SwiftUI

public final class PirtchFollowRequestState: NSObject, Codable {
    public let state: State

    public init(
        state: State
    ) {
        self.state = state
    }
}

extension PirtchFollowRequestState {
    public enum State: String, Codable {
        case none
        case isAccepting
        case isAccept
        case isRejecting
        case isReject
    }
}
