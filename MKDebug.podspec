Pod::Spec.new do |s|
  s.name = 'MKDebug'
  s.version = '1.0.0'
  s.summary = '运行时成员与视图层级调试'
  s.homepage = 'https://github.com/Fushanshui-j/MKDebug'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKDebug.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKDebug/**/*.swift'
end
