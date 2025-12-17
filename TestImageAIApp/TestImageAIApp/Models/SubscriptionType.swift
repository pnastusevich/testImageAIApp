import Foundation

enum SubscriptionType: String, Codable, Equatable {
    case month = "month"
    case year = "year"
    
    var displayName: String {
        switch self {
        case .month:
            return "Месяц"
        case .year:
            return "Год"
        }
    }
    
    var price: String {
        switch self {
        case .month:
            return "299 ₽"
        case .year:
            return "1999 ₽"
        }
    }
    
    var discount: String? {
        switch self {
        case .month:
            return nil
        case .year:
            return "Скидка 44%"
        }
    }
}

