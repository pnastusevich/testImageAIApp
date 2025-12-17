import SwiftUI

struct MainTabView: View {
    @ObservedObject var imageLoaderViewModel: ImageLoaderViewModel
    @ObservedObject var profileViewModel: ProfileViewModel
    let onShowPaywall: (() -> Void)?
    
    init(imageLoaderViewModel: ImageLoaderViewModel, profileViewModel: ProfileViewModel, onShowPaywall: (() -> Void)? = nil) {
        self.imageLoaderViewModel = imageLoaderViewModel
        self.profileViewModel = profileViewModel
        self.onShowPaywall = onShowPaywall
    }
    
    var body: some View {
        TabView {
            ImageLoaderView(viewModel: imageLoaderViewModel, onShowPaywall: onShowPaywall)
                .tabItem {
                    Image(systemName: "photo.on.rectangle")
                    Text("Изображения")
                }
            
            ProfileView(viewModel: profileViewModel)
                .tabItem {
                    Image(systemName: "person.circle")
                    Text("Профиль")
                }
        }
    }
}

