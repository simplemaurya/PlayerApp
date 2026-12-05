//
//  GetLastSeenApiTest.swift
//  SapphireTests
//
//  Created by Muvi on 08/03/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import XCTest
import UIKit
class GetLastSeenApiTest: XCTestCase {
    
    var status = 0
    
    var statusCode = 0
    var followStatus = 0
    
    override func setUp() {
        super.setUp()
        
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    func testisRegistrationEnabledApi(){
        self.isRegistrationEnabled(["authToken": "9462e89ddc753f43718684e1b0e0d755","user_id": "21551","movie_uniq_id": "aab0120aa32bab656570805db38891c8","lang_code": "en","country": "IN"], url: "http://www.edocent.com/rest/" + "getLastSeenDetails") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    XCTAssertEqual(self.followStatus, 1, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    
    
    func isRegistrationEnabled(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["movie_uniq_id"], forHTTPHeaderField: "movie_uniq_id")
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
                //self.followStatus = json["isFollow"]as? Int ?? 0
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
