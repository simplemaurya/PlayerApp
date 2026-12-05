//
//  AboutUsViewController.swift
//  Canal Plus
//
//  Created by Muvi on 11/04/17.
//  Copyright © 2017 MUVI. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import WebKit
import SafariServices
import Muvi6APISDK

class AboutUsViewController:UIViewController, WKNavigationDelegate
{
    @IBOutlet weak var textViewOutlet: UITextView!
    @IBOutlet weak var lblBottom: UILabel!
    @IBOutlet weak var logoImage: UIImageView!
    @IBOutlet weak var audioMiniheight: NSLayoutConstraint!
    @IBOutlet weak var subView: UIView!
    
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    @IBOutlet weak var constraintFromTopToWebview: NSLayoutConstraint!
    var tileName:String = ""
    var button2: UIBarButtonItem!
    var TermCon:String = ""
    var linkType = ""
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var activityIndicator:NVActivityIndicatorView!
    var posterUrl:String = ""
    var name:String = ""
    var genre:String = ""
    var permalink:String = ""
    
    @IBAction func dismiss(_ sender: Any) {
        self.dismiss(animated: false, completion: nil)
    }
    
    //Outlet for Webview
    @IBOutlet weak var webView: WKWebView!
    @objc func dissmiss(_ sender: Any){
        self.dismiss(animated: false, completion: nil)
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.webView.isHidden = false
        activityIndicator.stopAnimating()
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        self.webView.isHidden = false
        activityIndicator.stopAnimating()
    }
    
    override func viewDidLoad() {
        self.navigationItem.accessibilityLabel = "page_title_about_us"
        self.webView.navigationDelegate = self
        self.lblBottom.backgroundColor = UIColor.navBarColor()
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController!.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon")?.imageFlippedForRightToLeftLayoutDirection(), style: .plain, target: self, action: #selector(AboutUsViewController.dissmiss(_:)))
        navigationItem.setLeftBarButton(button2, animated: false)
        self.view.backgroundColor = UIColor.appbackgroundColor()

        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color:  UIColor.indicatorColor(), padding: 0.0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        self.webView.isHidden = true
        self.activityIndicator.startAnimating()
        
        self.webView.isOpaque = false
        self.webView.backgroundColor = .clear
        // self.webView.tintColor = UIColor.textColor()
        self.title = self.tileName
        
        if linkType == "2"{
            logoImage.isHidden = true
            constraintFromTopToWebview.constant = 0
            let url = URL (string: self.permalink)
            let requestObj = URLRequest(url: url!)
            webView.load(requestObj)
            
        }else{
            logoImage.isHidden = false
            //self.staticPagescalledFunc()
            self.loadStaticPageUrl()
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.hideMiniView), name: NSNotification.Name(rawValue: "hideMiniView"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.showMiniView), name: NSNotification.Name(rawValue: "showMiniView"), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        
        if AudioPlayerManager.shared.isPlaying() {
            self.subView.isHidden = false
            self.audioMiniheight.constant = 60
            //self.heightconst.constant = 62
            let initialViewcontroller = AudioPlayerDetailsViewController(nibName: "AudioMiniView", bundle: nil)
            initialViewcontroller.posterUrl = self.posterUrl
            initialViewcontroller.name = self.name
            initialViewcontroller.genre = self.appd.genre
            let def = UserDefaults.standard
            def.setValue("no", forKey: "comingNow")
            def.synchronize()
            addChild(initialViewcontroller)
            initialViewcontroller.view.translatesAutoresizingMaskIntoConstraints = false
            self.subView.addSubview(initialViewcontroller.view)
            
            NSLayoutConstraint.activate([
                initialViewcontroller.view.leadingAnchor.constraint(equalTo: subView.leadingAnchor),
                initialViewcontroller.view.trailingAnchor.constraint(equalTo: subView.trailingAnchor),
                initialViewcontroller.view.topAnchor.constraint(equalTo: subView.topAnchor),
                initialViewcontroller.view.bottomAnchor.constraint(equalTo: subView.bottomAnchor)
            ])
            
            initialViewcontroller.didMove(toParent: self)
            
        }else{
            self.subView.isHidden = true
            self.audioMiniheight.constant = 0
            //self.heightconst.constant = 0
        }
    }
    
    @objc func showMiniView(){
        self.activityIndicator.stopAnimating()
        self.subView.isHidden = false
        self.audioMiniheight.constant = 60
        //self.heightconst.constant = 62
    }
    
    @objc func hideMiniView(){
        self.subView.isHidden = true
        self.audioMiniheight.constant = 0
        //self.heightconst.constant = 0
        AudioPlayerManager.shared.stop()
    }
    
    
    func loadStaticPageUrl() {
        /*
        Utility.shared.setUtiltyData(bundleName: "Sapphire")
        let utilityData = Utility.shared.utilityData
        let termsAndConditionsUrl = utilityData?.termsAndConditions ?? ""
        */
        
        if !permalink.starts(with: "https://") {
            permalink = "https://\(permalink)"
        }
        
        let termsAndConditionsUrl = permalink
        
        if !termsAndConditionsUrl.isEmpty {
            let link = URL(string: termsAndConditionsUrl)!
            let request = URLRequest(url: link)
            webView.load(request)
        }
        else {
            self.activityIndicator.stopAnimating()
            return
        }
    }
    
    /// staticPagescalledFunc : General Function
    /// - Returns: Void
    func staticPagescalledFunc(){
        Alamofire.request(self.appd.appBaseUrl + "getStaticPagedetails", method: .post, parameters: ["authToken":self.appd.authToken,"permalink":self.permalink,"lang_code":UserDefaults.standard.string(forKey: "LangChoose")!])
            .responseJSON { responds in
                
            debugPrint(responds)
            print(responds.result.value as Any)
            self.activityIndicator.stopAnimating()
                
            if let json = responds.result.value
            {
                let dictionary:NSDictionary = json as? NSDictionary ?? NSDictionary()
                
                if dictionary["code"] as? Int == 200
                {
                    let headerStr = "<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no'></header>"
                    let page_details:NSDictionary = dictionary["page_details"] as! NSDictionary
                    self.title = page_details["title"] as? String ?? ""
                    self.title = self.title?.replacingOccurrences(of: "&amp;", with: "&")
                    
                    let hexcolor = String(UIColor.textColor().accessibilityValue ?? "#ffffff")
                    
                    
                    if let con = page_details["content"] as? String{
                        if UIDevice.current.userInterfaceIdiom == .pad
                        {
                            let styles = "<html><head>"
                                + "<style type=\"text/css\">body{color: "+hexcolor+";font-size:24px;font-family:ROBOTO-REGULAR;}"
                                + "</style></head>"
                                + "<body>" + "</body></html>"
                            // + styles
                            self.webView.loadHTMLString(headerStr + con + styles, baseURL: nil)
                            
                            
                        }
                        else
                        {
                            let styles = "<html><head>"
                                + "<style type=\"text/css\">body{color: "+hexcolor+";font-size:16px;font-family:ROBOTO-REGULAR;}"
                                + "</style></head>"
                                + "<body>" + "</body></html>"
                            
                            self.webView.loadHTMLString(headerStr + con + styles, baseURL: nil)
                        }                            }
                    else{
                        self.webView.loadHTMLString("", baseURL: nil)
                    }
                }
            }
        }
    }
   
    func getTermsNConditions() {
        ApiGateway.shared.getStaticPageDetails(permalink: self.permalink) { _, _ in }
    }
}

