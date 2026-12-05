//
//  PhoenixMultiProfileHeaderView.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 12/03/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class PhoenixMultiProfileHeaderView: UIView {

    @IBOutlet weak var collectionView: UICollectionView!
    
    let multipleProfileViewModel = MultipleProfileViewModel()
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        initialSetup()
        setCallBacks()
    }
    
    func initialSetup(){
        self.backgroundColor = UIColor.placeHolderColor()
        self.collectionView.backgroundColor = UIColor.placeHolderColor()
        self.collectionView.register(UINib(nibName: Storyboard.USER_PROFILE_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.USER_PROFILE_CELL)
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.multipleProfileViewModel.getProfileList()
        NotificationCenter.default.addObserver(self, selector: #selector(updateProfileList), name:Notification.Name(rawValue: "update_profileList"), object: nil)
    }
    
    @objc func updateProfileList(){
        self.multipleProfileViewModel.getProfileList()
    }
    
    func setCallBacks(){
        self.multipleProfileViewModel.reloadCollectionview = {success in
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
    
    @IBAction func manageProfilesButton(_ sender: UIButton) {
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : MultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTI_PROFILE_VC) as! MultiProfileViewController
        viewController.isEditModeEnabled = true
        viewController.comingFromSettingsPage = true
        viewController.hidesBottomBarWhenPushed = true
        self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
    }
    
    @objc func editButtonAction(_ sender:UIButton){
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
        let viewController : EditMultiProfileViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_EDIT_MULTI_PROFILE_VC) as! EditMultiProfileViewController
        guard let tabBarController = self.appD.topViewController()?.tabBarController as? PhoenixTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        viewController.showEditProfile = false
        viewController.hidesBottomBarWhenPushed = true
        self.appD.topViewController()?.navigationController?.pushViewController(viewController, animated: false)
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
      viewController.modalPresentationStyle = .fullScreen
      self.appD.topViewController()?.present(viewController, animated: false)
    }
    
    //MARK: - Go To Phoenix
    func goToPhoenixTemplate(isLoggedIn:Bool = false, isPayment:Bool = false, needToOpenDownloads: Bool = false){
      let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
      let viewController : PhoenixTabbarViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
      viewController.isLoggedIn = isLoggedIn
      viewController.isPayment = isPayment
      viewController.modalPresentationStyle = .fullScreen
        self.appD.topViewController()?.present(viewController, animated: false)
    }
    
    func stopCurrentPlayer(){
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.appD.topViewController()?.tabBarController as? PhoenixTabbarViewController else{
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
    
    @objc func didTapProfile(sender:UIButton){
        self.selectProfile(index: sender.tag)
    }
    
    func selectProfile(index:Int){
        if UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) != self.multipleProfileViewModel.profileList[index].enduserProfileUuid{
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.DISCONNECT_CHROMECAST_TO_SWITCH), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            if self.appD.airplayConnected == true {
                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.DISCONNECT_AIRPLAY_TO_SWITCH), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            self.stopCurrentPlayer()
            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[index].enduserProfileUuid, forKey: UDKey.PROFILE_UUID)
            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[index].avatar, forKey: UDKey.AVATAR)
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: multipleProfileViewModel.profileList[index].profileName ?? "")
            UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: multipleProfileViewModel.profileList[index].userEmail ?? "")
            UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: multipleProfileViewModel.profileList[index].avatar ?? "")
            self.multipleProfileViewModel.getProfileTokenDetail(enduserProfileUuid: self.multipleProfileViewModel.profileList[index].enduserProfileUuid ?? "", enduserMaturityRatingUuid: self.multipleProfileViewModel.profileList[index].enduserMaturityRatingUuid ?? "", enduserMaturityRatingMinAge: self.multipleProfileViewModel.profileList[index].enduserMaturityRatingMinAge ?? 0)
        }
    }
}

extension PhoenixMultiProfileHeaderView:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        var rowCount = 0
        let additionalProfileLimit = Int(UDConstant.getStringFromDefaults(key: UDKey.LIMIT_PROFILE)) ?? 0
        let totalAllowedProfiles = additionalProfileLimit + 1
        let shouldShowAddProfile = self.multipleProfileViewModel.profileList.count < totalAllowedProfiles
        rowCount = self.multipleProfileViewModel.profileList.count + (shouldShowAddProfile ? 1 : 0)
        return rowCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.USER_PROFILE_CELL, for: indexPath) as! UserProfileCell
        cell.backgroundColor = .clear
        
        if indexPath.row < self.multipleProfileViewModel.profileList.count {
            cell.profiletList = self.multipleProfileViewModel.profileList[indexPath.row]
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
        }else{
            cell.profileBtn.isHidden = false
            cell.profileNameBtn.isHidden = false
            cell.editButton.isHidden = true
        }
        cell.editButton.addTarget(self, action: #selector(self.editButtonAction), for: .touchUpInside)
        cell.contentView.frame = cell.bounds
        cell.avatarImage.layer.masksToBounds = true
        cell.avatarImage.layoutIfNeeded()
        cell.avatarImage.layer.cornerRadius = cell.avatarImage.bounds.height/2
        cell.avatarImage.layer.borderWidth = 2
        cell.avatarImage.layer.borderColor = UIColor.textColor().cgColor
        
        cell.editButton.layer.masksToBounds = true
        cell.editButton.layoutIfNeeded()
        cell.editButton.layer.cornerRadius = cell.editButton.bounds.height/2
        
        cell.greyView.layer.masksToBounds = true
        cell.greyView.layoutIfNeeded()
        cell.greyView.layer.cornerRadius = cell.greyView.bounds.width/2
        
        if self.multipleProfileViewModel.profileList.count > 0 && indexPath.row != self.multipleProfileViewModel.profileList.count{
            if UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) == self.multipleProfileViewModel.profileList[indexPath.row].enduserProfileUuid{
                cell.avatarImage.layer.borderColor = UIColor.textColor().cgColor
                cell.checkBtn.isHidden = false
                cell.greyView.isHidden = true
                cell.profileName.textColor = UIColor.textColor()
            }else{
                cell.avatarImage.layer.borderColor = UIColor.clear.cgColor
                cell.checkBtn.isHidden = true
                cell.greyView.isHidden = false
                cell.profileName.textColor = UIColor.descriptionTextColor()
            }
           }
          else{
              cell.avatarImage.layer.borderColor = UIColor.clear.cgColor
              cell.checkBtn.isHidden = true
              cell.greyView.isHidden = false
              cell.profileName.textColor = UIColor.descriptionTextColor()
            }
        
          cell.profileBtn.tag = indexPath.row
          cell.profileBtn.addTarget(self, action: #selector(self.didTapProfile(sender:)), for: .touchUpInside)
        
          cell.profileNameBtn.tag = indexPath.row
          cell.profileNameBtn.addTarget(self, action: #selector(self.didTapProfile(sender:)), for: .touchUpInside)
 
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        if UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) != self.multipleProfileViewModel.profileList[indexPath.row].enduserProfileUuid{
//            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
//                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.DISCONNECT_CHROMECAST_BEFORE_SWITCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                return
//            }
//            
//            if self.appD.airplayConnected == true {
//                UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.DISCONNECT_CHROMECAST_BEFORE_SWITCHING), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
//                return
//            }
//            self.stopCurrentPlayer()
//            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[indexPath.row].enduserProfileUuid, forKey: UDKey.PROFILE_UUID)
//            UserDefaults.standard.set(self.multipleProfileViewModel.profileList[indexPath.row].avatar, forKey: UDKey.AVATAR)
//            self.multipleProfileViewModel.getProfileTokenDetail(enduserProfileUuid: self.multipleProfileViewModel.profileList[indexPath.row].enduserProfileUuid ?? "", enduserMaturityRatingUuid: self.multipleProfileViewModel.profileList[indexPath.row].enduserMaturityRatingUuid ?? "")
   //     }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize
    {
            let cellWidth : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 120 : 100
            return CGSize(width: cellWidth, height: cellWidth * 1.15)

    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
}
