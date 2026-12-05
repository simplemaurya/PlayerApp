//
//  RaidenTabbarViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 23/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenTabbarViewController: UITabBarController {
  //MARK: - View Model and IBOutlets
  @IBOutlet var audioStickyPlayer: UIView!
  @IBOutlet var castView: UIView!

  var isLoggedIn:Bool = false
  var isPayment:Bool = false
  let appD = UIApplication.shared.delegate as! AppDelegate

  
  //MARK: - Life Cycle Methods
  override func viewDidLoad() {
    super.viewDidLoad()
    // Do any additional setup after loading the view.
    initialCallFunction()
   
      self.tabBarController?.delegate = self
    
      let style: UIUserInterfaceStyle = (appD.themeType == 0) ? .dark : .light
      overrideUserInterfaceStyle = style
      tabBar.overrideUserInterfaceStyle = style

      let tab = UITabBarAppearance()
      tab.configureWithTransparentBackground()
      tab.backgroundEffect = nil
      tab.backgroundColor = UIColor.tabBarColor()
      tab.shadowColor = .clear

      let normal = UIColor.textColor().withAlphaComponent(0.5)
      let selected = UIColor.buttonColor()
      for item in [tab.stackedLayoutAppearance,
                   tab.inlineLayoutAppearance,
                   tab.compactInlineLayoutAppearance] {
          item.normal.iconColor = normal
          item.normal.titleTextAttributes = [.foregroundColor: normal]
          item.selected.iconColor = selected
          item.selected.titleTextAttributes = [.foregroundColor: selected]
      }
      tabBar.standardAppearance = tab
      tabBar.scrollEdgeAppearance = tab
      
      if #available(iOS 26.0, *) {
          tabBarMinimizeBehavior = .never
      }
    
    if UIDevice.current.userInterfaceIdiom == .pad {
        if #available(iOS 17.0, *) {
            self.traitOverrides.horizontalSizeClass = .compact
        } else {
            // Fallback on earlier versions
        }
    }
    
    //self.setupMiniButton()
    self.setUpCastView()
  }
    
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    self.setupAudioStickyPlayer()

  }
  override var preferredStatusBarStyle: UIStatusBarStyle {
    if appD.themeType == 0 {
      return .lightContent
    } else {
      return .default
    }
  }

  func setupMiniButton() {
      if self.tabBar.items?.count == 6 {
          let itemIndex:CGFloat = 2.0
          let bgColor = UIColor.clear
          let itemWidth = tabBar.frame.width / CGFloat(tabBar.items!.count)

          // let bgView = UIView(frame: CGRect.init(x: itemWidth * itemIndex, y: 6, width: itemWidth, height: tabBar.frame.height - 9))
          let bgView = UIView(frame: CGRect.init(x: itemWidth * itemIndex, y: 10, width: itemWidth, height: tabBar.frame.height - 17))
          bgView.layer.cornerRadius = bgView.frame.height/2
          bgView.backgroundColor = bgColor

          //Create round view
          let tabBarSubView = UIView()
          tabBarSubView.frame.origin = bgView.frame.origin
          tabBarSubView.frame.size = CGSizeMake(bgView.frame.height+8, bgView.frame.height+8)
          tabBarSubView.frame.origin = bgView.bounds.origin
          tabBarSubView.center = bgView.convert(bgView.center, from: tabBarSubView)
          tabBarSubView.backgroundColor = UIColor.buttonColor()
          tabBarSubView.layer.cornerRadius = tabBarSubView.frame.height/2

          //Add tabbar image
          let mainImage = UIImage(named:"minis_add")
          let mainImageView = UIImageView(image:mainImage)
          mainImageView.frame.origin = bgView.frame.origin
          ///mainImageView.frame.size = CGSizeMake(bgView.frame.height, bgView.frame.height)
          mainImageView.frame.origin = bgView.bounds.origin
          mainImageView.center = bgView.convert(bgView.center, from: mainImageView)
          mainImageView.backgroundColor = UIColor.clear
          mainImageView.contentMode = .scaleAspectFit
          mainImageView.layer.cornerRadius = mainImageView.frame.height/2

          bgView.addSubview(tabBarSubView)
          bgView.addSubview(mainImageView)
          self.tabBar.insertSubview(bgView, at: 0)
      }
  }

  func setupAudioStickyPlayer() {
      //Push Notification
      if self.appD.notificationDidTap && AudioPlayerManager.shared.isPlaying() {
          audioStickyPlayer.isHidden = false
          let homeScreen = RaidenHomeViewController()
          homeScreen.setAodMiniForNotification()
      }
      //Audio content is playing
      else if AudioPlayerManager.shared.isPlaying() && AudioAd.shared.currentAdPlayer != "PhoenixExpandedAudioPlayer" {
          audioStickyPlayer.isHidden = false
      }
      //Audio ad is playing
      else if AudioAd.shared.isAudioAdPlaying || self.appD.fromAddon {
          audioStickyPlayer.isHidden = false
      }
      else {
          audioStickyPlayer.isHidden = true
      }
      
      self.appD.fromAddon = false
      
      if self.view.subviews.contains(audioStickyPlayer) {
          return
      }
      
      let height = 65
      let tabbarHeight = (self.tabBar.isHidden) ? 0 : 65
      audioStickyPlayer.heightAnchor.constraint(equalToConstant: 65).isActive = true
      audioStickyPlayer.widthAnchor.constraint(equalToConstant: self.tabBar.frame.width).isActive = true
      audioStickyPlayer.frame = CGRect(x: 0, y: Int(CGFloat(self.tabBar.frame.minY) - CGFloat(tabbarHeight)) , width: Int(self.tabBar.frame.size.width), height: height)
      audioStickyPlayer.backgroundColor = UIColor.clear
      self.view.addSubview(audioStickyPlayer)
  }

  func updateAudioStricyPlayerPortion(viewController: UIViewController){
      switch viewController{
        case is RaidenHomeViewController:
            updateStickyPlayerFrame(tabBarBottom: 65)
            updateCastViewFrame(tabBarBottom: 70)
        case is EPGViewController:
            updateStickyPlayerFrame(tabBarBottom: 65)
            updateCastViewFrame(tabBarBottom: 70)
        case is RaidenSearchViewController:
            updateStickyPlayerFrame(tabBarBottom: 65)
            updateCastViewFrame(tabBarBottom: 70)
        case is RaidenProfileViewController:
            updateStickyPlayerFrame(tabBarBottom: 65)
            updateCastViewFrame(tabBarBottom: 70)
        case is RaidenMenuViewController:
            updateStickyPlayerFrame(tabBarBottom: 65)
            updateCastViewFrame(tabBarBottom: 70)
        default :
            updateStickyPlayerFrame(tabBarBottom: 0)
            updateCastViewFrame(tabBarBottom: 0)
      }
  }

  //Update the Sticky Player - Audio Mini
  func updateStickyPlayerFrame(tabBarBottom:CGFloat){
      var yPosition = tabBarBottom
      if yPosition == 0{
          yPosition = self.view.frame.height - 65
      }else{
          yPosition = CGFloat(self.tabBar.frame.minY) - CGFloat(yPosition)
      }
      UIView.animate(withDuration: 0.2) {
          self.audioStickyPlayer.frame = CGRect(x: 0, y:  Int(yPosition), width: Int(self.tabBar.frame.size.width), height: 65)
      }
  }

  //MARK: Initial Setup Functions
  func initialCallFunction(){
      self.navigationController?.navigationBar.isHidden = true
      if isLoggedIn{
          goToLoginPage()
      }
      if isPayment{
          goToPaymentPage()
      }
  }

  //MARK: Navighation Page Functions
  func goToPaymentPage(){
      let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: nil)
      let viewController : PhoenixPaymentViewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_PAYMENT_VIEW_CONTROLLER) as! PhoenixPaymentViewController
      viewController.modalPresentationStyle = .fullScreen
      self.present(viewController, animated: false, completion: nil)
  }

    func stopCurrentPlayer(){
        RaidenPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        RaidenOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
            return
        }
        tabBarController.audioStickyPlayer.isHidden = true
        self.appD.isAudioPlaying = false
        self.appD.currentAudioPlayingId = ""
        
        if self.appD.pictureInPictureController != nil {
            if self.appD.pictureInPictureController.isPictureInPictureActive {
                self.appD.stopPIP = true
                self.appD.pipFromBackground = false
                self.appD.pictureInPictureController.stopPictureInPicture()
            }
        }
    }
    
  func goToLoginPage(){
    self.stopCurrentPlayer()
    let storyboard : UIStoryboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_LOGIN, bundle: nil)
    let viewController : RaidenLoginTabBarViewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_LOGIN_TABBAR) as! RaidenLoginTabBarViewController
      viewController.mainTabbar = self.tabBarController
      viewController.modalTransitionStyle = .coverVertical
      viewController.modalPresentationStyle = .fullScreen
      self.present(viewController, animated: false, completion: nil)
  }
}

extension RaidenTabbarViewController : UITabBarControllerDelegate{
    override func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        if self.tabBar.items?.count == 5 && item.tag == 2 {
            self.appD.pickerViewSelected = false
            if self.castView.isHidden == false {
                self.castView.isHidden = true
            }
        }
        
        //Hide castview for profile screen
        if self.tabBar.items?.count == 5 && item.tag == 3 || self.tabBar.items?.count == 4 && item.tag == 2 {
            if self.castView.isHidden == false {
                self.castView.isHidden = true
            }
        }
        
        //Show cast mini view
        if (self.tabBar.items?.count == 5 && (item.tag == 0 || item.tag == 1 || item.tag == 2 || item.tag == 4)) ||
            (self.tabBar.items?.count == 4 && (item.tag == 0 || item.tag == 1 || item.tag == 3)) {
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState == .playing ||
                GCKCastContext.sharedInstance().sessionManager.currentSession?.remoteMediaClient?.mediaStatus?.playerState == .paused {
                self.castView.isHidden = false
            }
        }
        
        if let selectedViewController = self.selectedViewController as? UINavigationController {
            selectedViewController.popToRootViewController(animated: true)
        }
    }

    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {

    }

    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        return true
    }
}

//MARK: - CHROMECAST
extension RaidenTabbarViewController {
    func setUpCastView() {
        let tabbarHeight = (self.tabBar.isHidden) ? 0 : 70
        self.castView.isHidden = true
        self.castView.heightAnchor.constraint(equalToConstant: 70).isActive = true
        self.castView.widthAnchor.constraint(equalToConstant: self.tabBar.frame.width).isActive = true
        self.castView.frame = CGRect(x: 0, y: Int(CGFloat(self.tabBar.frame.minY) - CGFloat(tabbarHeight)) , width: Int(self.tabBar.frame.size.width), height: 70)
        self.castView.backgroundColor = UIColor.clear
        self.view.addSubview(self.castView)
    }

    func updateCastViewFrame(tabBarBottom: CGFloat){
        var yPosition = tabBarBottom
        
        if yPosition == 0 {
            yPosition = self.view.frame.height - 65
        }else{
            yPosition = CGFloat(self.tabBar.frame.minY) - CGFloat(yPosition)
        }
        
        UIView.animate(withDuration: 0.2) {
            self.castView.frame = CGRect(x: 0, y:  Int(yPosition), width: Int(self.tabBar.frame.size.width), height: 70)
        }
    }
}
