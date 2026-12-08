//
//  PirtchEmoji.swift
//  
//
//  Created by MainasuK on 2022-4-14.
//

import Foundation
import CoreDataStack // for PirtchEmoji, which is not an NSManagedObject
import MastodonMeta
import PirtchSDK

extension Collection where Element == PirtchEmoji {
    public var asDictionary: MastodonContent.Emojis {
        var dictionary: MastodonContent.Emojis = [:]
        for emoji in self {
            dictionary[emoji.code] = emoji.url
        }
        return dictionary
    }
}

extension Collection where Element == Pirtch.Entity.Emoji {
    public var asDictionary: MastodonContent.Emojis {
        var dictionary: MastodonContent.Emojis = [:]
        for emoji in self {
            dictionary[emoji.shortcode] = emoji.url
        }
        return dictionary
    }
}

extension PirtchEmoji {
    public convenience init(emoji: Pirtch.Entity.Emoji) {
        self.init(
            code: emoji.shortcode,
            url: emoji.url,
            staticURL: emoji.staticURL,
            visibleInPicker: emoji.visibleInPicker,
            category: emoji.category
        )
    }
}
