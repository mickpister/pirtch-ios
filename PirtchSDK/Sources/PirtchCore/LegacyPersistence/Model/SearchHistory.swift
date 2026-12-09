// Copyright © 2023 Mastodon gGmbH. All rights reserved.

import Foundation
import PirtchSDK

extension Persistence.SearchHistory {
    public struct Item: Codable, Hashable, Equatable {
        public let updatedAt: Date
        public let userID: Pirtch.Entity.Account.ID

        public let account: Pirtch.Entity.Account?
        public let hashtag: Pirtch.Entity.Tag?

        public init(updatedAt: Date, userID: Pirtch.Entity.Account.ID, account: Pirtch.Entity.Account?, hashtag: Pirtch.Entity.Tag?) {
            self.updatedAt = updatedAt
            self.userID = userID
            self.account = account
            self.hashtag = hashtag
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(userID)
            hasher.combine(account)
            hasher.combine(hashtag)
        }

        public static func == (lhs: Persistence.SearchHistory.Item, rhs: Persistence.SearchHistory.Item) -> Bool {
            return lhs.account == rhs.account && lhs.hashtag == rhs.hashtag && lhs.userID == rhs.userID
        }
    }
}
