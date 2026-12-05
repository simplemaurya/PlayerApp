
//
//  MultiProfileVC.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 22/02/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class MultiProfileViewController: UIViewController {

    @IBOutlet weak var manageProfileBtn: UIButton!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var manageProfileLbl: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    let multipleProfileViewModel = MultipleProfileViewModel()
    var isEditModeEnabled = false
    var comingFromSettingsPage = false
    var cancelButtonTapped = false
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var profileCount = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setCallBacks()
        initialSetup()
        setupButton()
        changeStatusBarStyle()
    }
    
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    self.view.addSubview(ProgressIndicator.shared.activityIndicator)
    self.navigationController?.setNavigationBarHidden(true, animated: animated)
    self.saveButton.isHidden = true
    if isEditModeEnabled{
      self.backButton.isHidden = false
      self.manageProfileBtn.isHidden = true
      self.manageProfileLbl.isHidden = false
      self.headerLabel.isHidden = true
      
    }else{
      UserDefaults.standard.removeObject(forKey: UDKey.PROFILE_UUID)
      self.backButton.isHidden = true
      self.manageProfileBtn.isHidden = false
      self.manageProfileLbl.isHidden = true
      self.headerLabel.isHidden = false
      
    }
    if !cancelButtonTapped{
      ProgressIndicator.shared.show()
      self.multipleProfileViewModel.getProfileList()
    }else{
      ProgressIndicator.shared.hide()
    }
    
    if self.appD.resetHomeTableView {
      AudioPlayerManager.shared.pause()
      self.appD.isAudioPlaying = false
      self.appD.currentAudioPlayingId = ""
      NotificationCenter.default.post(name: NSNotification.Name(rawValue :"hide_audio_ad_player"), object: self, userInfo: nil)
    }
  }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.cancelButtonTapped = false
        NotificationCenter.default.post(name: NSNotification.Name(rawValue :"update_profileList"), object: self, userInfo: nil)
        if isMovingFromParent {
            self.updateAudioMiniViewForProfile()
        }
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
    
    func initialSetup(){
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        self.backButton.isHidden = true
        self.saveButton.isHidden = true
        self.collectionView.isHidden = true
        self.collectionView.register(UINib(nibName: Storyboard.USER_PROFILE_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.USER_PROFILE_CELL)
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.backgroundColor = UIColor.appbackgroundColor()
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.headerLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.WHO_IS_WATCHING),font: UIFont.lblBold().withSize(17),textColor: UIColor.textColor(),textAlignment: .center)
        self.manageProfileLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_PROFILES),font: UIFont.lblBold().withSize(15),textColor: UIColor.textColor(),textAlignment: .center)
      
      if Deeplink.shared.fromReferralLink{
        let keyWindow = UIApplication.shared.connectedScenes
          .compactMap { $0 as? UIWindowScene }
          .flatMap { $0.windows }
          .first { $0.isKeyWindow }
        keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.REFERRAL_LINK_CAN_BE_FOR_NEW_USER), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        Deeplink.shared.fromReferralLink = false
      }
    }
    
    func setupButton(){
        manageProfileBtn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.MANAGE_PROFILES), font:UIFont.lblBold().withSize(14), isEnabled: true)
        manageProfileBtn.tintColor = UIColor.textColor()
        saveButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.SAVE), font:UIFont.lblBold().withSize(15),backgroundColor: .clear, isEnabled: true)
        backButton.setImage(UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), for: .normal)
        backButton.tintColor = UIColor.textColor()
    }
    
    func setCallBacks(){
        self.multipleProfileViewModel.reloadCollectionview = {success in
            self.collectionView.isHidden = false
            self.collectionView.reloadData()
        }
        
        self.multipleProfileViewModel.gotoHomePage = {success in
            self.navigateToHomeScreen()
        }
        
        self.multipleProfileViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
    }

    
    @objc func editButtonAction(_ sender:UIButton){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : EditMultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_EDIT_MULTI_PROFILE_VC) as! EditMultiProfileViewController
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController {
            tabBarController.audioStickyPlayer.isHidden = true
        } else if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
            tabBarController.audioStickyPlayer.isHidden = true
        }
        if sender.tag < self.multipleProfileViewModel.profileList.count{
            viewController.showEditProfile = true
            viewController.profileData = self.multipleProfileViewModel.profileList[sender.tag]
        }else{
            viewController.showEditProfile = false
        }
        
        viewController.modalPresentationStyle = .fullScreen
        self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }

    @IBAction func saveButtonAction(_ sender: UIButton) {
    }
    
    @IBAction func backButtonAction(_ sender: UIButton) {
        if self.comingFromSettingsPage{
            self.navigationController?.popViewController(animated: false)
         //   self.dismiss(animated: false)
        }else{
            self.backButton.isHidden = true
            self.saveButton.isHidden = true
            self.manageProfileBtn.isHidden = false
            self.manageProfileLbl.isHidden = true
            self.headerLabel.isHidden = false
           // self.headerLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.WHO_IS_WATCHING),font: UIFont.lblBold().withSize(17),textColor: UIColor.textColor(),textAlignment: .center)
            self.isEditModeEnabled = false
            self.collectionView.reloadData()
        }
    }
    
    @IBAction func manageProfiles(_ sender: UIButton) {
        self.backButton.isHidden = false
        self.manageProfileBtn.isHidden = true
        self.manageProfileLbl.isHidden = false
        self.headerLabel.isHidden = true
        self.isEditModeEnabled = true
        self.collectionView.reloadData()
    }
    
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
        
        if let isChannelContentTypeEnabled = UserDefaults.standard.value(forKey: UDKey.IS_DISPLAY_EPG_DETAILS_ENABLED) as? String {
            if isChannelContentTypeEnabled != "1" {
                viewController.viewControllers?.remove(at: 1)
            }
        } else {
            viewController.viewControllers?.remove(at: 1)
        }
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false)
    }
    
    //MARK: - Go To Phoenix
    func goToPhoenixTemplate(isLoggedIn:Bool = false, isPayment:Bool = false, needToOpenDownloads: Bool = false){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
        let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
        viewController.isLoggedIn = isLoggedIn
        viewController.isPayment = isPayment
        
        if let isChannelContentTypeEnabled = UserDefaults.standard.value(forKey: UDKey.IS_DISPLAY_EPG_DETAILS_ENABLED) as? String {
            if isChannelContentTypeEnabled != "1" {
                viewController.viewControllers?.remove(at: 1)
            }
        } else {
            viewController.viewControllers?.remove(at: 1)
        }
        
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false)
    }
    
    @objc func didTapProfile(sender:UIButton){
        self.selectProfile(index: sender.tag)
    }
    
    func selectProfile(index:Int){
        if index == profileCount-1 && (Int(UDConstant.getStringFromDefaults(key: UDKey.LIMIT_PROFILE)) ?? 0) + 1 > self.multipleProfileViewModel.profileList.count{
            return
        }
        else{
            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[index].enduserProfileUuid, forKey: UDKey.PROFILE_UUID)
            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[index].avatar, forKey: UDKey.AVATAR)
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: multipleProfileViewModel.profileList[index].profileName ?? "")
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: multipleProfileViewModel.profileList[index].userEmail ?? "")
            UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: multipleProfileViewModel.profileList[index].avatar ?? "")
            self.multipleProfileViewModel.getProfileTokenDetail(enduserProfileUuid: self.multipleProfileViewModel.profileList[index].enduserProfileUuid ?? "", enduserMaturityRatingUuid: self.multipleProfileViewModel.profileList[index].enduserMaturityRatingUuid ?? "",enduserMaturityRatingMinAge:self.multipleProfileViewModel.profileList[index].enduserMaturityRatingMinAge ?? 0)
        }
    }
}

extension MultiProfileViewController:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        let additionalProfileLimit = Int(UDConstant.getStringFromDefaults(key: UDKey.LIMIT_PROFILE)) ?? 0
        let totalAllowedProfiles = additionalProfileLimit + 1

        let shouldShowAddProfile = self.multipleProfileViewModel.profileList.count < totalAllowedProfiles

        profileCount = self.multipleProfileViewModel.profileList.count + (shouldShowAddProfile ? 1 : 0)

        return profileCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.USER_PROFILE_CELL, for: indexPath) as! UserProfileCell
        cell.backgroundColor = .clear
        cell.greyView.isHidden = true
        cell.editButton.tag = indexPath.row
        cell.editButton.addTarget(self, action: #selector(self.editButtonAction), for: .touchUpInside)
        if indexPath.row < self.multipleProfileViewModel.profileList.count {
            cell.profiletList = self.multipleProfileViewModel.profileList[indexPath.row]
        }
        cell.editButton.tag = indexPath.row
        
        cell.greyView.layer.masksToBounds = true
        cell.greyView.layoutIfNeeded()
        cell.greyView.layer.cornerRadius = cell.greyView.bounds.width/2
        
        if isEditModeEnabled{
            cell.greyView.isHidden = false
            cell.profileBtn.isHidden = true
            cell.profileNameBtn.isHidden = true
            cell.editButton.isHidden = false
            cell.editButton.setImage(UIImage(named: "minis_edit")?.withRenderingMode(.alwaysTemplate), for: .normal)
            cell.editButton.tintColor = UIColor.textColor()
            cell.editButton.imageEdgeInsets = UIEdgeInsets(top: 10, left:10, bottom: 10, right: 10)
            cell.editButton.backgroundColor = .clear
            cell.profileName.textColor = UIColor.descriptionTextColor()
        }else{
            cell.greyView.isHidden = true
            cell.profileBtn.isHidden = false
            cell.profileNameBtn.isHidden = false
            cell.editButton.isHidden = true
            cell.profileName.textColor = UIColor.textColor()
        }
        
        let additionalProfileLimit = Int(UDConstant.getStringFromDefaults(key: UDKey.LIMIT_PROFILE)) ?? 0
        let totalAllowedProfiles = additionalProfileLimit + 1

        let shouldShowAddProfile = self.multipleProfileViewModel.profileList.count < totalAllowedProfiles

        if shouldShowAddProfile && indexPath.row == self.multipleProfileViewModel.profileList.count {
            cell.editButton.isHidden = false
            cell.editButton.setImage(UIImage(named: "add_icon"), for: .normal)
            cell.editButton.imageEdgeInsets = UIEdgeInsets(top: 10, left:10, bottom: 10, right: 10)
            cell.editButton.backgroundColor = UIColor.plusBGColor()
            cell.avatarImage.image = nil
            cell.profileName.text = LanguageTranslation.shared.getLangString(key: LanguageKey.ADD_PROFILE)
            cell.profileBtn.isHidden = true
            cell.profileNameBtn.isHidden = true
        }
        
        cell.contentView.frame = cell.bounds
        cell.avatarImage.layer.masksToBounds = true
        cell.avatarImage.layoutIfNeeded()
        cell.avatarImage.layer.cornerRadius = cell.avatarImage.bounds.height/2
      //  cell.avatarImage.layer.borderWidth = 2
        
        cell.editButton.layer.masksToBounds = true
        cell.editButton.layoutIfNeeded()
        cell.editButton.layer.cornerRadius = cell.editButton.bounds.height/2
        
        cell.profileBtn.tag = indexPath.row
        cell.profileBtn.addTarget(self, action: #selector(self.didTapProfile(sender:)), for: .touchUpInside)
      
        cell.profileNameBtn.tag = indexPath.row
        cell.profileNameBtn.addTarget(self, action: #selector(self.didTapProfile(sender:)), for: .touchUpInside)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        if indexPath.row == profileCount-1 && (Int(UDConstant.getStringFromDefaults(key: UDKey.LIMIT_PROFILE)) ?? 0) + 1 > self.multipleProfileViewModel.profileList.count{
//            return
//        }
//        else{
//            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[indexPath.row].enduserProfileUuid, forKey: UDKey.PROFILE_UUID)
//            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[indexPath.row].avatar, forKey: UDKey.AVATAR)
//            self.multipleProfileViewModel.getProfileTokenDetail(enduserProfileUuid: self.multipleProfileViewModel.profileList[indexPath.row].enduserProfileUuid ?? "", enduserMaturityRatingUuid: self.multipleProfileViewModel.profileList[indexPath.row].enduserMaturityRatingUuid ?? "")
//        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize
    {
        let cellWidth : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 150 : 130
        return CGSize(width: cellWidth , height: cellWidth*1.10)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 20
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 20
    }

}
