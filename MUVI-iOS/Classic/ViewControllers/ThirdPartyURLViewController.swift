//
//  ThirdPartyURLViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 28/05/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import UIKit
import WebKit
//import NVActivityIndicatorView

class ThirdPartyURLViewController: UIViewController, WKNavigationDelegate, WKUIDelegate{

    var urlToLoad = ""
    var webView : WKWebView!
    var activityIndicator:NVActivityIndicatorView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(self.activityIndicator)
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        self.setNavigationBarMenu(viewController: .defaultVewController, titleText: "")
        self.navigationItem.accessibilityLabel = "page_title_settings"
        
        let config = WKWebViewConfiguration()
        webView = WKWebView(frame: CGRect( x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height - 64 ), configuration: config)
        self.view.addSubview(webView)
        
        self.webView.isOpaque = false
        self.webView.backgroundColor = UIColor.white
        
        self.webView.tintColor = UIColor.textColor()
        
        
        
        webView.navigationDelegate = self
        webView.uiDelegate = self
        
        let url = URL(string: urlToLoad)
        let request = URLRequest(url: url!)
        
        self.activityIndicator.startAnimating()
        self.webView.load(request)
        
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.activityIndicator.stopAnimating()
    }

}
