//
//  SapphireTests.swift
//  SapphireTests
//
//  Created by Santanu on 18/09/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import XCTest
import UIKit
//@testable import Sapphire

class SapphireTests: XCTestCase {
    
    var status = 0
    var contentName = ""
    var categoryId = ""
    var bannerImage = ""
    var posterImage = ""
    var contentDescription = ""
    var uploadCOntentType = 0
    var userID = ""
    var statusCode = 0
    
    // var controllerUnderTest = Controller()
    
    override func setUp() {
        super.setUp()
        // Put setup code here. This method is called before the invocation of each test method in the class.
        //self.controllerUnderTest = Controller()
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    //    func testGetContentListAPI() {
    //        // This is an example of a functional test case.
    //        // Use XCTAssert and related functions to verify your tests produce the correct results.
    //        var data = Storage.retrieve("data.json", from: .caches, as: Data())
    //        do{
    //            let json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
    //            self.status = json!["status"] as? Int ?? 0
    //        }
    //        catch{
    //
    //        }
    //
    //
    //        XCTAssertEqual(self.status, 200, "Tested")
    
    //        self.getContentList(["permalink": "movie", "authToken": "25e74a5c88d19c4b57c8138bf47abdf7","offset": "10", "limit":"1","genre":"","orderby":"","uploaded_content_type":"0", "lang_code":"en"], url: "https://mobplay.muvi.com/rest/" + "getContentList") { (succeeded: Bool, msg: String,_ data:[ContentX],itemC:Int) -> () in
    //            DispatchQueue.main.async(execute: { () -> Void in
    //    }
    
//    func testPerformanceExample() {
//        // This is an example of a performance test case.
//        self.measure {
//            // Put the code you want to measure the time of here.
//        }
  //  }    
}
