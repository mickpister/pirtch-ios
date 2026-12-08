//
//  SettingService.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-4-25.
//

import UIKit
import Combine
import CoreDataStack // Needed until migration of push notification subscriptions has had time to occur
import PirtchSDK
import PirtchAsset
import PirtchLocalization
import PirtchCommon

@MainActor
public final class SettingService {
    
    public static let shared = { SettingService() }()
    
    var disposeBag = Set<AnyCancellable>()
    
    // input
    var apiService: APIService { APIService.shared }
    var notificationService: NotificationService { NotificationService.shared
    }
    // output
    let settingFetchedResultController: SettingFetchedResultController
    public let _currentSetting = CurrentValueSubject<Setting?, Never>(nil)
    
    private init() {
        self.settingFetchedResultController = SettingFetchedResultController()

        if !UserDefaults.standard.didMigratePushNotifications {
            // create setting (if non-exist) for authenticated users
            AuthenticationServiceProvider.shared.$pirtchAuthenticationBoxes
                .compactMap { pirtchAuthenticationBoxes -> AnyPublisher<[PirtchAuthenticationBox], Never>? in
                    let managedObjectContext = PersistenceManager.shared.backgroundManagedObjectContext
                    return managedObjectContext.performChanges {
                        for authenticationBox in pirtchAuthenticationBoxes {
                            let domain = authenticationBox.domain
                            let userID = authenticationBox.userID
                            _ = APIService.CoreData.createOrMergeSetting(
                                into: managedObjectContext,
                                property: Setting.Property(
                                    domain: domain,
                                    userID: userID
                                )
                            )
                        }   // end for
                    }
                    .map { _ in pirtchAuthenticationBoxes }
                    .eraseToAnyPublisher()
                }
                .sink { _ in
                    // do nothing
                }
                .store(in: &disposeBag)
        }
        
        // bind current setting
        Publishers.CombineLatest(
            AuthenticationServiceProvider.shared.$pirtchAuthenticationBoxes,
            settingFetchedResultController.settings
        )
        .sink { [weak self] pirtchAuthenticationBoxes, settings in
            guard let self = self else { return }
            guard !UserDefaults.standard.didMigratePushNotifications else { return }
            guard let activePirtchAuthenticationBox = pirtchAuthenticationBoxes.first else { return }
            let currentSetting = setting(for: activePirtchAuthenticationBox)
            self._currentSetting.value = currentSetting
        }
        .store(in: &disposeBag)
    }
}

extension SettingService {
    
    public static func openSettingsAlertController(title: String, message: String) -> UIAlertController {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let settingAction = UIAlertAction(title: L10n.Common.Controls.Actions.settings, style: .default) { _ in
            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
        alertController.addAction(settingAction)
        let cancelAction = UIAlertAction(title: L10n.Common.Controls.Actions.cancel, style: .cancel, handler: nil)
        alertController.addAction(cancelAction)
        return alertController
    }
}

extension SettingService {
    public func setting(for userAuthBox: PirtchAuthenticationBox) -> Setting? {
        return settingFetchedResultController.settings.value.first(where: { setting in
            return setting.domain == userAuthBox.domain
            && setting.userID == userAuthBox.userID
        })
    }
    
    public func deleteSetting(for userAuthBox: PirtchAuthenticationBox) {
        let managedObjectContext = PersistenceManager.shared.backgroundManagedObjectContext
        if let setting = setting(for: userAuthBox) {
            let settingID = setting.objectID
            do {
                let toDelete = try managedObjectContext.existingObject(with: settingID)
                managedObjectContext.delete(toDelete)
            } catch {
                // TODO: handle error?
            }
        }
    }
}
