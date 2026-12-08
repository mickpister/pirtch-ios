//
//  ComposeContentViewModel+MetaTextDelegate.swift
//  
//
//  Created by MainasuK on 2022/10/28.
//

import UIKit
import MetaTextKit
import TwitterMeta
import PirtchMeta

// MARK: - MetaTextDelegate
extension ComposeContentViewModel: MetaTextDelegate {
    
    public enum MetaTextViewKind: Int {
        case none
        case content
        case contentWarning
    }
    
    public func metaText(
        _ metaText: MetaText,
        processEditing textStorage: MetaTextStorage
    ) -> MetaContent? {
        let kind = MetaTextViewKind(rawValue: metaText.textView.tag) ?? .none
        
        switch kind {
        case .none:
            assertionFailure()
            return nil
            
        case .content:
            let textInput = textStorage.string
            Task {
                self.content = textInput
            }
                
            let content = PirtchContent(
                content: textInput,
                emojis: [:] // customEmojiViewModel?.emojis.value.asDictionary ?? [:]
            )
            let metaContent = PirtchMetaContent.convert(text: content)
            return metaContent
            
        case .contentWarning:
            let textInput = textStorage.string.replacingOccurrences(of: "\n", with: " ")
            self.contentWarning = textInput
            
            let content = PirtchContent(
                content: textInput,
                emojis: [:] // customEmojiViewModel?.emojis.value.asDictionary ?? [:]
            )
            let metaContent = PirtchMetaContent.convert(text: content)
            return metaContent
        }
    }
}
