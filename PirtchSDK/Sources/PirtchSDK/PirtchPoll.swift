// Copyright © 2023 Mastodon gGmbH. All rights reserved.

import Foundation

public final class PirtchPoll: ObservableObject, Hashable {
    
    @Published public var votersCount: Int?
    @Published public var votesCount: Int
    @Published public var options: [PirtchPollOption] = []
    @Published public var multiple: Bool
    @Published public var expired: Bool
    @Published public var expiresAt: Date?
    @Published public var voted: Bool?
    
    public var id: String {
        entity.id
    }
    
    public let entity: Pirtch.Entity.Poll
    public weak var status: PirtchStatus?
    
    public init(poll: Pirtch.Entity.Poll, status: PirtchStatus?) {
        self.status = status
        self.entity = poll
        self.votersCount = poll.votersCount
        self.votesCount = poll.votesCount
        self.multiple = poll.multiple
        self.expired = poll.expired
        self.voted = poll.voted
        self.expiresAt = poll.expiresAt
        self.options = poll.options.map { $0.toPirtchPollOption(with: self) }
    }
    
    public static func == (lhs: PirtchPoll, rhs: PirtchPoll) -> Bool {
        lhs.entity == rhs.entity
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(entity)
    }
}

public extension Pirtch.Entity.Poll {
    func toPirtchPoll(status: PirtchStatus?) -> PirtchPoll {
        return .init(poll: self, status: status)
    }
}

public final class PirtchPollOption: ObservableObject, Hashable {
    
    public let poll: PirtchPoll
    public let option: Pirtch.Entity.Poll.Option
    @Published public var isSelected: Bool = false
    @Published public var votesCount: Int?
    @Published public var title: String
    @Published public var voted: Bool?
    public private(set) var optionIndex: Int? = nil
    
    public init(poll: PirtchPoll, option: Pirtch.Entity.Poll.Option) {
        self.poll = poll
        self.option = option
        self.votesCount = option.votesCount
        self.title = option.title
        self.optionIndex = poll.options.firstIndex(of: self)
        self.isSelected = {
            guard let ownVotes = poll.entity.ownVotes else { return false }
            guard let index = poll.entity.options.firstIndex(of: option) else { return false }
            return ownVotes.contains(index)
        }()
        self.voted = {
            guard let ownVotes = poll.entity.ownVotes else { return false }
            guard let optionIndex else { return false }
            return ownVotes.contains(optionIndex)
        }()
    }
    
    public static func == (lhs: PirtchPollOption, rhs: PirtchPollOption) -> Bool {
        lhs.poll == rhs.poll && lhs.option == rhs.option && lhs.isSelected == rhs.isSelected
    }
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(poll)
        hasher.combine(option)
        hasher.combine(isSelected)
    }
}

public extension Pirtch.Entity.Poll.Option {
    func toPirtchPollOption(with poll: PirtchPoll) -> PirtchPollOption {
        return .init(poll: poll, option: self)
    }
}
