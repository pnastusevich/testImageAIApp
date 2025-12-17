import Foundation

struct UnsplashImage: Codable, Identifiable {
    let id: String
    let urls: ImageURLs
    let description: String?
    
    struct ImageURLs: Codable {
        let regular: String
        let small: String
    }
}

