//
//  VideocardUnitTest.swift
//  MUVI-iOS
//
//  Created by Muvi on 11/11/19.
//  Copyright © 2019 Muvi. All rights reserved.
//


import XCTest
import UIKit
class VideocardUnitTest: XCTestCase {
    
    var status = 0
    var has_video_card = 0
    var statusCode = 0
    
    override func setUp() {
        super.setUp()
        
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    
    
    
    func testVideoCardsAvailableAPI() {
        
        let testBundle = Bundle(for: type(of: self))
        
        let path = testBundle.path(forResource: "getVideocardAvalable", ofType: "json")
        
        do{
            
            let data = try Data(contentsOf: URL(fileURLWithPath: path!), options: .alwaysMapped)
            
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            self.statusCode = json!["has_video_card"] as? Int ?? 0
            
        }
            
        catch
            
        {
            
            print(error)
            
        }
        
        self.getContentDetails(["authToken": "e7210e52c3e88f97bffa007f005dbdd7","content_uniq_id":"96db9d2be52cfd9a9c05cadb4e6f763f","stream_uniq_id" : "bfaa6d65729fb29af63f56831dc2d51e","lang_code": "en"], url: "https://api.edocent.com/rest/" + "getVideoDetails") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    XCTAssertEqual(self.statusCode, 200, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    
    
    func getContentDetails(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["content_uniq_id"], forHTTPHeaderField: "content_uniq_id")
        request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        let task = session.dataTask(with: request, completionHandler:{ data,responds, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            
            do
            {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                self.statusCode = json["has_video_card"] as? Int ?? 0
                
                if self.statusCode != 1
                {
                    postCompleted(false, json["has_video_card"] as? String ?? "")
                }
                else{
                    
                    
                    
                    postCompleted(true,json["has_video_card"] as? String ?? "")
                }
            }catch
            {
                postCompleted(false, json["has_video_card"] as? String ?? "")
            }
            
        })
        task.resume()
    }
    
    func testVideoCardsAPI() {
        
        let testBundle = Bundle(for: type(of: self))
        
        let path = testBundle.path(forResource: "getVideoCardsInfo", ofType: "json")
        
        do{
            
            let data = try Data(contentsOf: URL(fileURLWithPath: path!), options: .alwaysMapped)
            
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            self.statusCode = json!["code"] as? Int ?? 0
            
        }
            
        catch
            
        {
            
            print(error)
            
        }
        self.getVideoCards(["authToken": "e7210e52c3e88f97bffa007f005dbdd7","stream_uniq_id" : "bfaa6d65729fb29af63f56831dc2d51e","lang_code": "en"], url: "https://api.edocent.com/rest/" + "getVideoCards") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    XCTAssertEqual(self.statusCode, 200, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    
    func getVideoCards(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        let task = session.dataTask(with: request, completionHandler:{ data,responds, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            
            do
            {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                self.statusCode = json["code"] as? Int ?? 0
                
                if self.statusCode != 200
                {
                    postCompleted(false, json["msg"] as? String ?? "")
                }
                else{
                    
                    
                    
                    postCompleted(true,json["status"] as? String ?? "")
                }
            }catch
            {
                postCompleted(false, json["msg"] as? String ?? "")
            }
            
        })
        task.resume()
    }
    
}
