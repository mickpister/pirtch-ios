// Copyright © 2026 Mastodon gGmbH. All rights reserved.

import SwiftUI
import PirtchLocalization
import PirtchAsset
import PirtchSDK
import PirtchCore

struct AboutPirtchView: View {
    @Environment(PirtchNavigationRouter.self) var navigator
    @State private var cacheOverview = CacheOverviewManager()
    let authBox: PirtchAuthenticationBox
    
    var body: some View {
        Form {
            Section {
                // Even More Settings
                NavigationRow(label: L10n.Scene.Settings.AboutPirtch.moreSettings, sublabel: nil)
                    .onTapGesture {
                        let url = Pirtch.API.profileSettingsURL(domain: authBox.domain)
                        let result = navigator.openUrl(url, afterDeconflictionDelay: false)
                        result.completeIfNeeded()
                    }
                
                // Contribute to Pirtch
                NavigationRow(label: L10n.Scene.Settings.AboutPirtch.contributeToPirtch, sublabel: nil)
                    .onTapGesture {
                        if let url = URL(string: "https://github.com/mastodon/mastodon-ios") {
                            let result = navigator.openUrl(url, afterDeconflictionDelay: false)
                            result.completeIfNeeded()
                        }
                    }
                
                // Privacy Policy
                NavigationRow(label: L10n.Scene.Settings.AboutPirtch.privacyPolicy, sublabel: nil)
                    .onTapGesture {
                        if let url = authBox.authentication.privacyPolicyURL {
                            let result = navigator.openUrl(url, afterDeconflictionDelay: false)
                            result.completeIfNeeded()
                        }
                    }
            }
            
            Section {
                // Clear Media Storage
                ActionRow(label: L10n.Scene.Settings.AboutPirtch.clearMediaStorage, sublabel: cacheSizeLabel, showSpinnerWhenDisabled: true)
                    .onTapGesture {
                        cacheOverview.purgeAllCaches()
                    }
                    .disabled(!cacheOverview.currentState.isReady)
            }
        }
        .safeAreaInset(edge: .bottom) {
            Text("Pirtch for iOS v\(UIApplication.appVersion()) (\(UIApplication.appBuild()))")
                .padding(.vertical)
                .frame(maxWidth: .infinity, alignment: .center)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
    
    var cacheSizeLabel: String? {
        switch cacheOverview.currentState {
        case .calculating, .purging:
            return nil
        case .ready(let calculatedBytes):
            guard let calculatedBytes else { return nil }
            return cacheOverview.byteCountFormatter.string(fromByteCount: Int64(calculatedBytes))
        }
    }
}

struct ActionRow: View {
    let label: String
    let sublabel: String?
    let showSpinnerWhenDisabled: Bool
    @Environment(\.isEnabled) var enabled
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(enabled ? Asset.Colors.accent.swiftUIColor : .secondary)
            Spacer()
            if enabled, let sublabel {
                Text(sublabel)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else if showSpinnerWhenDisabled {
                ProgressView()
                    .progressViewStyle(.circular)
            }
        }
        .contentShape(Rectangle())
    }
}
