//
//  RefisterUserTest.swift
//  SapphireTests
//
//  Created by Muvi on 29/11/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import XCTest
import UIKit
class RegisterUserTest : XCTestCase{
    // var controllerUnderTest = Controller()
    var status = 0
    var passowrd = ""
    var emailID = ""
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
    func testRgisterFormVallidation(){
        
        //XCTAssert(true)
        
        self.setMockDataForRegisterUser()
        
        XCTAssertNotNil(self.emailID) //mandatory
        let result:Bool = self.validateEmail(emailID)
        XCTAssertTrue(result)
        XCTAssertNotNil(self.passowrd)
        XCTAssertTrue(self.passowrd.count >= 6)//mandatory
        
    }
    func setMockDataForRegisterUser(){
        self.passowrd = "123456"
        self.emailID = "abc@mvrht.net"
    }
    
    func testLoginAPI() {
        
        let testBundle = Bundle(for: type(of: self))
        
        let path = testBundle.path(forResource: "getRegisterUser", ofType: "json")
        
        do{
            
            let data = try Data(contentsOf: URL(fileURLWithPath: path!), options: .alwaysMapped)
            
            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            
            self.statusCode = json!["code"] as? Int ?? 0
            
        }
            
        catch
            
        {
            
            print(error)
            
        }
        
        self.loginApi(["authToken": "25e74a5c88d19c4b57c8138bf47abdf7","email": "abc@mvrht.net", "password":"123456","name":"abc","google_id":"189182gfghfgfhgghku8","device_type":"2", "device_id":"2345678904567890uujj"], url: "https://mobplay.muvi.com/rest/" + "registerUser") { (succeeded: Bool, msg: String) -> () in
            DispatchQueue.main.async(execute: { () -> Void in
                if succeeded
                {
                    XCTAssertEqual(self.status, self.statusCode, "Passed")
                }
                else
                {
                    print("Failure")
                }
            })
        }
    }
    func loginApi(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["abc@mvrht.net"], forHTTPHeaderField: "email")
        request.setValue(params["123456"], forHTTPHeaderField: "password")
        request.setValue(params["abc"], forHTTPHeaderField: "name")
        request.setValue("google_id", forHTTPHeaderField: "189182gfghfgfhgghku8")
        request.setValue(params["device_type"], forHTTPHeaderField: "2")
        request.setValue(params["device_id"], forHTTPHeaderField: "2345678904567890uujj")
        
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
    /// validateEmail : For Validating Email
    /// - Parameter _ enteredEmail: Allows String
    /// - Returns: Bool
    func validateEmail(_ enteredEmail:String) -> Bool
    {
        let emailFormat = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailFormat)
        return emailPredicate.evaluate(with: enteredEmail)
    }
}
