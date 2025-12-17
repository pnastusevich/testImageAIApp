import SwiftUI

struct ContentView: View {
    @StateObject private var appViewModel: AppViewModel
    @StateObject private var onboardingViewModel: OnboardingViewModel
    @StateObject private var paywallViewModel: PaywallViewModel
    @StateObject private var imageLoaderViewModel: ImageLoaderViewModel
    @StateObject private var profileViewModel: ProfileViewModel
    
    init() {
        let userDefaultsService = UserDefaultsService()
        let fileManagerService = FileManagerService()
        let networkService = NetworkService()
        let subscriptionService = SubscriptionService(userDefaultsService: userDefaultsService)
        
        let appVM = AppViewModel(userDefaultsService: userDefaultsService)
        let onboardingVM = OnboardingViewModel(userDefaultsService: userDefaultsService)
        let paywallVM = PaywallViewModel(subscriptionService: subscriptionService)
        let imageLoaderVM = ImageLoaderViewModel(
            networkService: networkService,
            fileManagerService: fileManagerService,
            userDefaultsService: userDefaultsService
        )
        let profileVM = ProfileViewModel(
            userDefaultsService: userDefaultsService,
            fileManagerService: fileManagerService
        )
        
        _appViewModel = StateObject(wrappedValue: appVM)
        _onboardingViewModel = StateObject(wrappedValue: onboardingVM)
        _paywallViewModel = StateObject(wrappedValue: paywallVM)
        _imageLoaderViewModel = StateObject(wrappedValue: imageLoaderVM)
        _profileViewModel = StateObject(wrappedValue: profileVM)
    }
    
    var body: some View {
        Group {
            switch appViewModel.appState {
            case .onboarding:
                OnboardingView(viewModel: onboardingViewModel) {
                    appViewModel.moveToPaywall()
                }
            case .paywall:
                PaywallView(viewModel: paywallViewModel, onPurchaseComplete: {
                    appViewModel.moveToMain()
                }, onDismiss: {
                    appViewModel.moveToMain()
                })
            case .main:
                MainTabView(
                    imageLoaderViewModel: imageLoaderViewModel,
                    profileViewModel: profileViewModel,
                    onShowPaywall: {
                        appViewModel.moveToPaywall()
                    }
                )
            }
        }
    }
}

#Preview {
    ContentView()
}
