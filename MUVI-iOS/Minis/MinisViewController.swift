//
//  MinisViewController.swift
//  Sapphire
//
//  Created by Anshuman Das on 10/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Photos
import PhotosUI
import MobileCoreServices
import AVFoundation
import Muvi6APISDK

class MinisViewController: UIViewController {

    @IBOutlet var createLbl: UILabel!
    @IBOutlet var descriptionLbl: UILabel!
    @IBOutlet var browseBtn: UIButton!
    @IBOutlet var mainView: UIView!
    @IBOutlet var stackView: UIStackView!
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    let picker = UIImagePickerController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.mainView.backgroundColor = UIColor.appbackgroundColor()
        self.setUpUI()
        self.configureNavbar("")
        self.changeStatusBarStyle()
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        if self.appD.fromMiniTabbar {
            self.stackView.isHidden = true
        }
        else {
            self.stackView.isHidden = false
        }
    }
    
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
      
    if MuviTemplate.shared.activeTemplate == .Phoenix {
      if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
        tabBarController.tabBar.isHidden = true
        edgesForExtendedLayout = UIRectEdge.bottom
        extendedLayoutIncludesOpaqueBars = true
      }
      
      if self.appD.pickerViewSelected == true {
        self.appD.pickerViewSelected = false
        // self.openImagePicker(for: .photos)
        // self.showOptionsToChoosePickerType()
      }

    } else if MuviTemplate.shared.activeTemplate == .Raiden {
      if let tabBarController = self.tabBarController as? RaidenTabbarViewController{
        tabBarController.tabBar.isHidden = true
        edgesForExtendedLayout = UIRectEdge.bottom
        extendedLayoutIncludesOpaqueBars = true
      }
    }

    if self.appD.pickerViewSelected == true {
      self.appD.pickerViewSelected = false
      // self.openImagePicker(for: .photos)
      // self.showOptionsToChoosePickerType()
    }
    //Update language
    createLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_A_MINI),font: UIFont.lblBold().withSize(18),textColor: UIColor.textColor(),textAlignment: .center)
    descriptionLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.UPLOAD_AND_ADD_INTERACTIVE_TEXT_TO_MINI),font: UIFont.normalText().withSize(12),textColor: UIColor.textColor().withAlphaComponent(0.8),textAlignment: .center)
    browseBtn.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.BROWSE_VIDEO), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor())
  }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return statusBarStyle
    }
    
    func changeStatusBarStyle(){
        switch appD.themeType {
          case 0: statusBarStyle = .lightContent
          case 1: statusBarStyle = .default
          default: break
        }
        
        setNeedsStatusBarAppearanceUpdate()
    }
    
    func setUpUI() {
        createLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_A_MINI),font: UIFont.lblBold().withSize(18),textColor: UIColor.textColor(),textAlignment: .center)
        descriptionLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.UPLOAD_AND_ADD_INTERACTIVE_TEXT_TO_MINI),font: UIFont.normalText().withSize(12),textColor: UIColor.textColor().withAlphaComponent(0.8),textAlignment: .center)
        browseBtn.setButtonDefaultProperty(title:LanguageTranslation.shared.getLangString(key: LanguageKey.BROWSE_VIDEO), font:UIFont.lblBold().withSize(15),textColor:UIColor.textColor(),backgroundColor:UIColor.buttonColor())
        browseBtn.layer.cornerRadius = browseBtn.frame.height/2
        browseBtn.addTarget(self, action: #selector(browseBtnAction), for: .touchUpInside)
    }
    
    func configureNavbar(_ title: String){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        
        self.navigationController?.navigationBar.backgroundColor = .clear
        let backButton = UIBarButtonItem(image: UIImage(named: "minis_close")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.closeBtnAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(title, for: .normal)
        vcTitleLabelButton.titleLabel?.font = UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    @objc func closeBtnAction() {
      if MuviTemplate.shared.activeTemplate == .Phoenix {
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.selectedIndex = 0
            tabBarController.tabBar.isHidden = false
            extendedLayoutIncludesOpaqueBars = false
        }
      } else if MuviTemplate.shared.activeTemplate == .Raiden {
        if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
            tabBarController.selectedIndex = 0
            tabBarController.tabBar.isHidden = false
            extendedLayoutIncludesOpaqueBars = false
        }
      }
    }
    
    @objc func browseBtnAction() {
        self.openDeviceVideoListingVC()
        // self.showOptionsToChoosePickerType()
    }
    
   
}

extension MinisViewController {
    /*
    func showOptionsToChoosePickerType() {
        
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        alert.addAction(alertAction(.camera))
        alert.addAction(alertAction(.photos))
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        self.present(alert, animated: true, completion: nil)

    }
    
    func alertAction(_ sourceType: SourceType) -> UIAlertAction {
        
        return UIAlertAction(title: sourceType.rawValue, style: .default, handler: { _ in
            self.checkPermissionsAndNavigate(sourceType)
        })
    }
    
    func checkPermissionsAndNavigate(_ sourceType: SourceType) {
        
        switch sourceType {
        case .camera: self.checkCameraPermission()
        case .photos: self.checkPhotosPermission()
        }
    }
    
    func checkCameraPermission() {
        
        AVCaptureDevice.requestAccess(for: AVMediaType.video) { isAuthorized in
            if isAuthorized { self.openImagePicker(for: .camera) }
            else { self.showAlertForNoPermissions(.camera) }
        }
        
    }
    
    func checkPhotosPermission() {
        
        PHPhotoLibrary.requestAuthorization({ isAuthorized in
            if isAuthorized == .authorized { self.openImagePicker(for: .photos) }
            else { self.showAlertForNoPermissions(.photos) }
        })
        
    }
    
    func openImagePicker(for sourceType: SourceType) {

        let availableSource: UIImagePickerController.SourceType
        = (sourceType == .camera)
        ? UIImagePickerController.SourceType.camera
        : UIImagePickerController.SourceType.savedPhotosAlbum
        
        if UIImagePickerController.isSourceTypeAvailable(availableSource) {
            
            DispatchQueue.main.async {
                
                switch sourceType {
                case .camera:
                    self.picker.delegate = self
                    self.picker.sourceType = UIImagePickerController.SourceType.camera
                    self.picker.mediaTypes = [kUTTypeMovie as String]
                    self.picker.showsCameraControls = true
                    self.picker.isNavigationBarHidden = false
                    self.picker.isToolbarHidden = false
                    self.picker.cameraCaptureMode = .video

                case .photos:
                    self.picker.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
                    self.picker.sourceType = UIImagePickerController.SourceType.savedPhotosAlbum
                    self.picker.mediaTypes = UIImagePickerController.availableMediaTypes(for: .savedPhotosAlbum)!
                    self.picker.mediaTypes = ["public.movie"]
                    self.picker.modalPresentationStyle = .fullScreen
                }

                self.picker.allowsEditing = true

                self.present(self.picker, animated: true, completion: nil)
            }
            
        }

    }
    
    func showAlertForNoPermissions(_ picker: SourceType) {
        
        let pickerName = (picker == .camera) ? "Camera" : "Photos"
        
        let alert = UIAlertController(title: "No \(pickerName) Access",
                                      message: "Please allow \(pickerName.lowercased()) access in phone settings",
                                      preferredStyle: UIAlertController.Style.alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: UIAlertAction.Style.cancel, handler: { _ in }))
        
        alert.addAction(UIAlertAction(title: "Open Setting", style: UIAlertAction.Style.default, handler: { _ in
            UIApplication.shared.open(NSURL(string:UIApplication.openSettingsURLString)! as URL,
                                      options: [:], completionHandler: nil)
        }))
        
        self.present(alert, animated: true, completion: nil)
    }
    */
}

//MARK: - UIImagePickerControllerDelegate
extension MinisViewController: UIImagePickerControllerDelegate & UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
       
        if let selectedVideo:URL = (info[UIImagePickerController.InfoKey.mediaURL] as? URL) {
            picker.dismiss(animated: true) {
                self.goToVideoTrimVC(selectedVideo)
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    func goToVideoTrimVC(_ selectedVideo: URL) {
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_VIDEO_TRIM_VIEW_CONTROLLER) as! MinisVideoTrimViewController
            destination.videoURL = selectedVideo
            destination.navTitle = LanguageTranslation.shared.getLangString(key: LanguageKey.NEW_MINI)
            let navCon:UINavigationController = UINavigationController(rootViewController: destination)
            navCon.modalPresentationStyle = .fullScreen
            self.present(navCon, animated: true, completion: nil)
        }
        
        /*
         DispatchQueue.main.async {
             let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
             let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_VIDEO_TRIM_VIEW_CONTROLLER) as! MinisVideoTrimViewController
             destination.hidesBottomBarWhenPushed = true
             destination.videoURL = selectedVideo
             destination.navTitle = "New Mini"
             destination.modalPresentationStyle = .fullScreen
             self.present(destination, animated: false, completion: nil)
         }
         */
    }
}

extension UINavigationController {
   open override var preferredStatusBarStyle: UIStatusBarStyle {
      return topViewController?.preferredStatusBarStyle ?? .default
   }
}

extension MinisViewController {
    
    func openDeviceVideoListingVC() {
        
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.VC.deviceVideoListing) as! DeviceVideoListingViewController
        destination.hidesBottomBarWhenPushed = true
        let navCon:UINavigationController = UINavigationController(rootViewController: destination)
        navCon.modalPresentationStyle = .fullScreen
        // self.present(navCon, animated: true, completion: nil)
        self.navigationController?.pushViewController(destination, animated: true)

    }
    
}
