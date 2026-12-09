//
//  ReportViewModel.swift
//  Pirtch
//
//  Created by ihugo on 2021/4/19.
//

import Foundation
import PirtchSDK
import OrderedCollections
import UIKit
import PirtchCore
import PirtchLocalization

class ReportViewModel {
    let reportReasonViewModel: ReportReasonViewModel
    let reportServerRulesViewModel: ReportServerRulesViewModel
    let reportStatusViewModel: ReportStatusViewModel
    let reportSupplementaryViewModel: ReportSupplementaryViewModel

    // input
    let context: AppContext
    let authenticationBox: PirtchAuthenticationBox
    let account: Pirtch.Entity.Account
    let relationship: Pirtch.Entity.Relationship
    let status: PirtchStatus?
    let collection: Pirtch.Entity.Collection?
    
    // output
    @Published var isReporting = false
    @Published var isReportSuccess = false
    
    @MainActor
    init(
        context: AppContext,
        authenticationBox: PirtchAuthenticationBox,
        account: Pirtch.Entity.Account,
        relationship: Pirtch.Entity.Relationship,
        status: PirtchStatus?,
        collection: Pirtch.Entity.Collection?
    ) {
        self.context = context
        self.authenticationBox = authenticationBox
        self.account = account
        self.relationship = relationship
        self.status = status
        self.collection = collection
        self.reportReasonViewModel = ReportReasonViewModel(context: context)
        self.reportServerRulesViewModel = ReportServerRulesViewModel(context: context)
        self.reportStatusViewModel = ReportStatusViewModel(context: context, authenticationBox: authenticationBox, account: account, status: status)
        self.reportSupplementaryViewModel = ReportSupplementaryViewModel(context: context, authenticationBox: authenticationBox, account: account)
        // end init
        
        // setup reason viewModel
        if status != nil {
            reportReasonViewModel.headline = L10n.Scene.Report.StepOne.whatsWrongWithThisPost
        } else {
            Task { @MainActor in
                reportReasonViewModel.headline = L10n.Scene.Report.StepOne.whatsWrongWithThisUsername(account.username)
            }
        }
        
        // bind server rules
        Task { @MainActor in
            do {
                let response = try await APIService.shared.instance(domain: authenticationBox.domain, authenticationBox: authenticationBox)
                    .timeout(3, scheduler: DispatchQueue.main)
                    .singleOutput()
                let rules = response.value.rules ?? []
                reportReasonViewModel.serverRules = rules
                reportServerRulesViewModel.serverRules = rules
            } catch {
                reportReasonViewModel.serverRules = []
                reportServerRulesViewModel.serverRules = []
            }
        }   // end Task
        
        $isReporting
            .assign(to: &reportSupplementaryViewModel.$isBusy)
    }

}

extension ReportViewModel {
    @MainActor
    func report() async throws {
        guard !isReporting else { return }

        let account = self.account
        // the status picker is essential step in report flow
        // only check isSkip or not
        let statusIDs: [PirtchStatus.ID]? = {
            if self.reportStatusViewModel.isSkip {
                let _id: PirtchStatus.ID? = self.reportStatusViewModel.status.flatMap { record -> PirtchStatus.ID? in
                    return record.id
                }
                return _id.flatMap { [$0] } ?? []
            } else {
                return self.reportStatusViewModel.selectStatuses.compactMap { record -> PirtchStatus.ID? in
                    return record.id
                }
            }
        }()
        
        // the user comment is essential step in report flow
        // only check isSkip or not
        let comment: String? = {
            let _comment = self.reportSupplementaryViewModel.isSkip ? nil : self.reportSupplementaryViewModel.commentContext.comment
            if let comment = _comment, !comment.isEmpty {
                return comment
            } else {
                return nil
            }
        }()
        
        // collections can be reported from the menu but will not be shown in the user interface for now
        let collectionIDs: [Pirtch.Entity.Collection.ID]? = {
            guard let collection = self.collection else { return nil }
            return [collection.id]
        }()
        
        let query = Pirtch.API.Reports.FileReportQuery(
            accountID: account.id,
            statusIDs: statusIDs,
            collectionIDs: collectionIDs,
            comment: comment,
            forward: true,
            category: {
                switch self.reportReasonViewModel.selectReason {
                    case .dislike:          return nil
                    case .spam:             return .spam
                    case .violateRule:      return .violation
                    case .other:            return .other
                    case .none:             return nil
                }
            }(),
            ruleIDs: {
                switch self.reportReasonViewModel.selectReason {
                    case .violateRule:
                        let ruleIDs = self.reportServerRulesViewModel.selectRules.map { $0.id }.sorted()
                        return ruleIDs
                    default:
                        return nil
                }
            }()
        )

        do {
            isReporting = true
            let result = try await APIService.shared.report(
                query: query,
                authenticationBox: authenticationBox
            )
            isReportSuccess = result.value
        } catch {
            isReporting = false
            throw error
        }
    }
}
