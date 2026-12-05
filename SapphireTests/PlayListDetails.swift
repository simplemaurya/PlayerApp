//
//  PlayListDetails.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 24/01/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
import XCTest
import UIKit
class PlayListDetails: XCTestCase {
    
    var status = 0
    var is_Playlist = "0"
    var statusCode = 0
    
    override func setUp() {
        super.setUp()
        
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    
    
    
    func testplayListDetailsAvailableAPI() {
        
        let testBundle = Bundle(for: type(of: self))
        
        let path = testBundle.path(forResource: "playListDetails", ofType: "json")
        
        do{
            
            let data = try Data(contentsOf: URL(fileURLWithPath: path!), options: .alwaysMapped)
            
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            self.statusCode = json!["code"] as? Int ?? 0
            
        }
            
        catch
            
        {
            
            print(error)
            
        }
        
        self.getContentDetails(["authToken": "05292b643417895b82f6f82e207e5c82","permalink":"aod","result_type" : "2","offset": "1", "limit": "10","orderby":"releasedate","lang_code": "en"], url: "https://api.muvi.com/rest/" + "getContentList") { (succeeded: Bool, msg: String) -> () in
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
        request.setValue(params["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(params["result_type"], forHTTPHeaderField: "result_type")
        request.setValue(params["offset"], forHTTPHeaderField: "offset")
        request.setValue(params["limit"], forHTTPHeaderField: "limit")
        request.setValue(params["orderby"], forHTTPHeaderField: "orderby")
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
                
                
                self.statusCode = json["status"] as? Int ?? 0
                
                if self.statusCode != 1
                {
                    postCompleted(false, json["status"] as? String ?? "")
                }
                else{
                    
                    
                    
                    postCompleted(true,json["status"] as? String ?? "")
                }
            }catch
            {
                postCompleted(false, json["status"] as? String ?? "")
            }
            
        })
        task.resume()
    }
    
    func testVideoCardsAPI() {
        
        let testBundle = Bundle(for: type(of: self))
        
        let path = testBundle.path(forResource: "playListDetails", ofType: "json")
        
        do{
            
            let data = try Data(contentsOf: URL(fileURLWithPath: path!), options: .alwaysMapped)
            
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            self.statusCode = json!["code"] as? Int ?? 0
            
        }
            
        catch
            
        {
            
            print(error)
            
        }
        self.getVideoCards(["authToken": "05292b643417895b82f6f82e207e5c82","playlist_id" : "3312","lang_code": "en"], url: "https://api.muvi.com/rest/" + "playListDetails") { (succeeded: Bool, msg: String) -> () in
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
        request.setValue(params["playlist_id"], forHTTPHeaderField: "playlist_id")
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
                    
                    
                    
                    postCompleted(true,json["code"] as? String ?? "")
                }
            }catch
            {
                postCompleted(false, json["msg"] as? String ?? "")
            }
            
        })
        task.resume()
    }
    
}
