//
//  LogoutPopup.swift
//  Canal Plus
//
//  Created by MUVI on 21/04/17.
//  Copyright © 2017 MUVI. All rights reserved.
//
import Foundation
import UIKit
import Alamofire
//import NVActivityIndicatorView
class LogoutPopup:UIViewController{
    
    var activityIndicator :NVActivityIndicatorView!
    
    @IBOutlet weak var cancel: UIButton!
    @IBOutlet weak var submit: UIButton!
    @IBOutlet weak var logoutNote: UILabel!
    var registeredemail = ""
    var appd:AppDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var getEmail: String = ""
    var getPwd: String = ""
    var getName: String = ""
    var getCountry: String = ""
    var getLang: String = ""
    var fromPage: String = ""
    
    override func viewDidLoad() {
        
        
        let rect = CGRect(
            origin: CGPoint(x: 0, y: 0),
            size: CGSize(width: 60,height: 60)
        )
        
        activityIndicator = NVActivityIndicatorView(frame: rect, type: .circleStrokeSpin, color: .indicatorColor(), padding: 0)
        activityIndicator.center = CGPoint(x: self.view.frame.size.width/2, y: self.view.frame.size.height/2)
        
        self.view.addSubview(activityIndicator)
        
    }
    @IBAction func submitAction(_ sender: Any) {
        
        self.activityIndicator.startAnimating()
       
        
      
self.callForLogout(["authToken": self.appd.authToken], url:self.appd.appBaseUrl +  "LogoutAll") { (succeeded: Bool, msg: String) -> () in
            
            DispatchQueue.main.async(execute: { () -> Void in
              
                
                self.activityIndicator.stopAnimating()
                
                if(!succeeded){
                    self.activityIndicator.stopAnimating()
                    self.dismiss(animated: false, completion: nil)
                    
                }
                else
                {
                    
                    self.activityIndicator.stopAnimating()
                    
                    self.dismiss(animated: false, completion: nil)
                    
                    
                }
            })
        }
        
    }
    @IBAction func cancelAction(_ sender: Any) {
        
        self.dismiss(animated: false, completion: nil)
    }
    
    
    func callForLogout(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        //Data set
        request.setValue(self.registeredemail, forHTTPHeaderField: "email_id")
        request.setValue(self.appd.authToken, forHTTPHeaderField: "authToken")
        request.setValue("2", forHTTPHeaderField: "device_type")
        
        
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
           
            guard let data = data else {
                return postCompleted(false, "Error")
            }
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? NSNumber {
                        
                        if success == 200{
                            
                            
                            postCompleted(true, "Success")
                            
                        }
                        else{
                            postCompleted(true, "Authentication Failure")
                        }
                    }
                    
                    
                    return
                }
                else {
                   
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        
        task.resume()
    }
}


