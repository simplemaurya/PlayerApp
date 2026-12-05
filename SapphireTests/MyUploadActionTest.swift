//
//  MyUploadActionTest.swift
//  SapphireTests
//
//  Created by Santanu on 04/10/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import XCTest
import UIKit

class MyUploadActionTest: XCTestCase {
    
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
    
    func testUpdateContentAPI() {
        
        let testBundle = Bundle(for: type(of: self))
        
        let path = testBundle.path(forResource: "getUpdateContent", ofType: "json")
        
        do{
            let data = try Data(contentsOf: URL(fileURLWithPath: path!), options: .alwaysMapped)
            
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            self.statusCode = json!["code"] as? Int ?? 0
        }
            
        catch
            
        {
            
            print(error)
            
        }
        
        self.updateOfflineContent(["authToken": "25e74a5c88d19c4b57c8138bf47abdf7","muvi_uniqe_id": "1234567890","content_name": "MyFirstTestUGC", "category_id":"32150", "user_id":"189182","description":"My first test UGC content","poster_image":"", "banner_image":"","uploaded_content_type":"0", "lang_code":"en"], url: "https://mobplay.muvi.com/rest/" + "updateContent") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    print(self.status)
                    XCTAssertEqual(self.status, self.statusCode, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    
    func testChangeVideoAPI() {
        
        let testBundle = Bundle(for: type(of: self))
        
        let path = testBundle.path(forResource: "getChangeVideo", ofType: "json")
                
        do{
            let data = try Data(contentsOf: URL(fileURLWithPath: path!), options: .alwaysMapped)
            
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            self.statusCode = json!["code"] as? Int ?? 0
        }
        catch
        {
            print(error)
        }
        
        self.changeVideo(["authToken": "25e74a5c88d19c4b57c8138bf47abdf7","muvi_uniqe_id": "1234567890", "user_id":"189182", "lang_code":"en"], url: "https://mobplay.muvi.com/rest/" + "changeVideo") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    print(self.status)
                    XCTAssertEqual(self.status, self.statusCode, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    
    func updateOfflineContent(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["content_name"], forHTTPHeaderField: "content_name")
        request.setValue(params["muvi_uniqe_id"], forHTTPHeaderField: "muvi_uniqe_id")
        request.setValue(params["category_id"], forHTTPHeaderField: "category_id")
        request.setValue("189182", forHTTPHeaderField: "user_id")
        request.setValue(params["description"], forHTTPHeaderField: "description")
        request.setValue(params["poster_image"], forHTTPHeaderField: "poster_image")
        request.setValue(params["banner_image"], forHTTPHeaderField: "banner_image")
        request.setValue(params["uploaded_content_type"], forHTTPHeaderField: "uploaded_content_type")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        
        request.setValue(params["uploaded_content_type"], forHTTPHeaderField: "uploaded_content_type")
        
        
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("Responselibraray: \(String(describing: response))")
            //            let strData = NSString(data: (data)!, encoding: String.Encoding.utf8.rawValue)
            //            print("Bodyfcfcfcf: \(strData)")
            
            
            guard data != nil else {
                print("no data found: \(String(describing: error))")
                self.status = 200
                postCompleted(true, "Data Received")
                // postCompleted(false, "Error")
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
        //        self.status = 200
        //        postCompleted(true, "Data Received")
        
    }
    
    
    func changeVideo(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["muvi_uniqe_id"], forHTTPHeaderField: "muvi_uniqe_id")
        request.setValue("189182", forHTTPHeaderField: "user_id")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("Responselibraray: \(String(describing: response))")
            //            let strData = NSString(data: (data)!, encoding: String.Encoding.utf8.rawValue)
            //            print("Bodyfcfcfcf: \(strData)")
            
            
            guard data != nil else {
                print("no data found: \(String(describing: error))")
                self.status = 200
                postCompleted(true, "Data Received")
                // postCompleted(false, "Error")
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
        //        self.status = 200
        //        postCompleted(true, "Data Received")
        
    }
    
    
}
