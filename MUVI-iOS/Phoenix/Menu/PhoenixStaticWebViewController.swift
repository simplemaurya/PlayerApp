//
//  PhoenixStaticWebViewController.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 08/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit
import WebKit
import SafariServices

class PhoenixStaticWebViewController:UIViewController, WKNavigationDelegate
{
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var webView: WKWebView!
    
    var tileName:String = ""
    var button2: UIBarButtonItem!
    var TermCon:String = ""
    var linkType = ""
    var permalink:String = ""
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var activityIndicator:NVActivityIndicatorView!
    var statusBarStyle: UIStatusBarStyle = .lightContent
    
    override func viewDidLoad() {
        configureNavBar()
        setBackgroundColor()
        initialSetup()
        changeStatusBarStyle()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
       
        super.viewWillDisappear(animated)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(getNotificationInfo(notification:)), name:Notification.Name(rawValue: "FCM_Content_Info"), object: nil)
    }
    
    func initialSetup(){
        
        self.view.addSubview(ProgressIndicator.shared.activityIndicator)
        ProgressIndicator.shared.show()
        self.webView.navigationDelegate = self
        self.webView.isOpaque = false
        self.webView.backgroundColor = .clear
        self.loadStaticPageUrl()
    }
    
    
    //MARK: -  Configure Navbar
    private func configureNavBar(){
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        
        let backButton = UIBarButtonItem(image: UIImage(named: "Icon_back"), style: .plain,target: self , action: #selector(self.backAction))
        backButton.tintColor = UIColor.textColor()

        let vcTitleLabelButton = UIButton(type: .custom)
        vcTitleLabelButton.contentHorizontalAlignment = .left
        vcTitleLabelButton.frame = CGRect(x: 0.0, y: 0.0, width: 100, height: 24)
        vcTitleLabelButton.setTitle(self.tileName, for: .normal)
        vcTitleLabelButton.titleLabel?.font =  UIFont.lblBold().withSize(18)
        vcTitleLabelButton.setTitleColor(UIColor.navTitleColor(), for: .normal)
        let titleLableButtonItem = UIBarButtonItem(customView: vcTitleLabelButton)
        
        self.navigationItem.leftBarButtonItems = [backButton, titleLableButtonItem]
        self.navigationItem.removeBarButtonGlass()
    }
    
    //MARK: - Override the Status Bar
    override var preferredStatusBarStyle: UIStatusBarStyle {
      return statusBarStyle
    }
    
    func changeStatusBarStyle(){
      switch appd.themeType {
        case 0: statusBarStyle = .lightContent
        case 1: statusBarStyle = .default
        default: break
      }
      setNeedsStatusBarAppearanceUpdate()
    }
    
    func loadStaticPageUrl() {
        if self.permalink != ""{
            let link = URL(string: self.permalink)!
            let request = URLRequest(url: link)
            webView.load(request)
            /*
            let iframeString =
                            """
                            <iframe width="853" height="480" src="https://www.youtube.com/embed/LBOj3bkxNzo" title="Finally Fortuner Ke Alloys Change Karwa Liye BIG MODIFICATION😍" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" allowfullscreen></iframe>
                            """
            webView.loadHTMLString(iframeString, baseURL: nil)
            */
        }else{
            ProgressIndicator.shared.hide()
            return
        }
    }
    
    @objc func backAction(){
        self.navigationController?.popViewController(animated: true)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        ProgressIndicator.shared.hide()
    }
   
    
}
