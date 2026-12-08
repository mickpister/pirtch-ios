// Copyright © 2023 Mastodon gGmbH. All rights reserved.

import Foundation
import Combine
import CoreDataStack // Needed until migration of push notification subscriptions has had time to occur

public enum ContentWarning {
    case warnNothing
    case warnMediaOnly
    case warnWholePost(message: String)
    
    public init(status: PirtchStatus) {
        let entity = status.entity.reblog ?? status.entity
        let hasSpoilerText = entity.spoilerText != nil && !entity.spoilerText!.isEmpty
        let isMarkedSensitive = entity.sensitive ?? false
        let fallbackWarningText = ""
        switch (hasSpoilerText, isMarkedSensitive) {
        case (true, true):
            self = .warnWholePost(message: entity.spoilerText ?? fallbackWarningText)
        case (true, false):
            self = .warnWholePost(message: entity.spoilerText ?? fallbackWarningText)
        case (false, true):
            self = .warnMediaOnly
        case (false, false):
            self = .warnNothing
        }
    }
    
    public init(status: Pirtch.Entity.Status) {
        let statusWithContent = status.reblog ?? status
        let hasSpoilerText = statusWithContent.spoilerText != nil && !statusWithContent.spoilerText!.isEmpty
        let isMarkedSensitive = statusWithContent.sensitive ?? false
        let fallbackWarningText = ""
        switch (hasSpoilerText, isMarkedSensitive) {
        case (true, true):
            self = .warnWholePost(message: statusWithContent.spoilerText ?? fallbackWarningText)
        case (true, false):
            self = .warnWholePost(message: statusWithContent.spoilerText ?? fallbackWarningText)
        case (false, true):
            self = .warnMediaOnly
        case (false, false):
            self = .warnNothing
        }
    }
    
    public init(statusEdit: Pirtch.Entity.StatusEdit) {
        let entity = statusEdit
        let hasSpoilerText = entity.spoilerText != nil && !entity.spoilerText!.isEmpty
        let isMarkedSensitive = entity.sensitive
        let fallbackWarningText = ""
        switch (hasSpoilerText, isMarkedSensitive) {
        case (true, true):
            self = .warnWholePost(message: entity.spoilerText ?? fallbackWarningText)
        case (true, false):
            self = .warnWholePost(message: entity.spoilerText ?? fallbackWarningText)
        case (false, true):
            self = .warnMediaOnly
        case (false, false):
            self = .warnNothing
        }
    }
    
}

//@available(*, deprecated, message: "migrate to Pirtch.Entity.Status")
public final class PirtchStatus: ObservableObject {
    public typealias ID = Pirtch.Entity.Status.ID
    
    /// `originalStatus` is used to restore a previously re-blogged state when a status
    /// has been originally reblogged by another account
    @Published public var originalStatus: PirtchStatus?
    
    @Published public var entity: Pirtch.Entity.Status
    @Published public var reblog: PirtchStatus?
    
    @Published public var showDespiteContentWarning: Bool = false
    @Published public var showDespiteFilter: Bool = false
    
    @Published public var poll: PirtchPoll?
    
    public init(entity: Pirtch.Entity.Status, showDespiteContentWarning: Bool) {
        self.entity = entity
        self.showDespiteContentWarning = showDespiteContentWarning
        
        if let poll = entity.poll {
            self.poll = .init(poll: poll, status: self)
        }
        
        if let reblog = entity.reblog {
            self.reblog = PirtchStatus.fromEntity(reblog)
        } else {
            self.reblog = nil
        }
    }
    
    public var id: ID {
        entity.id
    }
}

extension PirtchStatus {
    public static func fromEntity(_ entity: Pirtch.Entity.Status) -> PirtchStatus {
        return PirtchStatus(entity: entity, showDespiteContentWarning: false)
    }
    
    public func inheritSensitivityToggled(from status: PirtchStatus?) -> PirtchStatus {
        self.showDespiteContentWarning = status?.showDespiteContentWarning ?? false
        self.reblog?.showDespiteContentWarning = status?.reblog?.showDespiteContentWarning ?? false
        return self
    }
    
    public func withOriginal(status: PirtchStatus?) -> PirtchStatus {
        originalStatus = status
        return self
    }
    
    public func withPoll(_ poll: PirtchPoll?) -> PirtchStatus {
        self.poll = poll
        return self
    }
}

extension PirtchStatus: Hashable {
    public static func == (lhs: PirtchStatus, rhs: PirtchStatus) -> Bool {
        lhs.entity == rhs.entity &&
        lhs.poll == rhs.poll &&
        lhs.entity.poll == rhs.entity.poll &&
        lhs.reblog?.entity == rhs.reblog?.entity &&
        lhs.reblog?.poll == rhs.reblog?.poll &&
        lhs.reblog?.entity.poll == rhs.reblog?.entity.poll &&
        lhs.showDespiteContentWarning == rhs.showDespiteContentWarning &&
        lhs.reblog?.showDespiteContentWarning == rhs.reblog?.showDespiteContentWarning &&
        lhs.entity.reblogged == rhs.entity.reblogged &&
        lhs.entity.repliesCount == rhs.entity.repliesCount &&
        lhs.entity.favourited == rhs.entity.favourited &&
        lhs.entity.reblogsCount == rhs.entity.reblogsCount &&
        lhs.entity.favouritesCount == rhs.entity.favouritesCount
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(entity)
        hasher.combine(poll)
        hasher.combine(reblog?.entity)
        hasher.combine(reblog?.poll)
        hasher.combine(showDespiteContentWarning)
        hasher.combine(reblog?.showDespiteContentWarning)
    }
}

public extension Pirtch.Entity.Status {
    var asPirtchStatus: PirtchStatus {
        .fromEntity(self)
    }
}

public extension PirtchStatus {
    enum UpdateIntent {
        case bookmark(Bool)
        case reblog(Bool)
        case favorite(Bool)
        case toggleSensitive(Bool)
        case delete
        case edit
        case pollVote
    }
}

