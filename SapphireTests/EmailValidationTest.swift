//
//  EmailValidationTest.swift
//  SapphireTests
//
//  Created by rasbor on 21/01/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import XCTest
import UIKit
class EmailValidationTest: XCTestCase {
    
    var status = 0
    var email = ""
    var statusCode = 0
    
    
    override func setUp() {
        //super.setUp()
        // Put setup code here. This method is called before the invocation of each test method in the class.
        
        
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    func testPasswordVallidation(){
        
        //XCTAssert(true)
        email = "abc@gmail.com"
        XCTAssertNotNil(self.email)
        XCTAssertTrue(validateEmail(self.email))//mandatory
        
    }
    
}
