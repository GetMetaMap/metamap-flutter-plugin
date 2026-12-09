Pod::Spec.new do |s|
  s.name             = 'metamap_plugin_flutter'
  s.version          = '4.5.40'
  s.summary          = 'Flutter plugin for MetaMap SDK'
  s.description      = <<-DESC
Flutter plugin for Mati SDK
                       DESC
  s.homepage         = 'http://getmati.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'MetaMap' => 'avetik.sukiasyan@metamap.com' }
  s.source           = { :path => '.' }
  # Shared with the Swift Package Manager target in metamap_plugin_flutter/Package.swift
  s.source_files = 'metamap_plugin_flutter/Sources/metamap_plugin_flutter/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '15.6'
  s.static_framework = true
  s.dependency 'MetaMapSDK', "3.23.34"
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version = '5.0'
end
