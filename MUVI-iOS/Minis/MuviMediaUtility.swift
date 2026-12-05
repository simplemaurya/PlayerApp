//
//  MuviMediaUtility.swift
//  MUVI-iOS
//
//  Created by Dheeraj Kumar Mani on 07/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation
import Photos
import PhotosUI
import MobileCoreServices

final class MuviMedia {
    
    static let shared = MuviMedia()
    
    enum SourceType: String {
        case camera = "Camera"
        case photos = "Gallery"
    }
    
    func openImagePicker(for sourceType: SourceType) -> UIImagePickerController? {

        let picker = UIImagePickerController()

        let availableSource: UIImagePickerController.SourceType
        = (sourceType == .camera)
        ? UIImagePickerController.SourceType.camera
        : UIImagePickerController.SourceType.savedPhotosAlbum
        
        if UIImagePickerController.isSourceTypeAvailable(availableSource) {
            
            DispatchQueue.main.async {
                
                switch sourceType {
                case .camera:
                    picker.sourceType = UIImagePickerController.SourceType.camera
                    picker.cameraDevice = .rear
                    picker.mediaTypes = [kUTTypeMovie as String]
                    picker.showsCameraControls = true
                    picker.isNavigationBarHidden = false
                    picker.isToolbarHidden = false
                    picker.cameraCaptureMode = .video
                    picker.videoQuality = .typeIFrame1280x720
                    picker.allowsEditing = true

                case .photos:
                    picker.sourceType = UIImagePickerController.SourceType.savedPhotosAlbum
                    picker.mediaTypes = UIImagePickerController.availableMediaTypes(for: .savedPhotosAlbum)!
                    picker.mediaTypes = ["public.movie"]
                    picker.modalPresentationStyle = .fullScreen
                }

                picker.allowsEditing = true
            }
            return picker
        }
        return nil

    }
    
    func showAlertForNoPermissions(_ picker: SourceType,
                                   with screenBackAction: @escaping () -> Void) -> UIAlertController {
                
        let alertTitle =  LanguageTranslation.shared.getLangString(key: (picker == .camera) ?  LanguageKey.noCameraAccess : LanguageKey.noPhotosAccess)
        let alertMessage =  LanguageTranslation.shared.getLangString(key: (picker == .camera) ?  LanguageKey.allowCameraAccessMsg : LanguageKey.allowPhotosAccessMsg)
        let cancelTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL)
        let openSettingsTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.openSettings)
        
        let alert = UIAlertController(title: alertTitle, message: alertMessage,
                                      preferredStyle: UIAlertController.Style.alert)
        
        alert.addAction(UIAlertAction(title: cancelTitle, style: UIAlertAction.Style.cancel, handler: { _ in screenBackAction() }))
        
        alert.addAction(UIAlertAction(title: openSettingsTitle, style: UIAlertAction.Style.default, handler: { _ in
            screenBackAction()
            UIApplication.shared.open(NSURL(string:UIApplication.openSettingsURLString)! as URL,
                                      options: [:], completionHandler: nil)
        }))
        
        return alert
    }
    
}

extension PHAssetCollection {
    
    // MARK: - Public methods
    
    func getCoverImgWithSize(_ size: CGSize) -> UIImage! {
        let assets = PHAsset.fetchAssets(in: self, options: nil)
        let asset = assets.firstObject
        return asset?.getAssetThumbnail(size: size)
    }
    
    func hasAssets() -> Bool {
        let assets = PHAsset.fetchAssets(in: self, options: nil)
        return assets.count > 0
    }
    
}

extension PHPhotoLibrary {
    
    // MARK: - Public methods
    
    static func checkAuthorizationStatus(completion: @escaping (_ status: Bool) -> Void) {
        if PHPhotoLibrary.authorizationStatus() == PHAuthorizationStatus.authorized {
            completion(true)
        } else {
            PHPhotoLibrary.requestAuthorization({ (newStatus) in
                if newStatus == PHAuthorizationStatus.authorized {
                    completion(true)
                } else {
                    completion(false)
                }
            })
        }
    }
    
}


extension PHAsset {
    
    // MARK: - Public methods
    
    func getAssetThumbnail(size: CGSize) -> UIImage {
        let manager = PHImageManager.default()
        let option = PHImageRequestOptions()
        var thumbnail = UIImage()
        option.isSynchronous = true
        manager.requestImage(for: self, targetSize: size, contentMode: .aspectFill, options: option, resultHandler: {(result, info)->Void in
            thumbnail = result!
        })
        
        return thumbnail
    }
    
    func getOrginalImage(complition:@escaping (UIImage) -> Void) {
        let manager = PHImageManager.default()
        let option = PHImageRequestOptions()
        var image = UIImage()
        manager.requestImage(for: self, targetSize: PHImageManagerMaximumSize, contentMode: .default, options: option, resultHandler: {(result, info)->Void in
            image = result!
            
            complition(image)
        })
    }
    
    func getImageFromPHAsset() -> UIImage {
        var image = UIImage()
        let requestOptions = PHImageRequestOptions()
        requestOptions.resizeMode = PHImageRequestOptionsResizeMode.exact
        requestOptions.deliveryMode = PHImageRequestOptionsDeliveryMode.highQualityFormat
        requestOptions.isSynchronous = true
        
        if (self.mediaType == PHAssetMediaType.image) {
            PHImageManager.default().requestImage(for: self, targetSize: PHImageManagerMaximumSize, contentMode: .default, options: requestOptions, resultHandler: { (pickedImage, info) in
                image = pickedImage!
            })
        }
        return image
    }
    
}

extension PHAsset {

    func getURL(completionHandler : @escaping ((_ responseURL : URL?) -> Void)){
        if self.mediaType == .image {
            let options: PHContentEditingInputRequestOptions = PHContentEditingInputRequestOptions()
            options.canHandleAdjustmentData = {(adjustmeta: PHAdjustmentData) -> Bool in
                return true
            }
            self.requestContentEditingInput(with: options, completionHandler: {(contentEditingInput: PHContentEditingInput?, info: [AnyHashable : Any]) -> Void in
                completionHandler(contentEditingInput!.fullSizeImageURL as URL?)
            })
        } else if self.mediaType == .video {
            let options: PHVideoRequestOptions = PHVideoRequestOptions()
            options.version = .original
            PHImageManager.default().requestAVAsset(forVideo: self, options: options, resultHandler: {(asset: AVAsset?, audioMix: AVAudioMix?, info: [AnyHashable : Any]?) -> Void in
                if let urlAsset = asset as? AVURLAsset {
                    let localVideoUrl: URL = urlAsset.url as URL
                    completionHandler(localVideoUrl)
                } else {
                    completionHandler(nil)
                }
            })
        }
    }
}
