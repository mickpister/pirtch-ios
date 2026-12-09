// Copyright © 2024 Mastodon gGmbH. All rights reserved.

public protocol InstanceConfigLimitingPropertyContaining {
    var statuses: Pirtch.Entity.Instance.Configuration.Statuses? { get }
    var mediaAttachments: Pirtch.Entity.Instance.Configuration.MediaAttachments? { get }
    var polls: Pirtch.Entity.Instance.Configuration.Polls? { get }
    var accounts: Pirtch.Entity.V2.Instance.Configuration.AccountsLimits? { get }
}
