// Copyright © 2024 Mastodon gGmbH. All rights reserved.

import Foundation

extension Pirtch.Entity {
    public struct NotificationRequest: Codable, Hashable {
        public let id: String
        public let createdAt: Date
        public let updatedAt: Date
        public let account: Pirtch.Entity.Account
        public let notificationsCount: String // contains an `Int`
        public let lastStatus: Pirtch.Entity.Status?

        enum CodingKeys: String, CodingKey {
            case id = "id"
            case createdAt = "created_at"
            case updatedAt = "updated_at"
            case account = "account"
            case notificationsCount = "notifications_count"
            case lastStatus = "last_status"
        }
    }
}
