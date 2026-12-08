//
//  APIService+CoreData+Notification.swift
//  Pirtch
//
//  Created by ihugo on 2021/4/11.
//

import Foundation
import CoreData // Needed until migration of push notification subscriptions has had time to occur
import CoreDataStack // Needed until migration of push notification subscriptions has had time to occur
import PirtchSDK

extension APIService.CoreData {
    
    public static func createOrFetchSubscription(
        into managedObjectContext: NSManagedObjectContext,
        setting: Setting,
        policy: Pirtch.API.Subscriptions.Policy
    ) -> (subscription: Subscription, isCreated: Bool) {
        let oldSubscription = setting.subscriptions?.first(where: { subscription in
            subscription.policyRaw == policy.rawValue
        })
        
        if let oldSubscription = oldSubscription {
            oldSubscription.setting = setting
            return (oldSubscription, false)
        } else {
            let subscriptionProperty = Subscription.Property(policyRaw: policy.rawValue)
            let subscription = Subscription.insert(
                into: managedObjectContext,
                property: subscriptionProperty,
                setting: setting
            )
            let alertProperty = SubscriptionAlerts.Property(policy: policy)
            subscription.alert = SubscriptionAlerts.insert(
                into: managedObjectContext,
                property: alertProperty,
                subscription: subscription
            )
                
            return (subscription, true)
        }
    }
    
}

extension APIService.CoreData {
    
    static func merge(
        subscription: Subscription,
        property: Subscription.Property,
        networkDate: Date
    ) {
        // TODO:
    }
    
}
