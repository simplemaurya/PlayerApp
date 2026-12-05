//
//  MinisUploadSuccessViewController.swift
//  Sapphire
//
//  Created by Anshuman Das on 12/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class MinisUploadSuccessViewController: UIViewController {

    @IBOutlet var successTxt: UILabel!
    @IBOutlet var successImg: UIImageView!
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var videourl:URL?
    var minimetadata:miniMetaDataStruct?
    var videoNotEdited:Bool? = true
    var isEdit:Bool?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
        self.changeStatusBarStyle()
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.overrideUserInterfaceStyle = .dark
        } else {
            // Fallback on earlier versions
        }
        
        self.successTxt.isHidden = false
        self.successImg.isHidden = false
        
        //Dismiss VC after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1.0) {
            self.moveToMiniPage()
            self.successTxt.isHidden = true
            self.successImg.isHidden = true
        }
    }
   
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.dismissViewController()
    }
    
    func moveToMiniPage() {
        DispatchQueue.main.async {
            let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MY_UPLOADS_VIEW_CONTROLLER) as! MyUploadsViewController
            destination.uploading_VideoUrl = self.videourl
            destination.uploading_miniMetadata = self.minimetadata
            destination.from_metadatascreen = true
            destination.videoNotEdited = self.videoNotEdited
            destination.editTapped = self.isEdit
            let navCon:UINavigationController = UINavigationController(rootViewController: destination)
            navCon.modalPresentationStyle = .overFullScreen
            self.present(navCon, animated: true, completion: nil)
        }
    }
    
    func setUpUI() {
        self.view.backgroundColor = .appbackgroundColor()
        self.successTxt.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.UPLOAD_SUCCESSFUL),font: UIFont.lblBold().withSize(17),textColor: UIColor.textColor(),textAlignment: .center)
        self.successImg.tintColor = UIColor.buttonColor()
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
}
