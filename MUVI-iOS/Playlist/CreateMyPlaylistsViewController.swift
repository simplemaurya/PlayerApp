//
//  CreateMyPlaylistsViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Foundation

class CreateMyPlaylistsViewController: UIViewController, SelectContentType {
   
    @IBOutlet weak var playlistNameView: UIView!
    @IBOutlet weak var createPlaylistHeadingLabel: UILabel!
    @IBOutlet weak var playlistNameTextField: UITextField!
    @IBOutlet weak var playlistTypeView: UIView!
    @IBOutlet weak var playlistTypeImageView: UIImageView!
    @IBOutlet weak var playlistTypeTextLabel: UILabel!
    @IBOutlet weak var playlistDropDownImageView: UIImageView!
    @IBOutlet weak var playlistDropDownButton: UIButton!
    @IBOutlet weak var playlistCreateButton: UIButton!
    
    //View Model
    let playlistViewModel = MyPlaylistListsViewModel()
    
    
    //It is used for no internet connection
    var noInternetView : PhoenixNoInternetView!
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var selectedPlaylistType: Int = 0 // 2 - Audio and 1 - Video
    var playlistItems: [String] = [String]()
    var navigationTitleText: String = LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_PLAYLIST)

    
    //Handle the Edit Playlists
    var isEditPlaylist: Bool = false
    var playlistName: String = ""
    var playlistId: String = ""
    var isComingFromChoosePlaylistPage: Bool = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        self.changeStatusBarStyle()
        self.setupCallBack()
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        self.updateTabbarStickyPlayerView()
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
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        if UIDevice.current.userInterfaceIdiom == .pad{
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        else{
            UIDevice.current.setValue(UIInterfaceOrientationMask.portrait.rawValue, forKey: "orientation")
            UIDevice.current.setValue(UIApplication.shared.statusBarOrientation.isPortrait, forKey: "orientation")
        }
        
        UIDevice.current.setValue(UIInterfaceOrientation.portrait.isPortrait, forKey: "orientation")
        
        //Type Update
        self.updateSelectedType()
    }
    
    
    //MARK: - Initial Setup For the View
    private func initialSetup(){
        self.setBackgroundColor()
        self.configureNavbar()
        self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height))
        self.view.addSubview(noInternetView)
        self.noInternetView.isHidden = true
        //self.noInternetView.delegate = self
        self.isInternetAvailable = Reachability.isConnectedToNetwork()
        self.setupUI()
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dissmissKeyboard))
        self.view.addGestureRecognizer(gesture)
    }
    
    //MARK: Keyboard Dismiss
    @objc func dissmissKeyboard(){
        self.view.endEditing(true)
    }
    
    private func setupUI(){
        self.createPlaylistHeadingLabel.setLabelDefaultProperty(text: isEditPlaylist ?  LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE_YOUR_PLAYLIST) :  LanguageTranslation.shared.getLangString(key: LanguageKey.NAME_YOUR_PLAYLIST), font: .lblBold().withSize(24), textColor: .textColor(), textAlignment: .center)
        
        //NAME
        self.playlistNameView.backgroundColor = UIColor.placeHolderColor()
        self.playlistNameView.layer.cornerRadius = 5
        self.playlistNameTextField.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.PLAYLIST_NAME), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
        self.playlistNameTextField.tintColor = UIColor.textColor()
        self.playlistNameTextField.delegate = self
        self.playlistNameTextField.text = self.playlistName
        
        //SELECT Type
        self.playlistTypeView.backgroundColor = UIColor.placeHolderColor()
        self.playlistTypeView.layer.cornerRadius = 5
        
        //If Edit mode -Disable the Select Type
        if isEditPlaylist || isComingFromChoosePlaylistPage {
            self.playlistTypeView.isUserInteractionEnabled = false
        } else {
            self.playlistTypeView.isUserInteractionEnabled = true
        }
        
        self.playlistTypeTextLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_TYPE), font: UIFont.normalText().withSize(16), textColor: .textColor().withAlphaComponent(0.5), textAlignment: .left)
        self.playlistDropDownImageView.tintColor = isEditPlaylist ? .textColor().withAlphaComponent(0.5) : .textColor()
        
        //Button
        self.playlistCreateButton.setButtonDefaultProperty(title: isEditPlaylist ? LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE) : LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE), font: .lblBold().withSize(16) , textColor: .textColor(), backgroundColor: .buttonColor(), isEnabled: true)
        self.playlistCreateButton.layer.cornerRadius = 5
        self.playlistCreateButton.isEnabled = !isEditPlaylist
        self.playlistCreateButton.alpha = isEditPlaylist ? 0.3 : 1.0
        
        self.playlistCreateButton.addTarget(self, action: #selector(self.createPlaylistAction), for: .touchUpInside)
        self.playlistDropDownButton.backgroundColor = .clear
        self.playlistDropDownButton.addTarget(self, action: #selector(self.selectTypeAction), for: .touchUpInside)
    }
    
    //MARK: - Confugure the Navigation Bar
    func configureNavbar(){
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.navigationController?.navigationBar.isTranslucent = false
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.backgroundColor = UIColor.navBarColor()
        } else {
            self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        }
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back")?.withRenderingMode(.alwaysTemplate), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()
        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle( isEditPlaylist ? LanguageTranslation.shared.getLangString(key: LanguageKey.EDIT_PLAYLIST) : LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_PLAYLIST), for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    private func setupCallBack(){
        self.playlistViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.playlistViewModel.createPlaylistSuccess = { success in
            if success {
                self.navigationController?.popViewController(animated: true)
            }
        }
        
        self.playlistViewModel.makeToast = { message in
            UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        
        self.playlistViewModel.playlistUpdatedSuccess = { success in
            if success {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func selectTypeAction(){
        let vc : SelectPlaylistTypeViewController = PlayListStoryboardManager.instantiateViewController(.SelectPlaylistTypeViewController, from: .Playlist) as! SelectPlaylistTypeViewController
        vc.modalPresentationStyle = .overFullScreen
        vc.delegate = self
        self.present(vc, animated: true)
    }
    
   
    
    func updateSelectedType(){
        if self.selectedPlaylistType == 1 {
            self.playlistTypeView.alpha = self.isEditPlaylist || self.isComingFromChoosePlaylistPage ? 0.7 : 1.0
            self.playlistTypeImageView.isHidden = false
            self.playlistTypeTextLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.VIDEO)
            self.playlistTypeTextLabel.textColor = self.isEditPlaylist || self.isComingFromChoosePlaylistPage ? .textColor().withAlphaComponent(0.5) : .textColor()
            self.playlistDropDownImageView.tintColor = isEditPlaylist || self.isComingFromChoosePlaylistPage ? .textColor().withAlphaComponent(0.5) : .textColor()
            self.playlistTypeImageView.image = UIImage(named: "playlistVideoType")?.withRenderingMode(.alwaysTemplate)
            self.playlistTypeImageView.tintColor = self.isEditPlaylist || self.isComingFromChoosePlaylistPage ? .textColor().withAlphaComponent(0.5) : .textColor()
        } else if self.selectedPlaylistType == 2   {
            self.playlistTypeView.alpha = self.isEditPlaylist || self.isComingFromChoosePlaylistPage ? 0.7 : 1.0
            self.playlistTypeImageView.isHidden = false
            self.playlistTypeTextLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO)
            self.playlistTypeTextLabel.textColor = self.isEditPlaylist || self.isComingFromChoosePlaylistPage ? .textColor().withAlphaComponent(0.5) : .textColor()
            self.playlistTypeImageView.image = UIImage(named: "playlistAudioType")?.withRenderingMode(.alwaysTemplate)
            self.playlistTypeImageView.tintColor = self.isEditPlaylist || self.isComingFromChoosePlaylistPage ? .textColor().withAlphaComponent(0.5) : .textColor()
        } else {
            self.playlistTypeView.alpha = 1.0
            self.playlistTypeImageView.isHidden = true
            self.playlistTypeTextLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_TYPE)
            self.playlistTypeTextLabel.textColor = .textColor().withAlphaComponent(0.5)
        }
    }
    
    @objc func createPlaylistAction(){
        self.playlistNameTextField.resignFirstResponder()
        if isEditPlaylist {
            self.playlistViewModel.editUserPlaylist(playlistUuid: self.playlistId, playlistName: self.playlistNameTextField.text ?? "", playlistType: self.selectedPlaylistType)
        } else {
            self.playlistViewModel.createPlaylist(playlistName: self.playlistNameTextField.text ?? "", playlistType: self.selectedPlaylistType, playlistItems: self.playlistItems)
        }
    }
    
    func selectedType(type: Int, contentUuid: String) {
        self.selectedPlaylistType = type
        self.updateSelectedType()
    }
}

extension CreateMyPlaylistsViewController : UITextFieldDelegate{
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == self.playlistNameTextField {
            self.playlistCreateButton.setButtonDefaultProperty(title: isEditPlaylist ? LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE) : LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE), font:UIFont.lblBold().withSize(16), isEnabled: true)
            self.playlistCreateButton.alpha = 1.0
           
            if range.location == 0 && string.length == 0 {
                self.playlistNameTextField.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.PLAYLIST_NAME), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))
            }
        }
        return true
    }
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        if textField.text == self.playlistName {
            if isEditPlaylist {
                self.playlistCreateButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE), font:UIFont.lblBold().withSize(16), isEnabled: false)
                self.playlistCreateButton.alpha = 0.3
            }
        }
    }
}
