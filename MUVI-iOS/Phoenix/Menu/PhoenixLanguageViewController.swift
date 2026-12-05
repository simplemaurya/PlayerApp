//
//  PhoenixLanguageViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 07/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixLanguageViewController: UIViewController {
    
    @IBOutlet var tableView: UITableView!
    
    var statusBarStyle: UIStatusBarStyle = .lightContent
    let appD = UIApplication.shared.delegate as! AppDelegate
    lazy var searchBar:UISearchBar = UISearchBar()
    var allLanguages = [languageData]()
    var noContentLabel: UILabel!
    var splashViewModel = SplashScreenViewModel()
    var selectedLanguage: languageData?
    var noInternetView : PhoenixNoInternetView!
    var isInternetAvailable: Bool = false
    let appWindow =  UIApplication.shared.keyWindow!
    let vcTitleLabelButton = UIButton(type: .custom)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ///self.configureNavBar()
        self.setBackgroundColor()
        self.changeStatusBarStyle()
        self.setUpTableView()
        self.setUpNoContentLabel()
        self.setUpCallBack()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }

    override func viewWillAppear(_ animated: Bool) {
        configureNavBar()

        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
        if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
            tabBarController.updateAudioStricyPlayerPortion(viewController: self)
        }
        
        //MARK: Get all languages
        self.allLanguages =  LanguageTranslation.shared.languageList
        
        if self.allLanguages.count > 0 {
            self.tableView.isHidden = false
            self.noContentLabel.isHidden = true
        } else {
            self.tableView.isHidden = true
            self.noContentLabel.isHidden = false
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        
        if UIApplication.shared.keyWindow != nil {
            self.noInternetView = PhoenixNoInternetView(frame: CGRect(x: 0, y: 0, width: appWindow.frame.width, height: appWindow.frame.height))
            appWindow.addSubview(noInternetView)
        }
        
        self.noInternetView.isHidden = true
        self.noInternetView.delegate = self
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

    //MARK: -  Configure Navbar
    private func configureNavBar() {
        guard let navigationController = self.navigationController else {
            return
        }

        navigationController.setNavigationBarHidden(false, animated: false)

        let navBar = navigationController.navigationBar

        // Configure navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.navBarColor()
        appearance.backgroundEffect = nil
        appearance.shadowColor = .clear

        navBar.standardAppearance = appearance
        navBar.scrollEdgeAppearance = appearance
        navBar.compactAppearance = appearance

        if #available(iOS 15.0, *) {
            navBar.compactScrollEdgeAppearance = appearance
        }

        navBar.isTranslucent = false
        navBar.tintColor = UIColor.textColor()

        // Back button
        let backButton = UIBarButtonItem(
            image: UIImage(named: "Icon_back"),
            style: .plain,
            target: self,
            action: #selector(backAction)
        )
        backButton.tintColor = UIColor.textColor()

        // Language selection title
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(
            x: 0,
            y: 0,
            width: 100,
            height: 24
        )
        vcTitleLabelButton.setTitle(
            LanguageTranslation.shared.getLangString(
                key: LanguageKey.SELECT_YOUR_LANGUAGE
            ),
            for: .normal
        )
        vcTitleLabelButton.titleLabel?.font = UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(
            UIColor.navTitleColor(),
            for: .normal
        )

        let titleBarButton = UIBarButtonItem(
            customView: vcTitleLabelButton
        )

        // Disable Liquid Glass shared backgrounds on navigation items
        if #available(iOS 26.0, *) {
            backButton.hidesSharedBackground = true
            titleBarButton.hidesSharedBackground = true
        }

        // Assign items after configuring their appearance
        navigationItem.leftBarButtonItems = [
            backButton,
            titleBarButton
        ]
    }
    
    private func setUpTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.backgroundColor = .clear
        self.tableView.separatorColor = UIColor.placeHolderColor()
       
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
        
        self.tableView.register(UINib(nibName: Storyboard.PHOENIX_LANGUAGE_TABLEVIEW_CELL, bundle: nil), forCellReuseIdentifier: Storyboard.PHOENIX_LANGUAGE_TABLEVIEW_CELL)
    }
    
    private func setUpNoContentLabel() {
        noContentLabel = UILabel(frame: CGRect(x: 0, y: (self.view.frame.size.height/2)-30, width: self.view.frame.size.width, height: 30))
        noContentLabel.text = "No content Found."
        noContentLabel.font = UIFont.showLabel()
        noContentLabel.textColor = UIColor.white
        noContentLabel.textAlignment = .center
        noContentLabel.isHidden = true
        self.view.addSubview(noContentLabel)
    }
    
    func setUpCallBack() {
        self.splashViewModel.languageResponse = { status in
            ProgressIndicator.shared.hide()
            
            if status {
                UserDefaults.standard.set(self.selectedLanguage?.languageCode, forKey: "language_code")
                
                self.tableView.reloadData()
            }
        }
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
}

extension PhoenixLanguageViewController: UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.allLanguages.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.tableView.dequeueReusableCell(withIdentifier: Storyboard.PHOENIX_LANGUAGE_TABLEVIEW_CELL, for: indexPath) as! PhoenixLanguageTableViewCell
        
        cell.tickImage.isHidden = true
        cell.languageText.text = self.allLanguages[indexPath.row].name
     
        if let languageCode = UserDefaults.standard.value(forKey: "language_code") as? String, languageCode == self.allLanguages[indexPath.row].languageCode {
            cell.tickImage.isHidden = false
        }
        
        cell.cellBtn.tag = indexPath.row
        cell.cellBtn.addTarget(self, action: #selector(self.cellTapped(_:)), for: .touchUpInside)
        
        return cell
    }
    
    @objc func cellTapped(_ sender: UIButton) {
        guard let languageCode = UserDefaults.standard.value(forKey: "language_code") as? String, languageCode != self.allLanguages[sender.tag].languageCode else {
            return
        }
            
        if Reachability.isConnectedToNetwork() == true {
            ProgressIndicator.shared.show()
            self.selectedLanguage = self.allLanguages[sender.tag]
            self.splashViewModel.getLanguageTranslation(self.allLanguages[sender.tag].languageCode ?? "en") { status,translationlist  in
              let filtered = translationlist.compactMapValues { value -> String? in
                  return value as? String
              }
                LanguageTranslation.shared.translationList.removeAll()
                LanguageTranslation.shared.translationList = filtered
                self.configureNavBar()
            }
        }
        else {
            if self.noInternetView != nil{
                self.noInternetView.isHidden = false
                self.tableView.isHidden = true
            }
        }
    }
}

extension PhoenixLanguageViewController: NoInternetConnectionViewDelegate {
    func refreshCurrentViewController(sender: UIButton) {
        if Reachability.isConnectedToNetwork() == true {
            if self.noInternetView != nil {
                self.noInternetView.isHidden = true
                self.tableView.isHidden = false
            }
        }
    }

    func getInternetStatus(status: ConnectivityType, isInternetAvailable: Bool) {
      self.isInternetAvailable = isInternetAvailable
    }
    
}
