//
//  IsRegistrationEnableStatusTest.swift
//  SapphireTests
//
//  Created by rasbor on 21/01/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import XCTest
import UIKit
class IsRegistrationEnableStatusTest: XCTestCase {
    
    var status = 0
   
    var statusCode = 0
    
    override func setUp() {
        super.setUp()
        
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    
    
    
    func testisRegistrationEnabledApi(){
        self.isRegistrationEnabled(["authToken": "25e74a5c88d19c4b57c8138bf47abdf7"], url: "https://mobplay.muvi.com/rest/" + "isRegistrationEnabled") { (succeeded: Bool, msg: String) -> () in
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
    
    
    func isRegistrationEnabled(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        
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
