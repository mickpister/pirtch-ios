//
//  ReportServerRulesViewModel.swift
//  Pirtch
//
//  Created by MainasuK on 2022-5-10.
//

import UIKit
import SwiftUI
import PirtchAsset
import PirtchCore
import PirtchSDK
import PirtchLocalization

final class ReportServerRulesViewModel: ObservableObject {
    
    weak var delegate: ReportServerRulesViewControllerDelegate?
    
    // input
    let context: AppContext

    @Published var headline = L10n.Scene.Report.StepTwo.whichRulesAreBeingViolated
    @Published var serverRules: [Pirtch.Entity.Instance.Rule] = []

    @Published var bottomPaddingHeight: CGFloat = .zero
    @Published var backgroundColor: UIColor = Asset.Scene.Report.background.color
    
    // output
    @Published var selectRules: Set<Pirtch.Entity.Instance.Rule> = Set()
    
    init(context: AppContext) {
        self.context = context
        // end init
    }
    
}
