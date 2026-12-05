//
//  Html5VideoPlayer.swift
//  vishwammedia
//
//  Created by Muvi Entertainment on 14/10/16.
//  Copyright © 2016 Arun. All rights reserved.
//

import Foundation
import UIKit
import WebKit

class Html5VideoPlayer: UIViewController,UIGestureRecognizerDelegate {
    
    // Outlet for Player web View
    @IBOutlet weak var playerWebView: WKWebView!
    // movie url string
    var movieUrl:String!
    // toogle value
    var toogleB:Bool = true
    // Navigation title
    var titleNav:String!
    // appdeligate
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    // activity indicator
    var activityIndicator:NVActivityIndicatorView!
    override var prefersStatusBarHidden : Bool {
        
        return false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        self.navigationController?.navigationBar.barTintColor = UIColor.navBarColor()
        self.navigationController?.navigationBar.isTranslucent = false
    }
    
    override func viewDidLoad() {
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
       activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        self.activityIndicator.startAnimating()
        self.view.addSubview(activityIndicator)
        playerWebView.navigationDelegate = self
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        let webConfiguration = WKWebViewConfiguration()
        webConfiguration.allowsInlineMediaPlayback = true
        webConfiguration.mediaTypesRequiringUserActionForPlayback = []
       
       
        if self.movieUrl.hasPrefix("https:") || self.movieUrl.hasPrefix("http:"){
            playerWebView.load(URLRequest(url: URL(string: self.movieUrl + "?playsinline=1")!))
            //self.playerWebView.backgroundColor = UIColor.clear
            self.playerWebView.isOpaque = false
            self.activityIndicator.stopAnimating()
            
        }else{
            playerWebView.load(URLRequest(url: URL(string: "https:" + self.movieUrl + "?playsinline=1")!))
            //self.playerWebView.backgroundColor = UIColor.clear
            self.playerWebView.isOpaque = false
           
        }
        
        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(Html5VideoPlayer.toggle(_:)))
        tapRecognizer.delegate = self
        tapRecognizer.numberOfTapsRequired = 1
        self.playerWebView.addGestureRecognizer(tapRecognizer)
        
        print("my url \(self.movieUrl)")
        
        let imageViewRight:UIButton = UIButton()
        imageViewRight.frame = CGRect(x: 0, y: 15, width: 20, height: 20)
        let rightImage:UIImage = UIImage(named: "back_icon")!
        imageViewRight.setBackgroundImage(rightImage, for: UIControl.State())
        
        imageViewRight.addTarget(self, action: #selector(Html5VideoPlayer.backButtonPressed as (Html5VideoPlayer) -> () -> ()), for: .touchUpInside)
        let rightItem:UIBarButtonItem = UIBarButtonItem()
        rightItem.customView = imageViewRight
        //var buttons : NSArray = [rightItem, barButton]
        self.navigationItem.leftBarButtonItem = rightItem
        
        URLCache.shared.removeAllCachedResponses()
        URLCache.shared.diskCapacity = 0
        URLCache.shared.memoryCapacity = 0
        //code for AOD+VOD Testing branch
        self.playerWebView.backgroundColor = UIColor.black
        self.view.backgroundColor = UIColor.black
       
        
    }
    
    @objc func backButtonPressed()
    {
        self.dismiss(animated: false, completion: nil)
    }
    
    func closeUI(_ sender:Notification)  {
       
    }
    
    
    func backButtonPressed(_ sender:AnyObject)
    {
        self.dismiss(animated: false, completion: nil)
        
        
    }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    /// toggle : toggle function
    ///
    /// - Parameter sender: AnyObject
    @objc func toggle(_ sender:AnyObject) {
        print("Touched")
        if toogleB == true {
            print("1")
            toogleB = false
            navigationController?.setNavigationBarHidden(true, animated: false) //or animated: false
            return
            
        }
        else
            
        {
            print("2")
            
            toogleB = true
            navigationController?.setNavigationBarHidden(false, animated: true)
            return
        }
    }
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        
        // NSLog("Touched")
        //self.toggle()
    }
    override func canAutoRotate() -> Bool {
        return true
    }
    
}
extension Html5VideoPlayer: WKNavigationDelegate{
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let fontSize: String = ""
        let changeColor: String = "addCSSRule('html', 'color: #784128;')"
        //  webView.stringByEvaluatingJavaScript(fromString: setTextSizeRule)
        webView.evaluateJavaScript(changeColor, completionHandler: nil)
        
        
        let jsString: String = "document.getElementsByTagName('body')[0].style.webkitTextSizeAdjust= '\((fontSize as NSString).integerValue)%%'"
        webView.evaluateJavaScript(jsString, completionHandler: nil)
    }
}
