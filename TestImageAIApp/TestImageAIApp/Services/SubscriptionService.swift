import Foundation
import Combine

protocol SubscriptionServiceProtocol {
    func purchaseSubscription(_ type: SubscriptionType) -> AnyPublisher<Bool, Error>
    func restoreSubscription() -> AnyPublisher<Bool, Error>
}

class SubscriptionService: SubscriptionServiceProtocol {
    private var userDefaultsService: UserDefaultsServiceProtocol
    
    init(userDefaultsService: UserDefaultsServiceProtocol) {
        self.userDefaultsService = userDefaultsService
    }
    
    func purchaseSubscription(_ type: SubscriptionType) -> AnyPublisher<Bool, Error> {
        return Future { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self?.userDefaultsService.hasActiveSubscription = true
                self?.userDefaultsService.subscriptionType = type
                promise(.success(true))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func restoreSubscription() -> AnyPublisher<Bool, Error> {
        return Future { [weak self] promise in
            let hasSubscription = self?.userDefaultsService.hasActiveSubscription ?? false
            promise(.success(hasSubscription))
        }
        .eraseToAnyPublisher()
    }
}

