#if DEBUG
import Foundation
import ObjectiveC

public extension NSObject {
    /// 打印 Objective-C Runtime 可见的属性名及属性编码。
    func mk_printProperties(includeInherited: Bool = false, matching keyword: String? = nil) {
        Self.mk_printMembers(of: self, kind: .property, includeInherited: includeInherited, matching: keyword)
    }

    /// 打印实例变量名和类型编码，不读取变量值。
    func mk_printIvars(includeInherited: Bool = false, matching keyword: String? = nil) {
        Self.mk_printMembers(of: self, kind: .ivar, includeInherited: includeInherited, matching: keyword)
    }

    /// 打印实例方法（-）和类方法（+）的选择器及签名编码。
    func mk_printMethods(includeInherited: Bool = false, matching keyword: String? = nil) {
        Self.mk_printMembers(of: self, kind: .method, includeInherited: includeInherited, matching: keyword)
    }

    /// 按声明类打印上述三类成员。关键字只匹配成员名，忽略大小写。
    func mk_printRuntimeInfo(includeInherited: Bool = false, matching keyword: String? = nil) {
        Self.mk_printMembers(of: self, includeInherited: includeInherited, matching: keyword)
    }
}

// MARK: - 视图树和单个对象共用的运行时查询
extension NSObject {
    enum MKDebugMember: String {
        case property, ivar, method
    }

    static func mk_printMembers(
        of object: AnyObject,
        kind: MKDebugMember? = nil,
        includeInherited: Bool,
        matching keyword: String?
    ) {
        var current: AnyClass? = object_getClass(object)
        while let cls = current {
            mk_printDeclaredMembers(of: cls, kind: kind, matching: keyword)
            current = includeInherited ? class_getSuperclass(cls) : nil
        }
    }

    static func mk_forEachIvar(of cls: AnyClass, _ visit: (Ivar, String, String) -> Void) {
        var count: UInt32 = 0
        guard let list = class_copyIvarList(cls, &count) else { return }
        defer { free(list) }
        for ivar in UnsafeBufferPointer(start: list, count: Int(count)) {
            guard let name = ivar_getName(ivar) else { continue }
            let type = ivar_getTypeEncoding(ivar).map { String(cString: $0) } ?? "?"
            visit(ivar, String(cString: name), type)
        }
    }

    static func mk_printDeclaredMembers(of cls: AnyClass, kind: MKDebugMember? = nil, matching keyword: String?) {
        var printedHeader = false
        func log(_ member: MKDebugMember, _ name: String, _ info: String) {
            if let keyword, !keyword.isEmpty, !name.localizedCaseInsensitiveContains(keyword) { return }
            if !printedHeader {
                print("=== \(String(cString: class_getName(cls))) ===")
                printedHeader = true
            }
            print("  [\(member.rawValue)] \(name)  \(info)")
        }

        var count: UInt32 = 0
        if kind == nil || kind == .property, let list = class_copyPropertyList(cls, &count) {
            defer { free(list) }
            for property in UnsafeBufferPointer(start: list, count: Int(count)) {
                let attributes = property_getAttributes(property).map { String(cString: $0) } ?? ""
                log(.property, String(cString: property_getName(property)), attributes)
            }
        }
        if kind == nil || kind == .ivar {
            mk_forEachIvar(of: cls) { _, name, type in log(.ivar, name, type) }
        }
        guard kind == nil || kind == .method else { return }
        func methods(_ target: AnyClass, prefix: String) {
            var count: UInt32 = 0
            guard let list = class_copyMethodList(target, &count) else { return }
            defer { free(list) }
            for method in UnsafeBufferPointer(start: list, count: Int(count)) {
                let name = NSStringFromSelector(method_getName(method))
                let signature = method_getTypeEncoding(method).map { String(cString: $0) } ?? "?"
                log(.method, prefix + name, signature)
            }
        }
        methods(cls, prefix: "-")
        if let meta = object_getClass(cls) { methods(meta, prefix: "+") }
    }
}
#endif
