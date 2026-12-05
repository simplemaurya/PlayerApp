//
//  MyUploadTests.swift
//  SapphireTests
//
//  Created by Santanu on 04/10/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import XCTest
import UIKit

class MyUploadTests: XCTestCase {
    
    var status = 0
    var contentName = ""
    var categoryId = ""
    var bannerImage = ""
    var posterImage = ""
    var contentDescription = ""
    var uploadCOntentType = 0
    var userID = ""
    var statusCode = 0
    
    override func setUp() {
        super.setUp()
        // Put setup code here. This method is called before the invocation of each test method in the class.
        //self.controllerUnderTest = Controller()
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    func testGetContentListAPI() {
        self.getContentList(["permalink": "movie", "authToken": "25e74a5c88d19c4b57c8138bf47abdf7","offset": "10", "limit":"1","genre":"","orderby":"","uploaded_content_type":"0", "lang_code":"en", "user_id": "189182"], url: "https://mobplay.muvi.com/rest/" + "getContentList") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    XCTAssertEqual(self.status, 200, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    
    func testCategoryListAPI(){
        self.getCategoryList(["authToken": "25e74a5c88d19c4b57c8138bf47abdf7", "lang_code":"en"], url: "https://mobplay.muvi.com/rest/" + "getCategoryList") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    XCTAssertEqual(self.status, 200, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    
    func getContentList(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(params["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(params["limit"], forHTTPHeaderField: "limit")
        request.setValue(params["offset"], forHTTPHeaderField: "offset")
        request.setValue(params["orderby"], forHTTPHeaderField: "orderby")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue("189182", forHTTPHeaderField: "user_id")
        request.setValue(params["uploaded_content_type"], forHTTPHeaderField: "uploaded_content_type")
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("Responselibraray: \(String(describing: response))")
            //            let strData = NSString(data: (data)!, encoding: String.Encoding.utf8.rawValue)
            //            print("Bodyfcfcfcf: \(strData)")
            
            
            guard data != nil else {
                print("no data found: \(String(describing: error))")
                postCompleted(false, "Error")
                return
            }
            guard let d = data else
            {
                return postCompleted(false, "Error")
                
                
            }
            var err: NSError?
            
            var json:NSDictionary!
            do {
                json =  try! JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
            }
            catch {
                // report error
            }
            
            
            
            // Did the JSONObjectWithData constructor return an error? If so, log the error to the console
            if(err != nil) {
                print(err!.localizedDescription)
                let jsonStr = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
                print("Error could not parse JSON: '\(String(describing: jsonStr))'")
                postCompleted(false, "Error")
            }
            else {
                // The JSONObjectWithData constructor didn't return an error. But, we should still
                // check and make sure that json has a value using option@objc al binding.
                if let parseJSON = json {
                    //NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    self.status = json!["status"] as? Int ?? 0
                    
                    postCompleted(true, "Data Received")
                    // }
                    
                    
                    return
                }
                else {
                    // Woa, okay the json object was nil, something went worng. Maybe the server isn't running?
                    let jsonStr = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
                    print("Error could not parse JSON: \(String(describing: jsonStr))")
                    postCompleted(false, "Error")
                    NSLog("5")
                }
            }
        })
        
        task.resume()
        
    }
    func getCategoryList(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(params["content_flag"],forHTTPHeaderField: "content_flag")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("Responselibraray: \(String(describing: response))")
            //            let strData = NSString(data: (data)!, encoding: String.Encoding.utf8.rawValue)
            //            print("Bodyfcfcfcf: \(strData)")
            
            
            guard data != nil else {
                print("no data found: \(String(describing: error))")
                postCompleted(false, "Error")
                return
            }
            guard let d = data else
            {
                return postCompleted(false, "Error")
                
                
            }
            var err: NSError?
            
            var json:NSDictionary!
            do {
                json =  try! JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
            }
            catch {
                // report error
            }
            
            
            
            // Did the JSONObjectWithData constructor return an error? If so, log the error to the console
            if(err != nil) {
                print(err!.localizedDescription)
                let jsonStr = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
                print("Error could not parse JSON: '\(String(describing: jsonStr))'")
                postCompleted(false, "Error")
            }
            else {
                // The JSONObjectWithData constructor didn't return an error. But, we should still
                // check and make sure that json has a value using option@objc al binding.
                if let parseJSON = json {
                    //NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    self.status = json!["code"] as? Int ?? 0
                    
                    postCompleted(true, "Data Received")
                    // }
                    
                    
                    return
                }
                else {
                    // Woa, okay the json object was nil, something went worng. Maybe the server isn't running?
                    let jsonStr = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
                    print("Error could not parse JSON: \(String(describing: jsonStr))")
                    postCompleted(false, "Error")
                    NSLog("5")
                }
            }
        })
        
        task.resume()
        
    }
    
}
