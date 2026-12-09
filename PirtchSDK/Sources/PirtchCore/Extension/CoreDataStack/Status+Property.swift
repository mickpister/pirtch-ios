//
//  Status+Property.swift
//  Pirtch
//
//  Created by MainasuK on 2022-1-11.
//

import Foundation
import CoreGraphics
import CoreDataStack // Needed until PirtchAttachment is gone
import PirtchSDK

extension Pirtch.Entity.Status {
    public var pirtchAttachments: [PirtchAttachment] {
        mediaAttachments.pirtchAttachments
    }
}

extension Pirtch.Entity.Attachment {
    public var attachmentKind: PirtchAttachment.Kind? {
        switch type {
        case .unknown:  return nil
        case .image:    return .image
        case .gifv:     return .gifv
        case .video:    return .video
        case .audio:    return .audio
        case ._other:   return nil
        }
    }
}
