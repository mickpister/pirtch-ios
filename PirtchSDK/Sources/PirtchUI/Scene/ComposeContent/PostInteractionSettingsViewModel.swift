// Copyright © 2025 Mastodon gGmbH. All rights reserved.

import SwiftUI
import PirtchSDK

@Observable public class PostInteractionSettingsViewModel {
    
    public enum InitialSettings {
        case accountDefaults
        case fresh(replyingToVisibility: Pirtch.Entity.Status.Visibility?)  // default visibility depends on the replyTo's visibility
        case editing(visibility: Pirtch.Entity.Status.Visibility, quotability: Pirtch.Entity.Source.QuotePolicy)  // visibility choice is fixed, but quotability can be changed
        
        public func defaultSettings(forAuthor account: Pirtch.Entity.Account?) -> (visibility: Pirtch.Entity.Status.Visibility, quotability: Pirtch.Entity.Source.QuotePolicy) {
            
            func quotability(givenVisibility visibility: Pirtch.Entity.Status.Visibility) -> Pirtch.Entity.Source.QuotePolicy{
                    let authorDefault = defaultQuotability(forAuthor: account)
                    let allowableQuotabilities = visibility.allowableQuotePolicies
                    if allowableQuotabilities.contains(authorDefault) {
                        return authorDefault
                    } else {
                        return defaultQuotePolicy(forVisibility: visibility)
                    }
            }
            switch self {
            case .accountDefaults:
                let _visibility = defaultVisibility(forAuthor: account)
                let _quotability = quotability(givenVisibility: _visibility)
                return (_visibility, _quotability)
            case .fresh(let replyingToVisibility):
                let _visibility = {
                    let authorDefault = defaultVisibility(forAuthor: account)
                    if let replyingToVisibility, replyingToVisibility.isMoreRestrictive(than: authorDefault) {
                        return replyingToVisibility
                    } else {
                        return authorDefault
                    }
                }()
                let _quotability = quotability(givenVisibility: _visibility)
                return (_visibility, _quotability)
            case .editing(let visibility, let quotability):
                return (visibility, quotability)
            }
        }
        
        func defaultVisibility(forAuthor account: Pirtch.Entity.Account?) -> Pirtch.Entity.Status.Visibility {
            guard let account else {
                return .public
            }
            if let defaultPrivacy = account.source?.privacy, let statusPrivacy = Pirtch.Entity.Status.Visibility(rawValue: defaultPrivacy.rawValue) {
                return statusPrivacy
            } else {
                // default private if account is locked (manually approves new follows)
                return account.locked ? .private : .public
            }
        }
        
        func defaultQuotability(forAuthor account: Pirtch.Entity.Account?) -> Pirtch.Entity.Source.QuotePolicy {
            guard let account else {
                return .anyone
            }
            if let defaultSetting = account.source?.quotePolicy {
                return defaultSetting
            } else {
                // default no quotes if account is locked (manually approves new follows)
                return account.locked ? .nobody : .anyone
            }
        }
        
        var visibilityOptions: [Pirtch.Entity.Status.Visibility] {
            switch self {
            case .accountDefaults:
                return [.public, .unlisted, .private]
            case .editing(let visibility, _):
                return [visibility]
            case .fresh(let replyingToVisibility):
                switch replyingToVisibility {
                case .direct:
                    return [.direct]
                default:
                    return [.public, .unlisted, .private, .direct]
                }
            }
        }
        
        var canEditVisibility: Bool {
            switch self {
            case .accountDefaults, .fresh: true
            case .editing: false
            }
        }
    }
    
    public var interactionSettings: (visibility: Pirtch.Entity.Status.Visibility, quotability: Pirtch.Entity.Source.QuotePolicy)
    public var canEditVisibility: Bool
    public var contentIncludesQuote: Bool
    
    public let availableVisibilities: [Pirtch.Entity.Status.Visibility]
    
    public init(account: Pirtch.Entity.Account?, initialSettings: InitialSettings, contentIncludesQuote: Bool) {
        self.canEditVisibility = initialSettings.canEditVisibility
        self.availableVisibilities = initialSettings.visibilityOptions
        self.contentIncludesQuote = contentIncludesQuote
        interactionSettings = initialSettings.defaultSettings(forAuthor: account)
    }
    
    public func setInteractionSettings(visibility: Pirtch.Entity.Status.Visibility?, quotability: Pirtch.Entity.Source.QuotePolicy?) {
        guard visibility != interactionSettings.visibility || quotability != interactionSettings.quotability else { return }
        
        let newVisibility = visibility ?? interactionSettings.visibility
        let requestedQuotability = quotability ?? interactionSettings.quotability
        if newVisibility.allowableQuotePolicies.contains(requestedQuotability) {
            interactionSettings = (newVisibility, requestedQuotability)
        } else {
            interactionSettings = (newVisibility, .nobody)
        }
    }
    
    public func removeQuote() {
        contentIncludesQuote = false
    }
}

fileprivate func defaultQuotePolicy(forVisibility visibility: Pirtch.Entity.Status.Visibility) -> Pirtch.Entity.Source.QuotePolicy {
    switch visibility {
    case .public:
        return .anyone
    case .unlisted:
        return .followers
    case .direct:
        return .nobody
    case .private:
        return .nobody
    default:
        return .anyone
    }
}

fileprivate extension Pirtch.Entity.Source.QuotePolicy {
    init(_ automaticallyApproved: [Pirtch.Entity.Status.QuotePermissionUserCategory]) {
        if automaticallyApproved.contains(.anyone) {
            self = .anyone
        } else if automaticallyApproved.contains(.followersOnly) {
            self = .followers
        } else {
            self = .nobody
        }
    }
}

extension Pirtch.Entity.Status.Visibility {
    public var allowableQuotePolicies: [Pirtch.Entity.Source.QuotePolicy] {
        switch self {
        case .public, .unlisted:
            return [.anyone, .followers, .nobody]
        default:
            return [.nobody]
        }
    }
}

extension Pirtch.Entity.Status.Visibility {
    func isMoreRestrictive(than other: Pirtch.Entity.Status.Visibility) -> Bool {
        switch self {
        case .public:
            return false
        case .unlisted:
            return other == .public
        case .private:
            return other == .public || other == .unlisted
        case .direct:
            return other != .direct
        default:
            assertionFailure("unrecognized visibility setting")
            return false
        }
    }
}

extension Pirtch.Entity.Status {
    public var specifiedQuotePolicyOrNobody: Pirtch.Entity.Source.QuotePolicy {
        guard let automaticApprovals = quoteApproval?.automatic else { return .nobody }
        if automaticApprovals.contains(.anyone) {
            return .anyone
        } else if automaticApprovals.contains(.followersOnly) {
            return .followers
        } else {
            return .nobody
        }
    }
}
