import MKDebug
import UIKit

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UINavigationController(rootViewController: MKDebugExample())
        window.tintColor = .systemIndigo
        window.makeKeyAndVisible()
        self.window = window
    }
}

// MARK: - MKDebug 使用示例

final class MKDebugExample: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "视图检查"
        view.backgroundColor = .systemBackground
        let button = UIButton(type: .system)
        button.configuration = .tinted()
        button.setTitle("在控制台查看层级", for: .normal)
        button.sizeToFit()
        button.center = view.center
        button.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
        view.addSubview(button)
        #if DEBUG
        button.addAction(UIAction { [weak self, weak button] _ in
            button?.setTitle("已输出 · 再次检查", for: .normal)
            button?.mk_printProperties()
            self?.view.mk_printViewHierarchy(includeMembers: false)
            button?.mk_printMethods(includeInherited: true, matching: "title")
        }, for: .touchUpInside)
        #else
        button.setTitle("请使用 Debug", for: .normal)
        #endif
    }
}
