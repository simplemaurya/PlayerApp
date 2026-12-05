//
//  DeviceVideoListingViewController.swift
//  MUVI-iOS
//
//  Created by Dheeraj Kumar Mani on 07/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Photos

class DeviceVideoListingViewController: UIViewController {

    var selectedCollection: PHAssetCollection?

    let appD = UIApplication.shared.delegate as! AppDelegate
    
    private var numbeOfItemsInRow: CGFloat = 3

    @IBOutlet weak var videoListingcollectionView: UICollectionView!
    
    var videoPicker = UIImagePickerController()

    let viewModel = VideoListingViewModel()
    
    var isEditingVideo: Bool = false
    
    var updateAfterEditVideo: ((URL) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        
        guard UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil else { return }
        self.isPhotosAuthorized()
    }
    
    func isPhotosAuthorized() {
        
        PHPhotoLibrary.requestAuthorization({ isAuthorized in
            if isAuthorized == .authorized { self.fetchData() } else {
                let noPermissionAlert = MuviMedia.shared.showAlertForNoPermissions(.photos, with: self.closeBtnAction)
                DispatchQueue.main.async {
                    self.present(noPermissionAlert, animated: true)
                }
            }
        })
        
    }
    
    func initialSetup() {
        
        self.configureNavbar("Create a Mini")

        // Do any additional setup after loading the view.
        videoListingcollectionView.delegate = self
        videoListingcollectionView.dataSource = self

        videoListingcollectionView.backgroundColor = .appbackgroundColor()
        view.backgroundColor = .appbackgroundColor()
        
        self.viewModel.didFetchedData = { didFetchedData, errorMessage in
            guard didFetchedData == true else {
                return
            }
            self.videoListingcollectionView.reloadData()
        }
      if MuviTemplate.shared.activeTemplate == .Raiden {
        self.stopCurrentPlayerRaiden()
      } else {
        self.stopCurrentPlayerPhoenix()
      }
    }

  func stopCurrentPlayerPhoenix(){
      PhoenixPlayerViewController.shared.pausePlayer()
      RaidenPlayerViewController.shared.pausePlayer()
      AudioPlayerManager.shared.pause()
      NonDRMOfflineViewController.shared.pausePlayer()
      PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
      RaidenOfflineExpressPlayViewController.shared.avPlayer?.pause()
      guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
          return
      }
      tabBarController.audioStickyPlayer.isHidden = true
      if self.appD.pictureInPictureController != nil {
          if self.appD.pictureInPictureController.isPictureInPictureActive {
              self.appD.stopPIP = true
              self.appD.pipFromBackground = false
              self.appD.pictureInPictureController.stopPictureInPicture()
          }
      }
  }



  func stopCurrentPlayerRaiden(){
      PhoenixPlayerViewController.shared.pausePlayer()
      RaidenPlayerViewController.shared.pausePlayer()
      AudioPlayerManager.shared.pause()
      NonDRMOfflineViewController.shared.pausePlayer()
      PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
      RaidenOfflineExpressPlayViewController.shared.avPlayer?.pause()
      guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
          return
      }
      tabBarController.audioStickyPlayer.isHidden = true
      if self.appD.pictureInPictureController != nil {
          if self.appD.pictureInPictureController.isPictureInPictureActive {
              self.appD.stopPIP = true
              self.appD.pipFromBackground = false
              self.appD.pictureInPictureController.stopPictureInPicture()
          }
      }
  }
    
    func fetchData() {
        self.viewModel.checkAutorizationAndFetchPhotos()
    }
    
    @objc func closeBtnAction() {
      if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
          self.navigationController?.popViewController(animated: true)
          //Show cast mini view
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState == .playing ||
             GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState == .paused {
              tabBarController.castView.isHidden = false
          }
          
          extendedLayoutIncludesOpaqueBars = false
      } else if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
          self.navigationController?.popViewController(animated: true)
          //Show cast mini view
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState == .playing ||
             GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState == .paused {
              tabBarController.castView.isHidden = false
          }
          
          extendedLayoutIncludesOpaqueBars = false
      } else {
          self.dismissViewController()
      }
    }
    
    @objc func backButtonAction() {
        self.navigationController?.popViewController(animated: true)
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

extension DeviceVideoListingViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if self.viewModel.videos != nil {
            return self.viewModel.videos.count + 1
        }
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        if indexPath.item == 0 {
            
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: MinisStoryBoard.Cell.cameraInVideoListing,
                for: indexPath) as? DeviceVideoListingCell
            return cell ?? UICollectionViewCell()
        }
        
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MinisStoryBoard.Cell.deviceVideoListing,
            for: indexPath) as? DeviceVideoListingCell
        
        let currentVideo = self.viewModel.videos.object(at: indexPath.item - 1)
        
        cell?.videoDurationLabel.superview?.layer.cornerRadius = 4.0
        cell?.videoDurationLabel.superview?.layer.masksToBounds = true
        cell?.showVideoDuration(currentVideo)
        cell?.setImage(currentVideo)
        cell?.backgroundColor = UIColor.cyan
        return cell ?? UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        
        guard indexPath.item != 0 else {
            
            self.openCameraForRecording()
            return
        }
        let currentVideo = self.viewModel.videos.object(at: indexPath.item - 1)

        if isEditingVideo {
            
            currentVideo.getURL { responseURL in
                if let responseURL {
                    self.updateAfterEditVideo?(responseURL)
                }
            }
            
        } else if let viewController = Navigation.shared.minisVideoTrimmingVC() as MinisVideoTrimViewController? {
            currentVideo.getURL { responseURL in
                viewController.videoURL = responseURL
                DispatchQueue.main.async {
                    self.navigationController?.pushViewController(viewController, animated: true)
                }
            }
        }
        
    }
    
    
}

// MARK: - UICollectionViewDelegateFlowLayout

extension DeviceVideoListingViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (UIScreen.main.bounds.width - CGFloat(numbeOfItemsInRow - 1)*1.5) / numbeOfItemsInRow
        return CGSize(width: width, height: width * 1.423)
    }

}

extension DeviceVideoListingViewController: UIImagePickerControllerDelegate,
                                                UINavigationControllerDelegate { // Camera Stuffs
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
       
        if let selectedVideo:URL = (info[UIImagePickerController.InfoKey.mediaURL] as? URL) {
            
            if isEditingVideo {
                
                picker.dismiss(animated: true) {
                    self.updateAfterEditVideo?(selectedVideo)
                }
                
            } else if let videoTrimmingVC = Navigation.shared.minisVideoTrimmingVC() as MinisVideoTrimViewController? {
                videoTrimmingVC.videoURL = selectedVideo
                
                picker.dismiss(animated: true) {
                    
                    PHPhotoLibrary.shared().performChanges({
                        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: selectedVideo)
                    }) { saved, error in
                        if saved {
                            print("Your video was successfully saved")
                        }
                    }
                    
                    self.navigationController?.pushViewController(videoTrimmingVC, animated: true)
                }
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    func openCameraForRecording() {
        
        AVCaptureDevice.requestAccess(for: AVMediaType.video) { isAuthorized in
            if isAuthorized, let picker = MuviMedia.shared.openImagePicker(for: .camera) {
                self.videoPicker = picker
                DispatchQueue.main.async {
                    self.videoPicker.delegate = self
                    self.present(self.videoPicker, animated: true, completion: nil)
                }

            } else {
                let alert = MuviMedia.shared.showAlertForNoPermissions(.camera, with: {})
                DispatchQueue.main.async {
                    self.present(alert, animated: true, completion: nil)
                }
            }
        }
        
    }
    
}

extension DeviceVideoListingViewController {
    
    func configureNavbar(_ title: String){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.appbackgroundColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.appbackgroundColor()
        }
        
        self.navigationController?.navigationBar.backgroundColor = .clear
        let backButton = UIBarButtonItem(image: UIImage(named: "minis_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.closeBtnAction))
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
    
}
