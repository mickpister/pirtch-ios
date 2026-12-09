// Copyright © 2025 Mastodon gGmbH. All rights reserved.

import SwiftUI
import PirtchSDK

@MainActor
@Observable class HashtagRowViewModel: FeedCoordinatorUpdatable {
    
    private(set) var entity: Pirtch.Entity.Tag
    let id: String
    
    init(entity: Pirtch.Entity.Tag) {
        self.entity = entity
        id = entity.uniqueID
    }
    
    func incorporateUpdate(_ update: UpdatedElement) {
        switch update {
        case .hashtag(let updated):
            guard updated.uniqueID == id else { return }
            self.entity = updated
        case .post, .deletedPost, .relationship:
            break
        case .domainBlockChange:
            // hashtags are unaffected by domain blocks
            break
        }
    }
}

extension Pirtch.Entity.Tag {
    var uniqueID: String {
        return name + "-" + url
    }
}
