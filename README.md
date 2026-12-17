# MKDebug

查看视图层级和 Objective-C 运行时成员。支持 iOS 16 及以上，Swift Package 使用 Swift 工具链 6.2 及以上。

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKDebug.git`，选择分支 `master`，将 `MKDebug` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKDebug.git", branch: "master")

// target.dependencies
.product(name: "MKDebug", package: "MKDebug")
```

### CocoaPods

```ruby
pod 'MKDebug', :git => 'https://github.com/Fushanshui-j/MKDebug.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 运行示例

将 [Example/MKExample.swift](Example/MKExample.swift) 加入已有 UIKit 示例应用的 target。在 SceneDelegate 已创建 window 后、调用 makeKeyAndVisible() 前设置根控制器。

```swift
window?.rootViewController = MKDebugExample()
```

以 Debug 配置运行，点击页面中央按钮。控制台先打印 UIView 与 UIButton 的层级，再列出名称包含 title 的方法。

## 从视图树定位控件

```swift
import UIKit
import MKDebug

@MainActor
func inspect(_ view: UIView) {
    #if DEBUG
    view.mk_printViewHierarchy(includeMembers: false)
    view.mk_printProperties(includeInherited: true, matching: "color")
    view.mk_printMethods(matching: "layout")
    view.mk_printIvars()
    #endif
}
```

建议在 viewDidAppear 或用户点击时调用。先关闭成员输出，找到目标视图，再缩小查询范围。不要放在每帧布局或滚动回调里。

| 参数 | 作用 |
| --- | --- |
| includeMembers | 视图树默认显示成员，设为 false 后只看层级 |
| includeInherited | 默认只看当前类声明的成员，设为 true 时继续查看父类 |
| matching | 忽略大小写匹配成员名，不过滤视图节点 |

需要一次查看属性、实例变量和方法时，用 view.mk_printRuntimeInfo(matching: "color")。输出仅涵盖 Objective-C Runtime 可见成员，纯 Swift 成员可能不会出现。不要据此依赖系统私有实现。

所有调试入口都受 #if DEBUG 保护。组件和调用方的 Debug 配置均需定义 DEBUG，Release 中也要用条件编译包住调用。

## 怎样读控制台输出

以示例按钮为例。第一次只看视图树，缩进越深表示子视图层级越深，`#` 后的序号用于在本次输出中定位对象。再对按钮调用 `mk_printMethods(includeInherited: true, matching: "title")`，查看与标题有关的选择器。切换语言或系统版本后，内部视图结构可能不同。

| 想确认的内容 | 对目标控件调用 |
| --- | --- |
| 是否有同名属性 | `mk_printProperties(includeInherited: true, matching: "title")` |
| 当前类声明的实例变量 | `mk_printIvars()` |
| 父类是否提供某个方法 | `mk_printMethods(includeInherited: true, matching: "layout")` |
| 只看层级和父子关系 | `mk_printViewHierarchy(includeMembers: false)` |

成员查询展示名字和类型编码，不读取实例变量的当前值。空结果时先去掉 matching，再开启 includeInherited。若只看到容器，检查子视图是否已经添加，以及是否选中了正确的窗口或页面。
