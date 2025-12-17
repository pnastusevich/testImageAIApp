import Foundation
import Combine
import SwiftUI

class ProfileViewModel: ObservableObject {
    @Published var user: User
    @Published var profileImage: UIImage?
    
    private let userDefaultsService: UserDefaultsServiceProtocol
    private let fileManagerService: FileManagerServiceProtocol
    
    init(
        userDefaultsService: UserDefaultsServiceProtocol,
        fileManagerService: FileManagerServiceProtocol
    ) {
        self.userDefaultsService = userDefaultsService
        self.fileManagerService = fileManagerService
        
        if let savedUser = userDefaultsService.user {
            self.user = savedUser
            if let imagePath = savedUser.profileImagePath {
                self.profileImage = fileManagerService.loadProfileImage(fromPath: imagePath)
            }
        } else {
            self.user = User()
        }
    }
    
    func updateName(_ name: String) {
        user.name = name
        saveUser()
    }
    
    func updateEmail(_ email: String) {
        user.email = email
        saveUser()
    }
    
    func updateThemeColor(_ color: ThemeColor) {
        user.themeColor = color
        saveUser()
    }
    
    func updateProfileImage(_ image: UIImage) {
        profileImage = image
        if let path = fileManagerService.saveProfileImage(image) {
            user.profileImagePath = path
            saveUser()
        }
    }
    
    private func saveUser() {
        userDefaultsService.user = user
    }
}

