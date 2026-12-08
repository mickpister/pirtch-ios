//
//  ShareViewModel.swift
//  PirtchShareAction
//
//  Created by MainasuK Cirno on 2021-7-16.
//

import Foundation
import Combine
import PirtchSDK
import SwiftUI
import UniformTypeIdentifiers
import PirtchAsset
import PirtchLocalization
import PirtchUI
import PirtchCore

final class ShareViewModel {
    
    // input
    let context: AppContext
    @Published var authenticationBox: PirtchAuthenticationBox?
    
    @Published var isPublishing = false
    
    // output
    
    init(
        context: AppContext
    ) {
        self.context = context
        // end init
        
    }
    
}
