//
//  PhoenixAmbienceSoundViewController.swift
//  MUVI-iOS
//
//  Created by Piyush  Naranje on 15/05/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

enum AmbienceMenuOpenedFrom {
    case detailPage
    case userProfile
    
}

class PhoenixAmbienceSoundViewController: UIViewController {
    
    @IBOutlet weak var backgroundView: UIView!
    
    @IBOutlet weak var soundControlView: UIView!
    
    @IBOutlet weak var soundsCollectionView: UICollectionView!
    
    @IBOutlet weak var lblAmbienceTitle: UILabel!
    
    @IBOutlet weak var volumeSlider: UISlider!
    
    @IBOutlet weak var btnVolumeLow: UIButton!
    
    @IBOutlet weak var btnVolumeHigh: UIButton!
    
    @IBOutlet weak var soundControllHeightConstraint: NSLayoutConstraint!
    
    var reloadButton = UIBarButtonItem()
    
    var defaultSelectionUid : String = ""
    
    var controller = Muvi6ApiController()
    
    var viewModel = AmbienceSoundViewModel()
    
    var ambienceMenuFrom : AmbienceMenuOpenedFrom = .detailPage
    
    var noDefaultValue : Bool = false
    
    var selectedIndex = -1
    let appD = UIApplication.shared.delegate as! AppDelegate
    var cellPlayingInx = -1
    var indexZerSelected : Bool = false
    
   
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupUI()
        configureNavBar()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if self.viewModel.ambienceSoundList.count == 0{
            view.addSubview(ProgressIndicator.shared.activityIndicator)
            ProgressIndicator.shared.show()
        }
        
       
          guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
              return
          }
        if tabBarController.audioStickyPlayer.isHidden == false{
            tabBarController.audioStickyPlayer.isHidden = true
        }
        self.appD.isChillingAudioPlayingBefore = AudioPlayerManager.shared.isPlaying()
        
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        ProgressIndicator.shared.hide()
        
        if self.appD.ambienceSoundIsPlaying && self.appD.isChillingAudioPlayingBefore{
            self.appD.ambiencePlayer1.play()
            AudioPlayerManager.shared.play()
            
            if self.appD.defaultAmbienceSelectedFileurl != ""{
                self.appD.ambiencePlayer1.playForChillingAmbience(urlString: self.appD.defaultAmbienceSelectedFileurl)
            
                if defaults.float(forKey: "ambience_volume_value") != nil{
                    self.appD.ambiencePlayer1.player?.volume = defaults.float(forKey: "ambience_volume_value")
                }
                
                self.appD.ambienceSoundIsPlaying = true
            }
            
        }
        if self.appD.ambiencePlayer2.isPlaying(){
            
            self.appD.ambiencePlayer2.pause()
            self.appD.ambiencePlayer2.stop()
            
        }
        
        if self.indexZerSelected {
            if self.appD.ambienceSoundIsPlaying{
                self.appD.ambiencePlayer1.pause()
                self.appD.ambiencePlayer1.stop()
            }
        }
        
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
            return
        }
      if tabBarController.audioStickyPlayer.isHidden == true{
          tabBarController.audioStickyPlayer.isHidden = false
      }
    }
    
    
    @IBAction func volumeSliderAction(_ sender: UISlider) {
        
        if self.appD.ambiencePlayer2.isPlaying(){
            self.appD.ambiencePlayer2.player?.volume = sender.value
        }
        
        if self.appD.ambiencePlayer1.isPlaying() && self.appD.ambienceSoundIsPlaying{
            self.appD.ambiencePlayer1.player?.volume = sender.value
        }
        defaults.set("\(sender.value)", forKey: "ambience_volume_value")
    }
    
    func configureNavBar(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        
        vcTitleLabelButton.setTitle("Ambience", for: .normal)
        
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
        self.reloadButton = UIBarButtonItem(image: UIImage(named: "img_reload")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.reloadData))
        reloadButton.tintColor = UIColor.textColor()
        self.navigationItem.rightBarButtonItem = reloadButton
        
        view.addSubview(ProgressIndicator.shared.activityIndicator)
        ProgressIndicator.shared.show()
        
        viewModel.getSoundListing(isReloading: false)
        
        
        
        
        
        self.viewModel.reloadCollectionview = { sucess in
            
            if sucess{
                ProgressIndicator.shared.hide()
                if self.appD.tempAmbienceSelectedIndexUUid == "" && self.viewModel.ambienceSoundList.count != 0 {
                    self.appD.tempAmbienceSelectedIndexUUid = self.viewModel.ambienceSoundList.first?.contentUuid ?? ""
                    if self.noDefaultValue{
                        self.updateUserAmbienceTrack(SoundFileUUID: self.viewModel.ambienceSoundList.first?.contentUuid ?? "")
                        
                        ApiGateway.shared.getVideoMediaDetails(self.viewModel.ambienceSoundList.first?.contentUuid ?? "") { (output, error) in
                            if let output = output {
                                self.appD.defaultAmbienceSelectedFileurl = output.data?.mediaDetails?.audioDetails?.fileUrl ?? ""
                            }
                        }
                        
                    }
                }
                DispatchQueue.main.async {
                    self.soundsCollectionView.reloadData()
                }
            }else{
                print("error")
            }
            
        }
        
        self.viewModel.reloadCollectionviewWithoutSave = { success in
            
            if success{
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    self.reloadButton.isEnabled = true
                    self.soundsCollectionView.reloadData()
                }
            }
        }
        
    }
    
    @objc func reloadData(){
        
        self.reloadButton.isEnabled = false
        self.viewModel.ambienceSoundList.removeAll()
        self.viewModel.getSoundListing(isReloading: true)
        
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    func setupUI(){
        
        self.callForProfileContent()
        
//        if self.ambienceMenuFrom == .userProfile{
//            DispatchQueue.main.async {
//                self.soundControllHeightConstraint.constant = 0
//            }
//        }
        
        self.soundsCollectionView.backgroundColor = UIColor.appbackgroundColor()
        self.soundControlView.backgroundColor = UIColor.buttonColor()
        
        self.soundsCollectionView.delegate = self
        self.soundsCollectionView.dataSource = self
        
        
        if defaults.float(forKey: "ambience_volume_value") != nil{
            self.volumeSlider.value = defaults.float(forKey: "ambience_volume_value")
        }
        
        if (defaults.string(forKey: "isAbienceOpenedFirst") ?? "") == ""{
            print("22")
            defaults.set("\(1.00)", forKey: "ambience_volume_value")
            self.volumeSlider.value = 1.0
            defaults.setValue("yes", forKey: "isAbienceOpenedFirst")
        }
        
        
    }
    
    func callForProfileContent(){
            let defaults = UserDefaults.standard
            
            let registeredemail = defaults.string(forKey: "registeredemail")
            
            let id = defaults.string(forKey: "id")
            
            ApiGateway.shared.getUserDetails { (output, error) in
                if let output = output {
//                    print("success :: \(output.data?.getUserDetails)")
                    let myBoard = output.data?.getUserDetails as! [UserDetails]
                    
                    if myBoard[0].customFields != ""{
                        let jsonString = myBoard[0].customFields ?? ""
                        
                        if let jsonData = jsonString.data(using: .utf8) {
                            do {
                                // Step 2: Deserialize JSON data into a dictionary
                                if let jsonDictionary = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                                    // Step 3: Access the default_ambience value
                                    if let defaultAmbience = jsonDictionary["default_ambience"] as? [String] {
                                        print("default_ambience value: \(defaultAmbience)")
                                        if defaultAmbience.count != 0{
                                            self.defaultSelectionUid = defaultAmbience.first ?? ""
                                        }
                                        
                                    } else {
                                        self.noDefaultValue = true
                                        print("default_ambience key not found or not a string")
                                    }
                                } else {
                                    print("Failed to cast JSON object as dictionary")
                                }
                            } catch {
                                print("Error deserializing JSON: \(error.localizedDescription)")
                            }
                        } else {
                            print("Failed to convert JSON string to Data")
                        }
                        
                        
                    }
                    
                } else {
                    
                }
            }
        }
    
    func switchTrackIfAlreadyAmbiencePlaying(row : Int){
        self.appD.isChiilingAmbienceChangedWhenPaused = true
        if self.appD.defaultAmbienceSelectedFileurl != "" {
            
            if AudioPlayerManager.shared.isPlaying() == false {
                return
            }
            
            if self.appD.ambienceSoundIsPlaying && !self.appD.ambiencePlayer2.isPlaying(){
                
                if self.appD.ambiencePlayer1.isPlaying(){
                    self.appD.ambiencePlayer1.pause()
                    self.appD.ambiencePlayer1.stop()
                }
                self.appD.ambiencePlayer1.playForChillingAmbience(urlString: self.appD.defaultAmbienceSelectedFileurl)
                if defaults.float(forKey: "ambience_volume_value") != nil{
                    
                    self.appD.ambiencePlayer1.player?.volume = defaults.float(forKey: "ambience_volume_value")
                }
                self.appD.ambienceSoundIsPlaying = true
                
            }
        }else{
            if self.appD.ambiencePlayer1.isPlaying(){
                self.appD.ambiencePlayer1.pause()
                self.appD.ambiencePlayer1.stop()
            }
        }
    }
    
    
    //    MARK: update track
    
    func getAccessTokenFromDefaults()->String{
        return UserDefaults.standard.string(forKey:"jwtToken") ?? ""
    }
    
    
    func updateUserAmbienceTrack( SoundFileUUID: String){
        let customfieldData = [
            "default_ambience": [SoundFileUUID]
        ]
        
        self.controller.updateAmbienceSoundTrackDataTask(userName: "testfree", companyName: "Muvi", custom_fields: customfieldData, token: getAccessTokenFromDefaults()) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):

                    self.view.makeToast(message: output.message ?? "", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    
                case.failure(let error):

                    self.view.makeToast(message: error.localizedDescription, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                
                    break
                }
            }
        }
    }
}

extension PhoenixAmbienceSoundViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.ambienceSoundList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PhoenixEmbienceSoundCell", for: indexPath) as! PhoenixEmbienceSoundCell
        cell.bgView.layer.borderWidth = 2
    
        if let myCurrentSound = self.viewModel.ambienceSoundList[indexPath.item] as ContentList? {
            if indexPath.row == 0{
                cell.firstIndex = true
            }else{
                cell.firstIndex = false
            }
            cell.objSoundScape = myCurrentSound
            
            if self.ambienceMenuFrom == .detailPage{
                if self.appD.tempAmbienceSelectedIndex != 9999{
                    
                    if self.appD.tempAmbienceSelectedIndex == indexPath.item{
                        cell.img_selected.isHidden =  false
                        cell.bgView.layer.borderColor = UIColor.buttonColor().cgColor
                    }else{
                        cell.img_selected.isHidden = true
                        cell.bgView.layer.borderColor = UIColor.gray.cgColor
                    }
                    
                }else if indexPath.row == 0{
                    
                    if "nonambience" == self.defaultSelectionUid{
                        cell.img_selected.isHidden =  false
                        cell.bgView.layer.borderColor = UIColor.buttonColor().cgColor
                    }else{
                        cell.img_selected.isHidden = true
                        cell.bgView.layer.borderColor = UIColor.gray.cgColor
                    }
    
                }else{
                    if myCurrentSound.contentUuid ?? "" == self.defaultSelectionUid{
                        cell.img_selected.isHidden =  false
                        cell.bgView.layer.borderColor = UIColor.buttonColor().cgColor
                    }else{
                        cell.img_selected.isHidden = true
                        cell.bgView.layer.borderColor = UIColor.gray.cgColor
                    }
                    if defaultSelectionUid == ""{
                        if myCurrentSound.contentUuid ?? "" == self.appD.tempAmbienceSelectedIndexUUid{
                            cell.img_selected.isHidden =  false
                            cell.bgView.layer.borderColor = UIColor.buttonColor().cgColor
                        }else{
                            cell.img_selected.isHidden = true
                            cell.bgView.layer.borderColor = UIColor.gray.cgColor
                        }
                    }
                }
            }else{
                
                 if indexPath.row == 0{
                    if "nonambience" == self.defaultSelectionUid{
                        cell.img_selected.isHidden =  false
                        cell.bgView.layer.borderColor = UIColor.buttonColor().cgColor
                    }else{
                        cell.img_selected.isHidden = true
                        cell.bgView.layer.borderColor = UIColor.gray.cgColor
                    }

                }else{
                    if myCurrentSound.contentUuid ?? "" == self.defaultSelectionUid{
                        cell.img_selected.isHidden =  false
                        cell.bgView.layer.borderColor = UIColor.buttonColor().cgColor
                    }else{
                        cell.img_selected.isHidden = true
                        cell.bgView.layer.borderColor = UIColor.gray.cgColor
                    }
                    if defaultSelectionUid == ""{
                        if myCurrentSound.contentUuid ?? "" == self.appD.tempAmbienceSelectedIndexUUid{
                            cell.img_selected.isHidden =  false
                            cell.bgView.layer.borderColor = UIColor.buttonColor().cgColor
                        }else{
                            cell.img_selected.isHidden = true
                            cell.bgView.layer.borderColor = UIColor.gray.cgColor
                        }
                    }
                }
            }
            
            cell.playCallBack = {
                self.playAction(indexPath.item)
                if self.cellPlayingInx == indexPath.item{
                    self.cellPlayingInx = -1
                }
                else{
                    self.cellPlayingInx = indexPath.item
                }
                self.soundsCollectionView.reloadData()
                
            }
            if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
                if self.cellPlayingInx == indexPath.row{
                    cell.btnPlay.setImage(UIImage(named: "btn_pause_img"), for: .normal)
                    
                }else{
                    cell.btnPlay.setImage(UIImage(named: "btn_play_img"), for: .normal)
                }
            }
            
        }
        
        if indexPath.row == 0{
            cell.btnPlay.isHidden = true
        }else{
            cell.btnPlay.isHidden = false
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if self.ambienceMenuFrom == .detailPage{
            if self.appD.tempAmbienceSelectedIndex == indexPath.row{
                return
            }
        }else{
            if indexPath.row == 0{
                if self.defaultSelectionUid == "nonambience"{
                    return
                }
            }
            if self.defaultSelectionUid == self.viewModel.ambienceSoundList[indexPath.row].contentUuid ?? "" && indexPath.row != 0{
                return
            }
        }
        
    
        
        ApiGateway.shared.getVideoMediaDetails(self.viewModel.ambienceSoundList[indexPath.row].contentUuid ?? "") { (output, error) in
            if let output = output {
                
                if self.ambienceMenuFrom == .userProfile{
                    
                    if indexPath.row == 0{
                        
                        defaults.set("", forKey: "selected_ambience_track")
                        self.appD.defaultAmbienceSelectedFileurl = ""
                        self.updateUserAmbienceTrack(SoundFileUUID: "nonambience")
                        self.defaultSelectionUid = "nonambience"
                        self.appD.tempAmbienceSelectedIndex = 9999
                        self.indexZerSelected = true
                    }else{
                        self.indexZerSelected = false
                        defaults.set(output.data?.mediaDetails?.audioDetails?.fileUrl ?? "", forKey: "selected_ambience_track")
                        self.appD.defaultAmbienceSelectedFileurl = output.data?.mediaDetails?.audioDetails?.fileUrl ?? ""
                        self.updateUserAmbienceTrack(SoundFileUUID: self.viewModel.ambienceSoundList[indexPath.row].contentUuid ?? "")
                        self.defaultSelectionUid = self.viewModel.ambienceSoundList[indexPath.row].contentUuid ?? ""
                        self.appD.tempAmbienceSelectedIndex = 9999
                    }

                }else{
                    
                    if indexPath.row == 0{
                        self.appD.defaultAmbienceSelectedFileurl = ""
                        self.indexZerSelected = true
                    }else{
                        self.indexZerSelected = false
                        self.appD.defaultAmbienceSelectedFileurl = output.data?.mediaDetails?.audioDetails?.fileUrl ?? ""
                    }
                
                    self.appD.tempAmbienceSelectedIndex = indexPath.item
                }
                self.switchTrackIfAlreadyAmbiencePlaying(row: indexPath.row)
                
                self.soundsCollectionView.reloadData()
                defaults.set("\(self.volumeSlider.value)", forKey: "ambience_volume_value")
            }
        }
        
       
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
        let cellWidth : CGFloat = (self.view.frame.width - CGFloat((20 + (numberOfItemInRow - 1)*20))) / numberOfItemInRow
        return CGSize(width: cellWidth , height: cellWidth * 1.5) //1.900
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func playAction(_ index : Int) {
        
        if (defaults.string(forKey: "Keylogin") != nil) || (defaults.string(forKey: "UserIdForGuest") != nil){
            if self.appD.ambiencePlayer2.isPlaying() && self.cellPlayingInx == index {
                self.appD.ambiencePlayer2.pause()
                self.appD.ambiencePlayer2.stop()
                
                if self.appD.ambienceSoundIsPlaying && self.appD.isChillingAudioPlayingBefore{
                    self.appD.ambiencePlayer1.play()
                    AudioPlayerManager.shared.play()
                }
                
                
            } else {
                
                if self.appD.ambiencePlayer2.isPlaying() == true  {
                    self.appD.ambiencePlayer2.stop()
                }
                
                ApiGateway.shared.getVideoMediaDetails(self.viewModel.ambienceSoundList[index].contentUuid ?? "") { (output, error) in
                    if let output = output {
                        
                        self.appD.ambiencePlayer2.play(url:URL(string:output.data?.mediaDetails?.audioDetails?.fileUrl ?? ""))
                        
                        if self.appD.ambienceSoundIsPlaying{
                            self.appD.ambiencePlayer1.pause()
                            AudioPlayerManager.shared.pause()
                        }
                        
                        if defaults.float(forKey: "ambience_volume_value") != nil{
                            
                            self.appD.ambiencePlayer2.player?.volume = defaults.float(forKey: "ambience_volume_value")
                        }
                    }
                }
            }
            return
        } else {
            let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
            let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
            viewController.mainTabbar = self.tabBarController
            viewController.modalTransitionStyle = .coverVertical
            viewController.modalPresentationStyle = .fullScreen
            self.present(viewController, animated: false, completion: nil)
        }
    }
    
    
    
    
}
