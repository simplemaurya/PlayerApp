//
//  PhoenixTabbarViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 07/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixTabbarViewController: UITabBarController {
    @IBOutlet var audioStickyPlayer: UIView!
    @IBOutlet var castView: UIView!
    
    var isLoggedIn:Bool = false
    var isPayment:Bool = false
    let appD = UIApplication.shared.delegate as! AppDelegate
    ///var minisButton = UIButton()
    ///var minisPopUp = MinisPopUp()
    var bgView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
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
      
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        /*
         if targetName == "ThanthiOne" || targetName == "Starrrt App" {
         } else {
             self.setupMiniButton()
         }
         */
        
        if targetName == "Starrrt App"{
            self.hideSearchControllerController()
        }
        if targetName == "ThanthiOne" {
            hideLastTabbarforThanthione()
        }
        self.setUpCastView()
        
        if let moreTableView = self.moreNavigationController.topViewController?.view as? UITableView {
            moreTableView.backgroundColor = UIColor.appbackgroundColor()
            moreTableView.separatorStyle = .none
        }
        self.moreNavigationController.topViewController?.navigationItem.rightBarButtonItem?.isHidden = true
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
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    func setupMiniButton() {
        if self.tabBar.items?.count == 6 {
            let itemIndex:CGFloat = 2.0
            let bgColor = UIColor.clear
            let itemWidth = tabBar.frame.width / 5
            
            // let bgView = UIView(frame: CGRect.init(x: itemWidth * itemIndex, y: 6, width: itemWidth, height: tabBar.frame.height - 9))
            bgView = UIView(frame: CGRect.init(x: itemWidth * itemIndex, y: 10, width: itemWidth, height: tabBar.frame.height - 17))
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
            let homeScreen = PhoenixHomeViewController()
            homeScreen.setAodMiniForNotification()
        }
        //Audio content is playing
        else if AudioPlayerManager.shared.isPlaying() {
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
        switch viewController {
        case is PhoenixHomeViewController,
            is EPGViewController,
            is PhoenixSearchViewController,
            is PhoenixProfileViewController,
            is PhoenixMenuViewController:
            updateStickyPlayerFrame(tabBarBottom: 65)
            updateCastViewFrame(tabBarBottom: 70)
        default:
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
        PhoenixPlayerViewController.shared.pausePlayer()
        AudioPlayerManager.shared.pause()
        NonDRMOfflineViewController.shared.pausePlayer()
        PhoenixOfflineExpressPlayViewController.shared.avPlayer?.pause()
        guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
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
        let storyboard : UIStoryboard = UIStoryboard(name: Storyboard.PHOENIX_LOGIN, bundle: nil)
        let viewController : PhoenixLoginCreateAccountTabBarController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_LOGIN_CREATE_ACCOUNT_TAB_BAR_CONTROLLER) as! PhoenixLoginCreateAccountTabBarController
        viewController.mainTabbar = self.tabBarController
        viewController.modalTransitionStyle = .coverVertical
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }

    func hideSearchControllerController() {
           if viewControllers?.count ?? 0 >= 3 {
               // Remove the third view controller from the viewControllers array
               var updatedViewControllers = viewControllers
               updatedViewControllers?.remove(at: 2)
               setViewControllers(updatedViewControllers, animated: false)
           }
       }
    func hideLastTabbarforThanthione() {
        if viewControllers?.count ?? 0 == 5 {
            viewControllers?.remove(at: 4)
            setViewControllers(viewControllers, animated: false)
        }
        
        if viewControllers?.count == 4 {
            viewControllers?.remove(at: 3)
            setViewControllers(viewControllers, animated: false)
        }
        
    }
}

extension PhoenixTabbarViewController: UITabBarControllerDelegate{
    override func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        
        /*
         if self.tabBar.items?.count == 5 && item.tag == 2 {
             self.appD.pickerViewSelected = false
             if self.castView.isHidden == false {
                 self.castView.isHidden = true
             }
         }
         */
        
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

/* Needed in R2
extension PhoenixTabbarViewController {
    func setupMinisButton() {
        let window = UIApplication.shared.keyWindow
        let bottomPadding = window?.safeAreaInsets.bottom
        let tabbarOriginY = tabBar.frame.origin.y - (bottomPadding ?? 0.0) + 10
        let minisButtonHeight = tabBar.frame.height-15
        let minisButtonOriginX = tabBar.frame.size.width/2 - minisButtonHeight/2

        minisButton = UIButton(frame: CGRect(x: minisButtonOriginX, y: tabbarOriginY, width: minisButtonHeight, height: minisButtonHeight))
        minisButton.backgroundColor = UIColor.buttonColor()
        minisButton.layer.cornerRadius = minisButtonHeight/2
        minisButton.setImage(UIImage(named: "add_to_list")?.withRenderingMode(.alwaysTemplate), for: .normal)
        minisButton.tintColor = .white
        minisButton.addTarget(self, action: #selector(minisButtonAction(sender:)), for: .touchUpInside)
        minisButton.tag = 180
        minisButton.accessibilityLabel = "ugcButton"
    }

    func bringMinisBtnToFront() {
        view.addSubview(minisButton)
        view.layoutIfNeeded()
    }

    @objc func minisButtonAction(sender: UIButton){
        minisButton.isHidden = false
        //showMinisPopUpView()

        if UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil{
            self.goToMiniVC()
        }else{
            self.goToLoginPage()
        }
    }
    
    func goToMiniVC() {
        let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
        let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_VIEW_CONTROLLER) as! MinisViewController
        let navCon:UINavigationController = UINavigationController(rootViewController: destination)
        navCon.modalPresentationStyle = .overFullScreen
        self.present(navCon, animated: true, completion: nil)
    }

    func showMinisPopUpView(){
        minisPopUp = MinisPopUp(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: UIScreen.main.bounds.size.height))
        minisPopUp.isHidden = false
        minisPopUp.minisLbl.addTarget(self, action: #selector(minisBtnAction), for: .touchUpInside)
        minisPopUp.closePopUpView.addTarget(self, action: #selector(closePopUpAction), for: .touchUpInside)
        self.view.addSubview(minisPopUp)
    }

    @objc func minisBtnAction() {
        minisPopUp.removeFromSuperview()
        
        let storyboard: UIStoryboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: nil)
        let viewController: MinisViewController = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINIS_VIEW_CONTROLLER) as! MinisViewController
        viewController.modalPresentationStyle = .fullScreen
        self.present(viewController, animated: false, completion: nil)
    }
    
    @objc func closePopUpAction() {
        minisButton.isHidden = false
        minisPopUp.removeFromSuperview()
    }
    
}
*/

extension UIDevice {
    var hasNotch: Bool {
        let bottom = UIApplication.shared.keyWindow?.safeAreaInsets.bottom ?? 0
        return bottom > 0
    }
}

//MARK: - CHROMECAST
extension PhoenixTabbarViewController {
    func setUpCastView() {
        let tabbarHeight = (self.tabBar.isHidden) ? 0 : 70
        
        if self.castView != nil {
            self.castView.isHidden = true
            self.castView.heightAnchor.constraint(equalToConstant: 70).isActive = true
            self.castView.widthAnchor.constraint(equalToConstant: self.tabBar.frame.width).isActive = true
            self.castView.frame = CGRect(x: 0, y: Int(CGFloat(self.tabBar.frame.minY) - CGFloat(tabbarHeight)) , width: Int(self.tabBar.frame.size.width), height: 70)
            self.castView.backgroundColor = UIColor.clear
            self.view.addSubview(self.castView)
        }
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

extension UIViewController {
    private struct AssociatedKeys {
        static var floatyButtonKey = "floatyButtonKey"
        static var floatyButtonBottomConstraintKey = "floatyButtonBottomConstraintKey"
    }

    private var floatyButton: UIButton? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.floatyButtonKey) as? UIButton
        }
        set {
            objc_setAssociatedObject(self, &AssociatedKeys.floatyButtonKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    private var floatyButtonBottomConstraint: NSLayoutConstraint? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.floatyButtonBottomConstraintKey) as? NSLayoutConstraint
        }
        set {
            objc_setAssociatedObject(self, &AssociatedKeys.floatyButtonBottomConstraintKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func setupFloatyButton(action: Selector) {
        // Ensure that the button is only created once
        guard floatyButton == nil else { return }

        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.buttonColor()
        button.layer.cornerRadius = 25
        button.clipsToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(named: "minis_add"), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit

        // Add action to the button
        button.addTarget(self, action: action, for: .touchUpInside)

        // Add the button to the view
        self.view.addSubview(button)

        // Set the bottom-right position of the button
        let bottomConstraint = button.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: -20)
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 50),
            button.heightAnchor.constraint(equalToConstant: 50),
            button.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -20),
            bottomConstraint
        ])

        // Store references to the button and constraint
        self.floatyButton = button
        self.floatyButtonBottomConstraint = bottomConstraint

        // Adjust the floaty position dynamically
        adjustFloatyPositionVC()
    }

    func adjustFloatyPositionVC() {
        DispatchQueue.main.async {
            if MuviTemplate.shared.activeTemplate == .Phoenix {
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController,
                      let floatyButtonBottomConstraint = self.floatyButtonBottomConstraint else {
                    return
                }

                let stickyPlayerHeight: CGFloat = tabBarController.audioStickyPlayer.isHidden ? 0 : tabBarController.audioStickyPlayer.frame.height
                let paddingFromBottom = 20 + stickyPlayerHeight

                // Animate the adjustment of the bottom constraint for the floaty button
                UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseInOut], animations: {
                    floatyButtonBottomConstraint.constant = -paddingFromBottom
                    self.view.layoutIfNeeded()
                })
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
                guard let tabBarController = self.tabBarController as? RaidenTabbarViewController,
                      let floatyButtonBottomConstraint = self.floatyButtonBottomConstraint else {
                    return
                }

                let stickyPlayerHeight: CGFloat = tabBarController.audioStickyPlayer.isHidden ? 0 : tabBarController.audioStickyPlayer.frame.height
                let paddingFromBottom = 20 + stickyPlayerHeight

                // Animate the adjustment of the bottom constraint for the floaty button
                UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseInOut], animations: {
                    floatyButtonBottomConstraint.constant = -paddingFromBottom
                    self.view.layoutIfNeeded()
                })
            }
        }
    }

    func removeFloatyButton() {
        floatyButton?.removeFromSuperview()
        floatyButton = nil
        floatyButtonBottomConstraint = nil
    }

    // Call this method when you want to hide the button
    func hideFloatyButton() {
        floatyButton?.isHidden = true
    }

    // Call this method when you want to show the button
    func showFloatyButton() {
        //floatyButton?.isHidden = false
        
        /// Hide mini btn permanently
        floatyButton?.isHidden = true
    }
    
    
}

// Keeps the last row and scroll indicator clear of the audio mini player.
final class StickyAudioPlayerTableSpacing {
    private weak var tableView: UITableView?
    private weak var player: UIView?
    private var visibilityObservation: NSKeyValueObservation?
    private var closeObservation: NSObjectProtocol?
    private var bottomSpacing: CGFloat = 0
    private let additionalSpacing: CGFloat

    init?(tableView: UITableView, tabBarController: UITabBarController?, additionalSpacing: CGFloat = 0) {
        let player: UIView?
        if let tabBar = tabBarController as? PhoenixTabbarViewController {
            player = tabBar.audioStickyPlayer
        } else if let tabBar = tabBarController as? RaidenTabbarViewController {
            player = tabBar.audioStickyPlayer
        } else {
            player = nil
        }
        guard let player = player else { return nil }
        self.tableView = tableView
        self.player = player
        self.additionalSpacing = max(0, additionalSpacing)
        visibilityObservation = player.observe(\.isHidden, options: [.initial, .new]) { [weak self] _, _ in
            DispatchQueue.main.async { [weak self] in
                self?.updateInsets()
            }
        }
        // The close notification is posted before the player container is hidden.
        // Handle it on the next main-loop turn instead of relying only on UIView KVO.
        closeObservation = NotificationCenter.default.addObserver(
            forName: Notification.Name("audioMiniClose"), object: nil, queue: .main
        ) { [weak self] notification in
            guard notification.userInfo?["data"] as? Bool == true else { return }
            DispatchQueue.main.async { [weak self] in
                self?.setBottomSpacing(0)
            }
        }
    }

    deinit {
        if let closeObservation = closeObservation {
            NotificationCenter.default.removeObserver(closeObservation)
        }
    }

    func updateInsets() {
        guard let player = player else { return }
        setBottomSpacing(player.isHidden ? 0 : player.bounds.height + additionalSpacing)
    }

    private func setBottomSpacing(_ spacing: CGFloat) {
        guard let tableView = tableView else { return }
        let change = spacing - bottomSpacing
        guard change != 0 else { return }
        bottomSpacing = spacing
        // Apply only our contribution, preserving safe-area and pagination insets.
        tableView.contentInset.bottom += change
        if #available(iOS 13.0, *) {
            tableView.verticalScrollIndicatorInsets.bottom += change
        } else {
            tableView.scrollIndicatorInsets.bottom += change
        }
        if change < 0 {
            // Removing the inset can leave the table scrolled into the old empty space.
            let maximumOffsetY = max(-tableView.adjustedContentInset.top,
                                     tableView.contentSize.height - tableView.bounds.height + tableView.adjustedContentInset.bottom)
            if tableView.contentOffset.y > maximumOffsetY {
                tableView.setContentOffset(CGPoint(x: tableView.contentOffset.x, y: maximumOffsetY), animated: false)
            }
        }
    }
}
