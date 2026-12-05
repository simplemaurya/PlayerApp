//
//  PrivacyPolicy.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 15/09/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit
import Alamofire
import WebKit

protocol SpyDelegate {
    func didFindWeaponOfMassDestruction(found : Bool, index:Int)
}

class PrivacyPolicy: UIViewController{
    
    @IBOutlet weak var okButton: UIButton!
    @IBOutlet weak var webView: WKWebView!
    var index:Int = 0
    var delegate : SpyDelegate?
    var permalink:String?
    var tileName:String = ""
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    var activityIndicator:NVActivityIndicatorView!
    
    override func viewDidLoad() {
        self.view.backgroundColor =  UIColor.appbackgroundColor()
        self.webView.isOpaque = false
        self.webView.backgroundColor = .clear
        //self.webView.tintColor = UIColor.textColor()
        self.okButton.backgroundColor = UIColor.buttonColor()
        self.okButton.setTitleColor(UIColor.buttonTextColor(), for: .normal)
        //self.staticPagescalledFunc()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(activityIndicator)
        self.webView.navigationDelegate = self
        
        //if UserDefaults.standard.string(forKey: "nodeValue") ?? "" != ""{
        //    self.activityIndicator.startAnimating()
        //}
        
        self.webView.isHidden = true
        self.activityIndicator.startAnimating()
        self.loadStaticPageUrl()
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func btnOk(_ sender: Any) {
        dismiss(animated: true, completion: nil)
    }
    
    func loadStaticPageUrl() {
        Utility.shared.setUtiltyData(bundleName: "Sapphire")
        let utilityData = Utility.shared.utilityData
        
        var urlString = ""
        if self.permalink == "terms-conditions" {
            urlString = utilityData?.termsAndConditions ?? ""
        }
        else if self.permalink == "privacy-policy" {
            urlString = utilityData?.privacyPolicy ?? ""
        }
      
        //let urls = UserDefaults.standard.string(forKey: "nodeValue") ?? ""
        
        if !urlString.isEmpty {
            let link = URL(string: urlString)!
            let request = URLRequest(url: link)
            webView.load(request)
        }
        else {
            self.activityIndicator.stopAnimating()
        }
    }
    
    /// staticPagescalledFunc : General Function
    /// - Returns: Void
    func staticPagescalledFunc() {
        Alamofire.request(self.appd.appBaseUrl + "getStaticPagedetails", method: .post, parameters: ["authToken":self.appd.authToken,"permalink":self.permalink,"lang_code":UserDefaults.standard.string(forKey: "LangChoose")!])
            .responseJSON { responds in
                
            debugPrint(responds)
            print(responds.result.value as Any)
            self.activityIndicator.stopAnimating()
            
            if let json = responds.result.value {
                let dictionary:NSDictionary = json as? NSDictionary ?? NSDictionary()
                let headerStr = "<header><meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no'></header>"
                
                if dictionary["code"] as? Int == 200 {
                    let hexcolor = String(UIColor.textColor().accessibilityValue ?? "#000000")
                    let page_details:NSDictionary = dictionary["page_details"] as! NSDictionary
                    
                    if let con = page_details["content"] as? String {
                        if UIDevice.current.userInterfaceIdiom == .pad {
                            let styles = "<html><head>"
                                + "<style type=\"text/css\">body{color: "+hexcolor+";font-size:24px;font-family:ROBOTO-REGULAR;}"
                                + "</style></head>"
                                + "<body>" + "</body></html>"
                            // + styles
                            self.webView.loadHTMLString(headerStr + con + styles, baseURL: nil)
                        }
                        else {
                            let styles = "<html><head>"
                                + "<style type=\"text/css\">body{color: "+hexcolor+";font-size:16px;font-family:ROBOTO-REGULAR;}"
                                + "</style></head>"
                                + "<body>" + "</body></html>"
                            
                            self.webView.loadHTMLString(headerStr + con + styles, baseURL: nil)
                        }
                    }
                    else{
                        self.webView.loadHTMLString("", baseURL: nil)
                    }
                }
            }
        }
    }
}

extension PrivacyPolicy: WKNavigationDelegate{
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        self.webView.isHidden = false
        activityIndicator.stopAnimating()
        
        let fontSize: String = ""
        let changeColor: String = "addCSSRule('html', 'color: #784128;')"
        //  webView.stringByEvaluatingJavaScript(fromString: setTextSizeRule)
        webView.evaluateJavaScript(changeColor, completionHandler: nil)
        
        
        let jsString: String = "document.getElementsByTagName('body')[0].style.webkitTextSizeAdjust= '\((fontSize as NSString).integerValue)%%'"
        webView.evaluateJavaScript(jsString, completionHandler: nil)
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        self.webView.isHidden = false
        activityIndicator.stopAnimating()
    }
}
