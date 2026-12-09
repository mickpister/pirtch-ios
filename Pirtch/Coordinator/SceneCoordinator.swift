//
//  SceneCoordinator.swift
//  Pirtch
//
//  Created by Cirno MainasuK on 2021-1-27.

import UIKit
import Combine
import SafariServices
import PirtchSDK
import PirtchCore
import PirtchAsset
import PirtchLocalization
import SwiftUI

@MainActor
final public class SceneCoordinator {
    
    fileprivate static func coordinator(for view: UIView) -> SceneCoordinator? {
        return SceneDelegate.delegate(for: view)?.coordinator
    }
    
    private var disposeBag = Set<AnyCancellable>()
    
    private weak var scene: UIScene!
    private weak var sceneDelegate: SceneDelegate!
    
    var authenticationBox: PirtchAuthenticationBox? {
        AuthenticationServiceProvider.shared.currentActiveUser.value
    }
    
    let id = UUID().uuidString
    
    private(set) weak var rootViewController: UIViewController?

    private(set) var secondaryStackHashValues = Set<Int>()
    var childCoordinator: Coordinator?

    private var pirtchAuthenticationController: PirtchAuthenticationController?
    
    init(
        scene: UIScene,
        sceneDelegate: SceneDelegate,
        appContext: AppContext
    ) {
        self.scene = scene
        self.sceneDelegate = sceneDelegate

        NotificationService.shared.requestRevealNotificationPublisher
            .receive(on: DispatchQueue.main)
            .sink(receiveValue: {
                [weak self] pushNotification in
                guard let self else { return }
                Task { @MainActor in
                    let accessToken = pushNotification.accessToken     // use raw accessToken value without normalize
                    guard let authBox = {
                        if self.authenticationBox?.userAuthorization.accessToken != accessToken
                        { AuthenticationServiceProvider.shared.activateExistingUserToken(accessToken)
                        } else {
                            self.authenticationBox
                        }
                    }() else { return }
                    
                    let destination: PirtchNavigationDestination? = await {
                        guard let type = Pirtch.Entity.NotificationType(rawValue: pushNotification.notificationType) else { return nil }
                        switch type {
                        case .follow, .adminSignUp:
                            let notificationID = String(pushNotification.notificationID)
                            do {
                                let account = try await APIService.shared.notification(
                                    notificationID: notificationID,
                                    authenticationBox: authBox
                                ).value.account
                                
                                let relationshipEntity = try await APIService.shared.relationship(forAccounts: [account], authenticationBox: authBox)[account.id]
                                
                                let relationship: PirtchAccount.Relationship? = {
                                    guard let relationshipEntity else { return nil }
                                    return .isNotMe(PirtchAccount.RelationshipInfo(relationshipEntity, fetchedAt: .now))
                                }()
                                
                                return .profile(account: account, relationship: relationship)
                            } catch {
                                return nil
                            }

                            
                        case .followRequest, .adminReport, .moderationWarning:
                            return nil
                            
                        case .mention, .reblog, .favourite, .poll, .status, .quote, .quotedUpdate, .update:
                            let notificationID = String(pushNotification.notificationID)
                            return .timeline(.remoteThread(remoteType: .notification(notificationID)))
                            
                        default:
                            assertionFailure()
                            return nil
                        }
                        
                    }()
                    
                    let tabReveal = PendingTabRevealManager.TabReveal(userGUID: authBox.globallyUniqueUserIdentifier, tab: .notifications, destination: destination)
                    PendingTabRevealManager.shared.request(tabReveal)
                }   // end Task
            })
            .store(in: &disposeBag)
    }
}

extension SceneCoordinator {
    enum Transition {
        case show                           // push
        case showDetail                     // replace
        case modal(animated: Bool, completion: (() -> Void)? = nil)
        case popover(sourceView: UIView)
        case custom(transitioningDelegate: UIViewControllerTransitioningDelegate)
        case customPush(animated: Bool)
        case alertController(animated: Bool, completion: (() -> Void)? = nil)
        case formSheet([UISheetPresentationController.Detent]?)
        case none
    }

    enum Scene {
        // onboarding
        case welcome
        case pirtchPickServer(viewMode: PirtchPickServerViewModel)
        case pirtchRegister(viewModel: PirtchRegisterViewModel)
        case pirtchPrivacyPolicies(viewModel: PolicyViewModel)
        case pirtchServerRules(viewModel: PirtchServerRulesView.ViewModel)
        case pirtchConfirmEmail(viewModel: PirtchConfirmEmailViewModel)
        case pirtchResendEmail(viewModel: PirtchResendEmailViewModel)
        case pirtchLogin(authenticationViewModel: AuthenticationViewModel, suggestedDomain: String?)

        // report
        case report(viewModel: ReportViewModel)
        case reportServerRules(viewModel: ReportServerRulesViewModel)
        case reportStatus(viewModel: ReportStatusViewModel)
        case reportSupplementary(viewModel: ReportSupplementaryViewModel)
        case reportResult(viewModel: ReportResultViewModel)
        
        // misc
        case alertController(alertController: UIAlertController)

        var isOnboarding: Bool {
            switch self {
                case .welcome,
                        .pirtchPickServer,
                        .pirtchRegister,
                        .pirtchLogin,
                        .pirtchServerRules,
                        .pirtchConfirmEmail,
                        .pirtchResendEmail:
                    return true
                default:
                    return false
            }
        }
    }   // end enum Scene { }
}

extension SceneCoordinator {
    
    @MainActor
    func setup() {
        
        let mainTabView = UIHostingController(rootView: PirtchMainTabView().environment(\.sceneCoordinator, self))
        sceneDelegate.window?.rootViewController = mainTabView
        self.rootViewController = mainTabView
    }

    @MainActor
    @discardableResult
    func present(scene: Scene, from sender: UIViewController? = nil, transition: Transition) -> UIViewController? {
        guard let viewController = get(scene: scene, from: sender) else {
            return nil
        }
        guard let presentingViewController = sender ?? sceneDelegate.window?.rootViewController?.topMost else {
            return nil
        }

        switch transition {
        case .none:
            // do nothing
            break
        case .show:
            presentingViewController.show(viewController, sender: sender)
        case .showDetail:
            secondaryStackHashValues.insert(viewController.hashValue)
            let navigationController = AdaptiveStatusBarStyleNavigationController(rootViewController: viewController)
            presentingViewController.showDetailViewController(navigationController, sender: sender)

        case .modal(let animated, let completion):
            let modalNavigationController: UINavigationController = {
                if scene.isOnboarding {
                    return OnboardingNavigationController(rootViewController: viewController)
                } else {
                    return AdaptiveStatusBarStyleNavigationController(rootViewController: viewController)
                }
            }()
            modalNavigationController.modalPresentationCapturesStatusBarAppearance = true
            if let adaptivePresentationControllerDelegate = viewController as? UIAdaptivePresentationControllerDelegate {
                modalNavigationController.presentationController?.delegate = adaptivePresentationControllerDelegate
            }
            presentingViewController.present(modalNavigationController, animated: animated, completion: completion)
        case .popover(let sourceView):
            viewController.modalPresentationStyle = .popover
            viewController.popoverPresentationController?.sourceView = sourceView
            presentingViewController.present(viewController, animated: true, completion: nil)
        case .custom(let transitioningDelegate):
            viewController.modalPresentationStyle = .custom
            viewController.transitioningDelegate = transitioningDelegate
            viewController.modalPresentationCapturesStatusBarAppearance = true
            presentingViewController.present(viewController, animated: true, completion: nil)

        case .customPush(let animated):
            // set delegate in view controller
            assert(sender?.navigationController?.delegate != nil)
            sender?.navigationController?.pushViewController(viewController, animated: animated)

        case .alertController(let animated, let completion):
            viewController.modalPresentationCapturesStatusBarAppearance = true
            presentingViewController.present(viewController, animated: animated, completion: completion)

        case .formSheet(let detents):
            viewController.modalPresentationStyle = .formSheet
            if let sheetPresentation = viewController.sheetPresentationController {
                sheetPresentation.detents = detents ?? [.medium(), .large()]
            }
            presentingViewController.present(viewController, animated: true)
        }

        return viewController
    }

    func switchToTabBar(tab: PirtchTabViewRouter.PirtchTab) {
        PirtchTabViewRouter.current.selectedTab = tab
    }
}

extension SceneCoordinator {
    
    func get(scene: Scene, from sender: UIViewController? = nil) -> UIViewController? {
        let viewController: UIViewController?
        switch scene {
        case .welcome:
            let _viewController = WelcomeViewController()
            viewController = _viewController
        case .pirtchPickServer(let viewModel):
            viewController = PirtchPickServerViewController(coordinator: self, viewModel: viewModel)
        case .pirtchRegister(let viewModel):
            let _viewController = PirtchRegisterViewController()
            _viewController.viewModel = viewModel
            viewController = _viewController
        case .pirtchServerRules(let viewModel):
            let _viewController = PirtchServerRulesViewController(viewModel: viewModel)
            viewController = _viewController
        case .pirtchConfirmEmail(let viewModel):
            let _viewController = PirtchConfirmEmailViewController()
            _viewController.viewModel = viewModel
            viewController = _viewController
        case .pirtchLogin(let authenticationViewModel, let suggestedDomain):
            let loginViewController = PirtchLoginViewController(authenticationViewModel: authenticationViewModel,
                                                                  suggestedDomain: suggestedDomain)
            loginViewController.delegate = self

            viewController = loginViewController
        case .pirtchPrivacyPolicies(let viewModel):
            let policyViewController = PolicyTableViewController(coordinator: self, viewModel: viewModel)
            viewController = policyViewController
        case .pirtchResendEmail(let viewModel):
            let _viewController = PirtchResendEmailViewController()
            _viewController.viewModel = viewModel
            viewController = _viewController
       
        case .report(let viewModel):
            viewController = ReportViewController(viewModel: viewModel)
        case .reportServerRules(let viewModel):
            let _viewController = ReportServerRulesViewController()
            _viewController.viewModel = viewModel
            viewController = _viewController
        case .reportStatus(let viewModel):
            let _viewController = ReportStatusViewController()
            _viewController.viewModel = viewModel
            viewController = _viewController
        case .reportSupplementary(let viewModel):
            let _viewController = ReportSupplementaryViewController()
            _viewController.viewModel = viewModel
            viewController = _viewController
        case .reportResult(let viewModel):
            let _viewController = ReportResultViewController()
            _viewController.viewModel = viewModel
            viewController = _viewController

        case .alertController(let alertController):
            if let popoverPresentationController = alertController.popoverPresentationController {
                assert(
                    popoverPresentationController.sourceView != nil ||
                    popoverPresentationController.sourceRect != .zero ||
                    popoverPresentationController.barButtonItem != nil
                )
            }
            viewController = alertController
        }

        return viewController
    }
}

//MARK: - PirtchLoginViewControllerDelegate

extension SceneCoordinator: PirtchLoginViewControllerDelegate {
    func backButtonPressed(_ viewController: PirtchLoginViewController) {
        viewController.navigationController?.popViewController(animated: true)
    }
}

public extension UIViewController {
    var sceneCoordinator: SceneCoordinator? {
        guard let view = viewIfLoaded else { assert(false); return nil }
        if let coordinator = SceneCoordinator.coordinator(for: view) {
            return coordinator
        }
        if let navView = navigationController?.view {
            return SceneCoordinator.coordinator(for: navView)
        }
        return nil
    }
}
