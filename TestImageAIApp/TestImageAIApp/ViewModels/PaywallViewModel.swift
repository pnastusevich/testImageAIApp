import Foundation
import Combine

class PaywallViewModel: ObservableObject {
    @Published var selectedSubscription: SubscriptionType = .month
    @Published var isPurchasing = false
    @Published var purchaseError: String?
    @Published var purchaseSuccessful = false
    
    private let subscriptionService: SubscriptionServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(subscriptionService: SubscriptionServiceProtocol) {
        self.subscriptionService = subscriptionService
    }
    
    func purchaseSubscription() {
        isPurchasing = true
        purchaseError = nil
        purchaseSuccessful = false
        
        subscriptionService.purchaseSubscription(selectedSubscription)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isPurchasing = false
                    if case .failure(let error) = completion {
                        self?.purchaseError = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] success in
                    if success {
                        self?.purchaseSuccessful = true
                    }
                }
            )
            .store(in: &cancellables)
    }
}

