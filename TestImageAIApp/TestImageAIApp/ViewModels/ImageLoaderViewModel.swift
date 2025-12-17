import Foundation
import Combine
import SwiftUI

class ImageLoaderViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var currentImage: UIImage?
    @Published var currentImageId: String?
    @Published var savedImages: [String] = []
    @Published var errorMessage: String?
    @Published var canDownload: Bool = true
    
    private let networkService: NetworkServiceProtocol
    let fileManagerService: FileManagerServiceProtocol
    let userDefaultsService: UserDefaultsServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(
        networkService: NetworkServiceProtocol,
        fileManagerService: FileManagerServiceProtocol,
        userDefaultsService: UserDefaultsServiceProtocol
    ) {
        self.networkService = networkService
        self.fileManagerService = fileManagerService
        self.userDefaultsService = userDefaultsService
        
        loadSavedImages()
        updateDownloadAvailability()
    }
    
    func loadRandomImage() {
        guard canDownload else {
            errorMessage = "Достигнут лимит бесплатных загрузок. Оформите подписку для неограниченного доступа."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        networkService.fetchRandomImage()
            .flatMap { [weak self] image -> AnyPublisher<(UnsplashImage, Data), Error> in
                guard let self = self else {
                    return Fail(error: URLError(.unknown))
                        .eraseToAnyPublisher()
                }
                return self.networkService.downloadImage(from: image.urls.regular)
                    .map { (image, $0) }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] image, data in
                    guard let self = self,
                          let uiImage = UIImage(data: data) else {
                        return
                    }
                    
                    self.currentImage = uiImage
                    self.currentImageId = image.id
                    self.isLoading = false
                }
            )
            .store(in: &cancellables)
    }
    
    func saveCurrentImage() {
        guard let image = currentImage,
              let id = currentImageId else {
            return
        }
        
        if fileManagerService.saveImage(image, withId: id) != nil {
            var savedIds = userDefaultsService.savedImageIds
            if !savedIds.contains(id) {
                savedIds.append(id)
                userDefaultsService.savedImageIds = savedIds
                loadSavedImages()
            }
        }
    }
    
    func loadSavedImages() {
        savedImages = userDefaultsService.savedImageIds
    }
    
    func getImagePath(for id: String) -> String? {
        let paths = fileManagerService.getAllSavedImagePaths()
        return paths.first { $0.contains(id) }
    }
    
    func updateDownloadAvailability() {
        let hasSubscription = userDefaultsService.hasActiveSubscription
        let freeCount = userDefaultsService.freeDownloadsCount
        
        if hasSubscription {
            canDownload = true
        } else {
            canDownload = freeCount < 2
        }
    }
    
    func downloadImage() {
        guard canDownload else {
            return
        }
        
        if !userDefaultsService.hasActiveSubscription {
            userDefaultsService.freeDownloadsCount += 1
        }
        
        loadRandomImage()
        updateDownloadAvailability()
    }
}

