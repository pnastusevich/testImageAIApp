import Foundation
import SwiftUI

struct User: Codable {
    var name: String
    var email: String
    var themeColor: ThemeColor
    var profileImagePath: String?
    
    init(name: String = "", email: String = "", themeColor: ThemeColor = .blue, profileImagePath: String? = nil) {
        self.name = name
        self.email = email
        self.themeColor = themeColor
        self.profileImagePath = profileImagePath
    }
}

enum ThemeColor: String, Codable, CaseIterable {
    case blue = "blue"
    case green = "green"
    case purple = "purple"
    case orange = "orange"
    case pink = "pink"
    
    var color: Color {
        switch self {
        case .blue:
            return .blue
        case .green:
            return .green
        case .purple:
            return .purple
        case .orange:
            return .orange
        case .pink:
            return .pink
        }
    }
    
    var displayName: String {
        switch self {
        case .blue:
            return "Синий"
        case .green:
            return "Зелёный"
        case .purple:
            return "Фиолетовый"
        case .orange:
            return "Оранжевый"
        case .pink:
            return "Розовый"
        }
    }
}

