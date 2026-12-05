//
//  FilterAndSortByTest.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 24/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//


import XCTest
import UIKit

class FilterAndSortByTest: XCTestCase {
    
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
    
    
    
   
    func testGetFilterDetailsApi(){
        self.getFilterDetailsFunc(["authToken": "25e74a5c88d19c4b57c8138bf47abdf7", "lang_code":"en"], url: "https://mobplay.muvi.com/rest/" + "getFilterDetails") { (succeeded: Bool, msg: String) -> () in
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
    
    
    func getFilterDetailsFunc(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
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
