import Foundation
import Combine

class OnboardingViewModel: ObservableObject {
    @Published var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Добро пожаловать!",
            description: "Загружайте красивые изображения из Unsplash и сохраняйте их в своей коллекции",
            systemImageName: "photo.on.rectangle"
        ),
        OnboardingPage(
            title: "Безлимитный доступ",
            description: "Оформите подписку и получите неограниченное количество загрузок изображений",
            systemImageName: "infinity"
        ),
        OnboardingPage(
            title: "Персонализация",
            description: "Настройте свой профиль, выберите тему и сохраняйте любимые изображения",
            systemImageName: "person.circle"
        )
    ]
    
    private var userDefaultsService: UserDefaultsServiceProtocol
    
    init(userDefaultsService: UserDefaultsServiceProtocol) {
        self.userDefaultsService = userDefaultsService
    }
    
    var canGoBack: Bool {
        currentPage > 0
    }
    
    var canGoForward: Bool {
        currentPage < pages.count - 1
    }
    
    func nextPage() {
        if canGoForward {
            currentPage += 1
        } else {
            completeOnboarding()
        }
    }
    
    func previousPage() {
        if canGoBack {
            currentPage -= 1
        }
    }
    
    func completeOnboarding() {
        userDefaultsService.hasCompletedOnboarding = true
    }
}

