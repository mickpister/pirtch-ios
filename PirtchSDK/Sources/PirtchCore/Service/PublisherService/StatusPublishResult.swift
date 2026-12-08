//
//  StatusPublishResult.swift
//  
//
//  Created by MainasuK on 2021-11-26.
//

import Foundation
import PirtchSDK

public enum StatusPublishResult {
    case post(Pirtch.Response.Content<Pirtch.Entity.Status>)
    case edit(Pirtch.Response.Content<Pirtch.Entity.Status>)
}
