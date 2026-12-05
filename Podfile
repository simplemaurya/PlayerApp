platform :ios, '15.0'

use_frameworks! :linkage => :static

# Common pods shared by all targets
def shared_pods
  pod 'Alamofire', '~> 4.9.1'
  pod 'MZDownloadManager'
  pod 'FBSDKCoreKit', '16.3.1'
  pod 'FBSDKLoginKit', '16.3.1'
  pod 'Firebase/Core', '~> 10.0'
  pod 'Firebase/Analytics', '~> 10.0'
  pod 'Firebase/Auth', '~> 10.0'
  pod 'Firebase/Messaging', '~> 10.0'
  pod 'Firebase/Crashlytics', '~> 10.0'
  pod 'GoogleSignIn'
  pod 'GoogleAds-IMA-iOS-SDK', '~> 3.10'
  pod 'google-cast-sdk'
  pod 'IQDropDownTextField'
  pod 'IQKeyboardManager'
end

target 'Sapphire' do
  shared_pods
end

target 'AFG' do
  shared_pods
end

target 'Almasrah' do
  shared_pods
end

target 'BeaconTV' do
  shared_pods
end

target 'Bloss Africa' do
  shared_pods
end

target 'BOM PIC' do
  shared_pods
end

target 'BritAsia TV' do
  shared_pods
end

target 'Chilling' do
  shared_pods
end

target 'Curedemy' do
  shared_pods
end

target 'Dambe Warriors' do
  shared_pods
end

target 'GO TV' do
  shared_pods
end

target 'IROKOtv' do
  shared_pods
end

target 'Julius Plus' do
  shared_pods
end

target 'MuviOnyx' do
  shared_pods
end

target 'MyHiLight.Tv' do
  shared_pods
end

target 'Red Eye Valley' do
  shared_pods
end

target 'Saint Michaels Fight Promotions' do
  shared_pods
end

target 'Samuh Bhutan' do
  shared_pods
end

target 'Sigma' do
  shared_pods
end

target 'Starrrt App' do
  shared_pods
end

target 'TevyNow Network' do
  shared_pods
end

target 'ThanthiOne' do
  shared_pods
end

post_install do |installer|
  installer.generated_projects.each do |project|
    project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
      end
    end
  end
end
