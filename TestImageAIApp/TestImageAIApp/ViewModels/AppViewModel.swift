import Foundation
import Combine

enum AppState {
    case onboarding
    case paywall
    case main
}

class AppViewModel: ObservableObject {
    @Published var appState: AppState = .onboarding
    
    private let userDefaultsService: UserDefaultsServiceProtocol
    
    init(userDefaultsService: UserDefaultsServiceProtocol) {
        self.userDefaultsService = userDefaultsService
        determineInitialState()
    }
    
    private func determineInitialState() {
        if userDefaultsService.hasActiveSubscription {
            appState = .main
        } else if userDefaultsService.hasCompletedOnboarding {
            appState = .paywall
        } else {
            appState = .onboarding
        }
    }
    
    func moveToMain() {
        appState = .main
    }
    
    func moveToPaywall() {
        appState = .paywall
    }
}

