#if DEBUG
import UIKit
import ObjectiveC

public extension UIView {
    /// 在布局完成后打印当前视图及全部子视图。#编号表示视图树中的对象。
    /// matching 只筛选成员名，视图树始终完整。每个类的成员只打印一次。
    @MainActor
    func mk_printViewHierarchy(
        includeMembers: Bool = true,
        includeInherited: Bool = false,
        matching keyword: String? = nil
    ) {
        var nodes: [(view: UIView, depth: Int)] = []
        var classes: [AnyClass] = []
        var seen = Set<ObjectIdentifier>()
        var references: [ObjectIdentifier: [String]] = [:]

        // 只检查可能持有视图的对象变量，不调用未知 getter，不遍历任意对象图。
        func inspect(_ owner: AnyObject, path: String, allowProvider: Bool) {
            var current: AnyClass? = object_getClass(owner)
            while let cls = current {
                if includeMembers, (includeInherited || cls === object_getClass(owner)),
                   seen.insert(ObjectIdentifier(cls)).inserted {
                    classes.append(cls)
                }
                NSObject.mk_forEachIvar(of: cls) { ivar, name, type in
                    guard type.hasPrefix("@") else { return }
                    // 部分系统版本的 UIButton 将背景、图标和标题交给内部对象管理。
                    let provider = allowProvider && name.localizedCaseInsensitiveContains("visualProvider")
                    guard provider || type.contains("View") || type.contains("Label")
                        || name.hasSuffix("View") || name.hasSuffix("Label") else { return }
                    guard let object = object_getIvar(owner, ivar) as AnyObject? else { return }
                    let fullPath = path + "." + name
                    if let view = object as? UIView, view !== owner {
                        references[ObjectIdentifier(view), default: []].append(fullPath)
                    } else if provider {
                        inspect(object, path: fullPath, allowProvider: false)
                    }
                }
                current = class_getSuperclass(cls)
            }
        }

        func collect(_ view: UIView, depth: Int) {
            let index = nodes.count
            nodes.append((view, depth))
            inspect(view, path: "#\(index)", allowProvider: view is UIButton)
            for child in view.subviews {
                collect(child, depth: depth + 1)
            }
        }

        collect(self, depth: 0)
        print("=== \(type(of: self)) view hierarchy ===")
        for (index, node) in nodes.enumerated() {
            let view = node.view
            let indent = String(repeating: "  ", count: node.depth)
            let address = Unmanaged.passUnretained(view).toOpaque()
            let refs = references[ObjectIdentifier(view)]?.joined(separator: ", ") ?? ""
            print("\(indent)#\(index) \(type(of: view)) \(address) \(refs)")
            print("\(indent)  frame=\(view.frame) hidden=\(view.isHidden) alpha=\(view.alpha)")
        }
        for cls: AnyClass in classes {
            NSObject.mk_printDeclaredMembers(of: cls, matching: keyword)
        }
    }
}
#endif
