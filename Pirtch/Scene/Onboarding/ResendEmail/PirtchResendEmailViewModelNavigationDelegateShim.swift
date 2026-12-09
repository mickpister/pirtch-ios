//
//  PirtchResendEmailViewModelNavigationDelegateShim.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/2/25.
//

import Foundation
import WebKit

final class PirtchResendEmailViewModelNavigationDelegateShim: NSObject {
    
    weak var viewModel: PirtchResendEmailViewModel?
    
    init(viewModel: PirtchResendEmailViewModel) {
        self.viewModel = viewModel
    }
    
}


// MARK: - WKNavigationDelegate
extension PirtchResendEmailViewModelNavigationDelegateShim: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard let email = self.viewModel?.email else {
            return
        }
        let scriptString = "document.getElementById('user_email').value = '\(email)';"
        webView.evaluateJavaScript(scriptString)
    }
    
}
