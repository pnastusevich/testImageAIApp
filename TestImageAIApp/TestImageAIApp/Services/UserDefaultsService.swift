import Foundation
import Combine

protocol UserDefaultsServiceProtocol: AnyObject {
    var hasCompletedOnboarding: Bool { get set }
    var hasActiveSubscription: Bool { get set }
    var subscriptionType: SubscriptionType? { get set }
    var user: User? { get set }
    var freeDownloadsCount: Int { get set }
    var savedImageIds: [String] { get set }
}

class UserDefaultsService: UserDefaultsServiceProtocol {
    private let defaults = UserDefaults.standard
    
    private enum Keys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let hasActiveSubscription = "hasActiveSubscription"
        static let subscriptionType = "subscriptionType"
        static let user = "user"
        static let freeDownloadsCount = "freeDownloadsCount"
        static let savedImageIds = "savedImageIds"
    }
    
    var hasCompletedOnboarding: Bool {
        get {
            defaults.bool(forKey: Keys.hasCompletedOnboarding)
        }
        set {
            defaults.set(newValue, forKey: Keys.hasCompletedOnboarding)
        }
    }
    
    var hasActiveSubscription: Bool {
        get {
            defaults.bool(forKey: Keys.hasActiveSubscription)
        }
        set {
            defaults.set(newValue, forKey: Keys.hasActiveSubscription)
        }
    }
    
    var subscriptionType: SubscriptionType? {
        get {
            guard let rawValue = defaults.string(forKey: Keys.subscriptionType),
                  let type = SubscriptionType(rawValue: rawValue) else {
                return nil
            }
            return type
        }
        set {
            if let type = newValue {
                defaults.set(type.rawValue, forKey: Keys.subscriptionType)
            } else {
                defaults.removeObject(forKey: Keys.subscriptionType)
            }
        }
    }
    
    var user: User? {
        get {
            guard let data = defaults.data(forKey: Keys.user),
                  let user = try? JSONDecoder().decode(User.self, from: data) else {
                return nil
            }
            return user
        }
        set {
            if let user = newValue,
               let data = try? JSONEncoder().encode(user) {
                defaults.set(data, forKey: Keys.user)
            } else {
                defaults.removeObject(forKey: Keys.user)
            }
        }
    }
    
    var freeDownloadsCount: Int {
        get {
            defaults.integer(forKey: Keys.freeDownloadsCount)
        }
        set {
            defaults.set(newValue, forKey: Keys.freeDownloadsCount)
        }
    }
    
    var savedImageIds: [String] {
        get {
            defaults.stringArray(forKey: Keys.savedImageIds) ?? []
        }
        set {
            defaults.set(newValue, forKey: Keys.savedImageIds)
        }
    }
}

