import Foundation
import Combine

protocol NetworkServiceProtocol {
    func fetchRandomImage() -> AnyPublisher<UnsplashImage, Error>
    func downloadImage(from url: String) -> AnyPublisher<Data, Error>
}

class NetworkService: NetworkServiceProtocol {
    private let accessKey = "550MR2R0jCcg7OYIq74phAjY-3LPYeP8GW2cGQHC3SE"
    private let baseURL = "https://api.unsplash.com"
    
    private var session: URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.httpAdditionalHeaders = [
            "Authorization": "Client-ID \(accessKey)"
        ]
        return URLSession(configuration: configuration)
    }
    
    func fetchRandomImage() -> AnyPublisher<UnsplashImage, Error> {
        guard let url = URL(string: "\(baseURL)/photos/random") else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: UnsplashImage.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func downloadImage(from url: String) -> AnyPublisher<Data, Error> {
        guard let imageURL = URL(string: url) else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: imageURL)
            .map(\.data)
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
}

