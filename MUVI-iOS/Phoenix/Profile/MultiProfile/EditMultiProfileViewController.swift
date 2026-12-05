//
//  EditMultiProfileViewController.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 04/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EditMultiProfileViewController: UIViewController {
    
    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var profileNameView: UIView!
    
    @IBOutlet weak var profilePictureView: UIView!
    @IBOutlet weak var maturitySettingsView: UIView!
    
    @IBOutlet weak var editProfile: UIButton!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var deleteProfileButton: UIButton!
    
    @IBOutlet weak var profileNameLbl: UILabel!
    @IBOutlet weak var maturitySettingsLbl: UILabel!
    @IBOutlet weak var profilePictureLbl: UILabel!
    @IBOutlet weak var profileNameText: UITextField!
    @IBOutlet weak var maturitySettingsText: UILabel!
    @IBOutlet weak var profilePictureText: UILabel!
    
    var profileData: ProfileListModel?
    var showEditProfile : Bool = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    let multipleProfileViewModel = MultipleProfileViewModel()
    var selectedMaturityData = MaturityListModel()
    var selectedAvatarData = AvatarListModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setCallback()
        initialSetup()
        setupButton()
        setupLabel()
        setupTextField()
        changeStatusBarStyle()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_profileList"), object: self, userInfo: nil)
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return appD.statusBarStyle
    }
    
    func changeStatusBarStyle(){
        switch appD.themeType {
        case 0: appD.statusBarStyle = .lightContent
        case 1: appD.statusBarStyle = .default
        default: break
        }
        setNeedsStatusBarAppearanceUpdate()
    }
    
    func setCallback(){
        self.multipleProfileViewModel.showToastWithMessage = {message,success in
    //        self.saveButton.isUserInteractionEnabled = true
            self.view.makeToast(message: message,duration: 1,
                                backgroundColor: nil,
                                messageColor: UIColor.toast_message_Color())
            if success{
                if UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) == self.profileData?.enduserProfileUuid && self.selectedMaturityData.maturityRatingUuid != self.profileData?.enduserMaturityRatingUuid{
                    self.multipleProfileViewModel.getProfileTokenDetail(enduserProfileUuid: self.profileData?.enduserProfileUuid ?? "", enduserMaturityRatingUuid: self.selectedMaturityData.maturityRatingUuid ?? self.profileData?.enduserMaturityRatingUuid ?? "", enduserMaturityRatingMinAge: self.selectedMaturityData.minAge ?? self.profileData?.enduserMaturityRatingMinAge ?? 0)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                 //  self.navigationController?.popViewController(animated: false)
                    let controllers = self.navigationController?.viewControllers
                      for vc in controllers! {
                        if vc is PhoenixProfileViewController {
                          self.navigationController?.popToViewController(vc as! PhoenixProfileViewController, animated: true)
                        }
                          if vc is RaidenProfileViewController {
                            self.navigationController?.popToViewController(vc as! RaidenProfileViewController, animated: true)
                          }
                          if vc is MultiProfileViewController {
                            let multiProfileVC = vc as! MultiProfileViewController
                            multiProfileVC.isEditModeEnabled = false
                            self.navigationController?.popToViewController(multiProfileVC, animated: true)
                          }
                    }
                }
            }else{
                self.saveButton.isUserInteractionEnabled = true
            }
        }
        
        self.multipleProfileViewModel.showMaturity = {success in
            if success{
                let maturityIndex = self.multipleProfileViewModel.maturityList.firstIndex(where: {$0.maturityRatingUuid == self.profileData?.enduserMaturityRatingUuid})
                if let index = maturityIndex{
                    self.maturitySettingsText.text = self.multipleProfileViewModel.maturityList[index].maturityRatingName
                }
                
            }
        }
        
        self.multipleProfileViewModel.showAlert = { alert in
            self.present(alert, animated: true, completion: nil)
        }
        
        self.multipleProfileViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.multipleProfileViewModel.gotoHomePage = {
            success in
            if success{
                self.navigateToHomeScreen()
            }
        }
    }
    
    func activeProfileNameView(){
        self.profileNameView.layer.borderColor = UIColor.descriptionTextColor().cgColor
        self.maturitySettingsView.layer.borderColor = UIColor.appbackgroundColor().cgColor
        self.profilePictureView.layer.borderColor = UIColor.appbackgroundColor().cgColor
        
        self.profileNameView.backgroundColor = UIColor.appbackgroundColor()
        self.profilePictureView.backgroundColor = UIColor.placeHolderColor()
        self.maturitySettingsView.backgroundColor = UIColor.placeHolderColor()
    }
    
    func initialSetup(){
        self.multipleProfileViewModel.getMaturityList()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.profileNameView.layer.borderWidth = 1
        self.maturitySettingsView.layer.borderWidth = 1
        self.profilePictureView.layer.borderWidth = 1
        
        self.profileNameView.layer.cornerRadius = 10
        self.maturitySettingsView.layer.cornerRadius = 10
        self.profilePictureView.layer.cornerRadius = 10
        
        self.activeProfileNameView()
        self.maturitySettingsView.isHidden = !self.appD.isMaturityRatingEnabled
        
     //   self.headerLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: showEditProfile ? LanguageKey.EDIT_PROFILE : LanguageKey.CREATE_PROFILE),font: UIFont.lblBold().withSize(15),textColor: UIColor.textColor(),textAlignment: .center)
        self.avatarImageView.layer.masksToBounds = true
        self.avatarImageView.layer.cornerRadius = self.avatarImageView.bounds.height/2
        self.avatarImageView.kf.setImage(with: URL(string: profileData?.avatar ?? ""), placeholder: UIImage(named: "default_avatar"), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
        self.profileNameText.text = profileData?.profileName ?? ""
        self.selectedMaturityData.maturityRatingUuid = profileData?.enduserMaturityRatingUuid ?? ""
        
        let tap1 = UITapGestureRecognizer(target: self, action: #selector(didTapCard(sender:)))
        tap1.numberOfTapsRequired = 1
        profileNameView.addGestureRecognizer(tap1)
        let tap2 = UITapGestureRecognizer(target: self, action: #selector(didTapCard(sender:)))
        tap2.numberOfTapsRequired = 1
        maturitySettingsView.addGestureRecognizer(tap2)
        let tap3 = UITapGestureRecognizer(target: self, action: #selector(didTapCard(sender:)))
        tap3.numberOfTapsRequired = 1
        profilePictureView.addGestureRecognizer(tap3)
    }
    
    func setupButton(){
        editProfile.isUserInteractionEnabled = false
        editProfile.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: showEditProfile ? LanguageKey.EDIT_PROFILE : LanguageKey.CREATE_PROFILE), font:UIFont.lblBold().withSize(15),backgroundColor: .clear, isEnabled: true)
        saveButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SAVE), font:UIFont.lblBold().withSize(15),backgroundColor: .clear, isEnabled: true)
        cancelButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CANCEL), font:UIFont.lblBold().withSize(15),backgroundColor: .clear, isEnabled: true)
        deleteProfileButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.DELETE_PROFILE), font:UIFont.lblBold().withSize(14),backgroundColor: UIColor(red: 255.0/255.0, green: 80.0/255.0, blue: 80.0/255.0, alpha: 1.0), isEnabled: true)
        deleteProfileButton.imageView?.image?.withRenderingMode(.alwaysTemplate)
        deleteProfileButton.tintColor = UIColor.textColor()
        if showEditProfile{
            deleteProfileButton.isHidden = profileData?.defaultProfile ?? false || profileData?.enduserProfileUuid == UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) ? true : false
        }
        else{
            deleteProfileButton.isHidden = true
        }
    }
    
    func setupLabel(){
        self.profileNameLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.PROFILE_NAME),font: UIFont.lblNormal().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        self.maturitySettingsLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.MATURITY_SETTINGS),font: UIFont.lblBold().withSize(15),textColor: UIColor.textColor(),textAlignment: .left)
        self.maturitySettingsText.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.SET_MATURITY_RATINGS),font: UIFont.lblNormal().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        self.profilePictureLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.PROFILE_PICTURE),font: UIFont.lblBold().withSize(15),textColor: UIColor.textColor(),textAlignment: .left)
        self.profilePictureText.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.CHANGE_PROFILE_PICTURE),font: UIFont.lblNormal().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
    }
    
    func setupTextField(){
        self.profileNameText.setTextFieldDefaultProperty(font:UIFont.lblBold().withSize(15),backgroundColor: .clear, attributedPlaceholder: NSAttributedString(string:UDConstant.getLangString(language: Language.NAME_HINT), attributes: [NSAttributedString.Key.foregroundColor:( UIColor.textColor().withAlphaComponent(0.5))]))
        self.profileNameText.text = profileData?.profileName
        self.profileNameText.delegate = self
    }
    
    @objc func didTapCard(sender:UITapGestureRecognizer){
        if let subview = sender.view{
            switch subview.tag{
            case 1:
                self.profileNameText.becomeFirstResponder()
                self.profileNameView.layer.backgroundColor = UIColor.appbackgroundColor().cgColor
                self.profileNameView.layer.borderColor = UIColor.descriptionTextColor().cgColor
                self.maturitySettingsView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
                self.maturitySettingsView.layer.borderColor = UIColor.appbackgroundColor().cgColor
                self.profilePictureView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
                self.profilePictureView.layer.borderColor = UIColor.appbackgroundColor().cgColor
            case 2:
                self.view.endEditing(true)
                showMaturityListing()
                self.profileNameView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
                self.profileNameView.layer.borderColor = UIColor.appbackgroundColor().cgColor
                self.maturitySettingsView.layer.backgroundColor = UIColor.appbackgroundColor().cgColor
                self.maturitySettingsView.layer.borderColor = UIColor.descriptionTextColor().cgColor
                self.profilePictureView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
                self.profilePictureView.layer.borderColor = UIColor.appbackgroundColor().cgColor
            case 3:
                self.view.endEditing(true)
                showAvatarListingPage()
                self.profileNameView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
                self.profileNameView.layer.borderColor = UIColor.appbackgroundColor().cgColor
                self.maturitySettingsView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
                self.maturitySettingsView.layer.borderColor = UIColor.appbackgroundColor().cgColor
                self.profilePictureView.layer.backgroundColor = UIColor.appbackgroundColor().cgColor
                self.profilePictureView.layer.borderColor = UIColor.descriptionTextColor().cgColor
            default:
                print(subview.tag)
            }
        }
    }
    
    func showMaturityListing(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : MaturityRatingListViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MATURITY_RATING_LIST_VC) as! MaturityRatingListViewController
        viewController.maturityList = self.multipleProfileViewModel.maturityList
        viewController.maturityUuid = self.selectedMaturityData.maturityRatingUuid ?? self.profileData?.enduserMaturityRatingUuid ?? ""
        viewController.delegate = self
        viewController.modalPresentationStyle = .overFullScreen
        if #available(iOS 13.0, *) {
            viewController.isModalInPresentation = true
        }
        self.present(viewController, animated: false)

    }
    
    func showAvatarListingPage(){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : AvatarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AVATAR_VC) as! AvatarViewController
        viewController.avatarUuid = self.selectedAvatarData.avatarUuid ?? self.profileData?.avatarUuid ?? ""
        viewController.delegate = self
        viewController.modalPresentationStyle = .overFullScreen
        if #available(iOS 13.0, *) {
            viewController.isModalInPresentation = true
        }
        self.present(viewController, animated: false)

    }
    
    @IBAction func cancelButtonAction(_ sender: UIButton) {
        let controllers = self.navigationController?.viewControllers
        if let navController = self.navigationController, navController.viewControllers.count >= 2 {
             let viewController = navController.viewControllers[navController.viewControllers.count - 2]
            if viewController is MultiProfileViewController {
                let multiProfileVC = viewController as! MultiProfileViewController
                multiProfileVC.cancelButtonTapped = true
                self.navigationController?.popToViewController(multiProfileVC, animated: true)
            }
            if viewController is PhoenixProfileViewController {
              self.navigationController?.popToViewController(viewController as! PhoenixProfileViewController, animated: true)
            }
            if viewController is RaidenProfileViewController {
                self.navigationController?.popToViewController(viewController as! RaidenProfileViewController, animated: true)
              }
        }
    }
    
    @IBAction func saveButtonAction(_ sender: UIButton) {
        saveButton.isUserInteractionEnabled = false
        self.view.endEditing(true)
        let profileName = profileNameText.text?.trimmingCharacters(in: .whitespaces)
        if showEditProfile{
            
            self.multipleProfileViewModel.updateProfile(profileName: profileName ?? "", avatarUuid: self.selectedAvatarData.avatarUuid ?? self.profileData?.avatarUuid ?? "", enduserMaturityRatingUuid: self.selectedMaturityData.maturityRatingUuid ?? self.profileData?.enduserMaturityRatingUuid ?? "", enduserProfileUuid: self.profileData?.enduserProfileUuid ?? "",enduserMaturityRatingMinAge: self.selectedMaturityData.minAge ?? self.profileData?.enduserMaturityRatingMinAge ?? 0, profileData: profileData,selectedAvatarData: selectedAvatarData)
        }else{
            var minAge = ""
            if let age = selectedMaturityData.minAge{
                minAge = "\(age)"
            }
            self.multipleProfileViewModel.addProfile(profileName: profileName ?? "", avatarUuid: self.selectedAvatarData.avatarUuid ?? "", enduserMaturityRatingUuid: self.selectedMaturityData.maturityRatingUuid ?? "", enduserMaturityMinAge:minAge, profileData: profileData,selectedAvatarData: selectedAvatarData)
        }
    }
    
    @IBAction func deleteProfileAction(_ sender: UIButton) {
        self.multipleProfileViewModel.deleteProfile(endUserId: profileData?.enduserProfileUuid ?? "")
    }
    
    @IBAction func arrowButtonTapped(_ sender: UIButton) {
        switch sender.tag{
        case 2:
            self.view.endEditing(true)
            showMaturityListing()
            self.profileNameView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
            self.profileNameView.layer.borderColor = UIColor.appbackgroundColor().cgColor
            self.maturitySettingsView.layer.backgroundColor = UIColor.appbackgroundColor().cgColor
            self.maturitySettingsView.layer.borderColor = UIColor.descriptionTextColor().cgColor
            self.profilePictureView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
            self.profilePictureView.layer.borderColor = UIColor.appbackgroundColor().cgColor
        case 3:
            self.view.endEditing(true)
            showAvatarListingPage()
            self.profileNameView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
            self.profileNameView.layer.borderColor = UIColor.appbackgroundColor().cgColor
            self.maturitySettingsView.layer.backgroundColor = UIColor.placeHolderColor().cgColor
            self.maturitySettingsView.layer.borderColor = UIColor.appbackgroundColor().cgColor
            self.profilePictureView.layer.backgroundColor = UIColor.appbackgroundColor().cgColor
            self.profilePictureView.layer.borderColor = UIColor.descriptionTextColor().cgColor
        default:
            print(sender.tag)
        }
    }
}

extension EditMultiProfileViewController:MaturiytRatingDelegate{
    func selectedMaturity(maturiytData: MaturityListModel) {
        self.selectedMaturityData = maturiytData
        self.maturitySettingsText.text = maturiytData.maturityRatingName ?? ""
    }
}

extension EditMultiProfileViewController:AvatarViewDelegate{
    func avatarSelected(avatarData: AvatarListModel) {
        self.selectedAvatarData = avatarData
        self.avatarImageView.kf.setImage(with: URL(string: avatarData.avatarUrl ?? ""), placeholder: UIImage(named: "default_avatar"), options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
    }
}

extension EditMultiProfileViewController:UITextFieldDelegate{
    //MARK: UITextField Delegate
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool{
        textField.resignFirstResponder()
        return true;
    }
    func textFieldDidBeginEditing(_ textField: UITextField) {
        self.activeProfileNameView()
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.text = textField.text?.trimmingCharacters(in: .whitespaces)
    }
}

extension EditMultiProfileViewController{
    func navigateToHomeScreen(){
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if let templateId = UserDefaults.standard.string(forKey: "templateId"), templateId == "raiden" {
            self.goToRaidenTemplate()
        } else {
            self.goToPhoenixTemplate()
        }
    }
    
    //MARK: - Go To Raiden
    func goToRaidenTemplate(isLoggedIn:Bool = false, isPayment:Bool = false, needToOpenDownloads: Bool = false){
      let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
      let viewController : RaidenTabbarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
      viewController.isLoggedIn = isLoggedIn
      viewController.isPayment = isPayment


      //MARK: Update Tabbar item
      if UserDefaults.standard.value(forKey: "mini_status") == nil {
        viewController.viewControllers?.remove(at: 2)
      }

      else if UserDefaults.standard.value(forKey: "mini_status") != nil {
        if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
          viewController.viewControllers?.remove(at: 2)
        }
      }
      viewController.modalPresentationStyle = .fullScreen
      self.appD.topViewController()?.present(viewController, animated: false)
    }
    
    //MARK: - Go To Phoenix
    func goToPhoenixTemplate(isLoggedIn:Bool = false, isPayment:Bool = false, needToOpenDownloads: Bool = false){
      let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
      let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
      viewController.isLoggedIn = isLoggedIn
      viewController.isPayment = isPayment

      //MARK: Update Tabbar item
      if UserDefaults.standard.value(forKey: "mini_status") == nil {
          viewController.viewControllers?.remove(at: 2)
      }

      else if UserDefaults.standard.value(forKey: "mini_status") != nil {
          if UserDefaults.standard.value(forKey: "mini_status") as! String != "1" {
              viewController.viewControllers?.remove(at: 2)
          }
      }

      viewController.modalPresentationStyle = .fullScreen
        self.appD.topViewController()?.present(viewController, animated: false)
    }
}
