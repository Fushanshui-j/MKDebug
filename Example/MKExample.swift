import UIKit
import MKDebug

final class MKDebugExample: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let button = UIButton(type: .system)
        button.setTitle("在控制台查看层级", for: .normal)
        button.sizeToFit()
        button.center = view.center
        button.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
        view.addSubview(button)
        #if DEBUG
        button.addAction(UIAction { [weak self, weak button] _ in
            self?.view.mk_printViewHierarchy(includeMembers: false)
            button?.mk_printMethods(includeInherited: true, matching: "title")
        }, for: .touchUpInside)
        #else
        button.setTitle("请使用 Debug", for: .normal)
        #endif
    }
}
