//
//  Pirtch+Entity+Account.swift
//  
//
//  Created by MainasuK on 2022-5-16.
//

import Foundation
import PirtchSDK
import PirtchMeta

extension Pirtch.Entity.Account {
    public var emojiMeta: PirtchContent.Emojis {
        let isAnimated = !UserDefaults.shared.preferredStaticEmoji

        var dict = PirtchContent.Emojis()
        for emoji in emojis {
            dict[emoji.shortcode] = isAnimated ? emoji.url : emoji.staticURL
        }
        return dict
    }
}
