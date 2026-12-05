//
//  UploadWebkitView.swift
//  Sapphire
//
//  Created by Santanu on 19/11/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
import UIKit
import WebKit
import Alamofire
//import NVActivityIndicatorView
import SafariServices
//import NVActivityIndicatorView
class UploadWebkitView:UIViewController,ActionBarNavControllerDelegate, WKNavigationDelegate, WKUIDelegate

    {
    @IBOutlet weak var viewContentweb: UIView!
    let appD = UIApplication.shared.delegate as! AppDelegate
  //  @IBOutlet weak var webView: WKWebView!
    var activityIndicator:NVActivityIndicatorView!
    //  var navController:ActionBarNavController!
   var navController:ActionBarNavController! // var navController:UINavigationController!
    // NavigationbarButton
    var button2: UIBarButtonItem!
    var uploadUrl = ""
    
    var ok:String = "Ok"
    var cancel:String = "Cancel"
    var success:String = "Success"
    var msg:String = ""
    var alert = "Alert"
    var statusCode = 0
    var webView = WKWebView()
    
    override func viewDidLoad() {
//        let webConfiguration = WKWebViewConfiguration()
//        webView = WKWebView(frame: .zero, configuration: webConfiguration)
//        webView.uiDelegate = self
//        viewContentweb = webView
        
        
        // add navigation bar items
        self.navigationController?.navigationBar.isTranslucent = false
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
        self.navController = (self.navigationController as? ActionBarNavController)
        self.navController.actionBarDelegate = self
        self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
        
        button2 = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain,target: self , action: #selector(UploadContentViewController.dissmiss(_:)))
        navigationItem.setLeftBarButton(button2, animated: false)
        
     
        
        self.view.backgroundColor = UIColor.white
        
        self.webView.isOpaque = false
        self.webView.backgroundColor = UIColor.white
        
        self.webView.tintColor = UIColor.textColor()
        
       // self.title = "Upload Video"
        if let con = UserDefaults.standard.string(forKey: "upload_video")
        {
             self.title = con
        }else{
             self.title = "Upload Video"
        }
        //upload_video
      //  self.navController = self.navigationController //as? ActionBarNavController
        //       self.navController.actionBarDelegate = self
        self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
        
//        let contentController = WKUserContentController()
//        let scriptSource = ".button.style.backgroundColor = `blue`;"
//        let script = WKUserScript(source: scriptSource, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
//        contentController.addUserScript(script)
        
        let config = WKWebViewConfiguration()
     //   config.userContentController = contentController
        
//        webView = WKWebView(frame: self.view.frame, configuration: webConfiguration)
//
//
//       // webView = WKWebView(frame: self.view.frame)
//        self.view.addSubview(webView)
//      //  webView.contentMode = UIView.ContentMode.sca
        
        
        webView = WKWebView(frame: CGRect( x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height - 64 ), configuration: config)
        self.view.addSubview(webView)
        
        webView.navigationDelegate = self
        webView.uiDelegate = self
        
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.view.addSubview(self.activityIndicator)
        self.activityIndicator.startAnimating()
        
        webView.load(URLRequest(url: URL(string: uploadUrl )!))
        webView.allowsBackForwardNavigationGestures = true
       

        
        
        
        
        
    }
    
    var k = true
    

    /// dissmiss : for dismissal
    ///
    /// - Parameter sender: Any
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            //  self.dismiss(animated: false, completion: nil)
            
            if self.statusCode == 201{
                
                var yes:String = "Yes"
                var no:String = "No"
                
                if let con = UserDefaults.standard.string(forKey:"btn_ok"){
                    self.ok = con
                }
                if let con = UserDefaults.standard.string(forKey:"alert")
                {
                    self.alert = con
                }
                if let con = UserDefaults.standard.string(forKey:"upload_video_status_message")
                {
                    self.msg = con
                }
                if let con = UserDefaults.standard.string(forKey:"yes")
                {
                    yes = con
                }
                if let con = UserDefaults.standard.string(forKey:"no")
                {
                    no = con
                }
                
                
                let alertController = UIAlertController(title: self.alert, message: self.msg, preferredStyle: .alert)
                
                // Create the actions
                let okAction = UIAlertAction(title: yes, style: UIAlertAction.Style.default) {
                    UIAlertAction in
                    NSLog("OK Pressed")
                    self.appD.uploadVideoStatus = true
                    self.presentingViewController?.dismiss(animated: false, completion:nil)
                    
                }
                
                let cancelAction = UIAlertAction(title: no, style: UIAlertAction.Style.cancel) {
                    UIAlertAction in
                    NSLog("Cancel Pressed")
                }
                
                // Add the actions
                alertController.addAction(okAction)
                alertController.addAction(cancelAction)
                
                // Present the controller
                self.present(alertController, animated: true, completion: nil)
                
            }
            else{
                self.appD.uploadVideoStatus = true
                self.presentingViewController?.dismiss(animated: false, completion:nil)
            }
            
            
            
        })
        
    }
    
    func showAlertMessages(okTitle: String,title: String, msg: String,alertStatusCode: Int){
        
        
        let alertController = UIAlertController(title: title, message: msg, preferredStyle: .alert)
        
        // Create the actions
        let okAction = UIAlertAction(title: okTitle, style: UIAlertAction.Style.default) {
            UIAlertAction in
            NSLog("OK Pressed")
            
            if alertStatusCode == 200{
                self.presentingViewController?.dismiss(animated: false, completion:nil)
            }
            else if alertStatusCode == 202 {
                self.activityIndicator.startAnimating()
                self.webView.reload()
            }
            
            
        }
        
        // Add the actions
        alertController.addAction(okAction)
        //alertController.addAction(cancelAction)
        
        // Present the controller
        self.present(alertController, animated: true, completion: nil)
        
    }
    
    
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        

        
        
        let css = ".btn { background-color : #0cb9f2; color : #ffffff; border-color : #0cb9f2 }"
        
        let js = "var style = document.createElement('style'); style.innerHTML = '\(css)'; document.head.appendChild(style);"
        
        webView.evaluateJavaScript(js, completionHandler: nil)
        
         self.activityIndicator.stopAnimating()
        
    }
    override func viewWillAppear(_ animated: Bool) {
        
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        
        print(navigationAction.request)
    
        let _ = navigationAction.request.url?.scheme
        let _ = navigationAction.request.url?.host
        let jsonString = navigationAction.request.url?.fragment?.removingPercentEncoding
        let jsonDictionary = convertToDictionary(text: jsonString)
        
        
        
        if let jsonDictionary = jsonDictionary, let code = jsonDictionary["code"] as? Int, let message = jsonDictionary["msg"] as? String {
            //            firstNameField.text = firstName
            //            lastNameField.text = lastName
            
            
            
            if code == 200 {
                
                self.appD.uploadVideoStatus = true
                
                self.statusCode = code
                
                if let con = UserDefaults.standard.string(forKey:"btn_ok"){
                    self.ok = con
                }
                if let con = UserDefaults.standard.string(forKey:"success")
                {
                    self.alert = con
                }
                if let con = UserDefaults.standard.string(forKey:"upload_video_complete_msg")
                {
                    self.msg = con
                }
                self.showAlertMessages(okTitle: self.ok, title: self.alert, msg: self.msg, alertStatusCode: self.statusCode)
                
            }
            else if code == 201{
                
                self.statusCode = code
                
            }
            else if code == 202 {
                self.statusCode = code
                
                if let con = UserDefaults.standard.string(forKey:"btn_ok"){
                    self.ok = con
                }
                if let con = UserDefaults.standard.string(forKey:"alert")
                {
                    self.alert = con
                }
                if let con = UserDefaults.standard.string(forKey:"upload_video_cancel_msg")
                {
                    self.msg = con
                }
                self.showAlertMessages(okTitle: self.ok, title: self.alert, msg: self.msg, alertStatusCode: self.statusCode)
            }
            
            print(code)
            print(message)
        }
        
        decisionHandler(.allow)
        
    }
    
    // Ref: http://stackoverflow.com/a/30480777
    func convertToDictionary(text: String?) -> [String: Any]? {
        
        guard let text = text else {
            return [:]
        }
        if let data = text.data(using: .utf8) {
            do {
                return try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
            } catch {
                print(error.localizedDescription)
            }
        }
        return nil
    }
    
    
}
