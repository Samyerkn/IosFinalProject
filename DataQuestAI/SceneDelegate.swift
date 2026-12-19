import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let tabs = UITabBarController()
        tabs.viewControllers = [
            makeTab(root: DashboardViewController(), title: "Главная", symbol: "house.fill"),
            makeTab(root: LearningViewController(), title: "Обучение", symbol: "books.vertical.fill"),
            makeTab(root: ProfileViewController(), title: "Кабинет", symbol: "person.crop.circle.fill"),
            makeTab(root: QuizViewController(), title: "Тест", symbol: "checklist")
        ]
        tabs.tabBar.tintColor = Theme.navy
        let window = UIWindow(windowScene: windowScene); window.rootViewController = tabs; window.tintColor = Theme.navy
        self.window = window; window.makeKeyAndVisible()
    }

    private func makeTab(root: UIViewController, title: String, symbol: String) -> UINavigationController {
        root.title = title
        let navigation = UINavigationController(rootViewController: root)
        navigation.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: symbol), selectedImage: nil)
        return navigation
    }
}
