//
//  PirtchResendEmailViewModel.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/2/24.
//

import Combine
import Foundation
import WebKit

final class PirtchResendEmailViewModel {
    
    // input
    let resendEmailURL: URL
    let email: String?
    
    private var navigationDelegateShim: PirtchResendEmailViewModelNavigationDelegateShim?
    
    init(resendEmailURL: URL, email: String?) {
        self.resendEmailURL = resendEmailURL
        self.email = email
    }
}
extension PirtchResendEmailViewModel {
    
    var navigationDelegate: WKNavigationDelegate {
        let navigationDelegateShim = PirtchResendEmailViewModelNavigationDelegateShim(viewModel: self)
        self.navigationDelegateShim = navigationDelegateShim
        return navigationDelegateShim
    }
    
}
