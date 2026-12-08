//
//  Pirtch+Entity+Account.swift
//  
//
//  Created by MainasuK on 2022-5-16.
//

import Foundation
import PirtchSDK
import MastodonMeta

extension Pirtch.Entity.Account {
    public var emojiMeta: MastodonContent.Emojis {
        let isAnimated = !UserDefaults.shared.preferredStaticEmoji

        var dict = MastodonContent.Emojis()
        for emoji in emojis {
            dict[emoji.shortcode] = isAnimated ? emoji.url : emoji.staticURL
        }
        return dict
    }
}
