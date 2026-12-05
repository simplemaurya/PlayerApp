//
//  PasswordValidationTest.swift
//  SapphireTests
//
//  Created by muvi Automation on 26/11/2018.
//  Copyright © 2018 Muvi. All rights reserved.
//

import XCTest
import UIKit
//@testable import Sapphire

class PasswordValidationTest: XCTestCase {
    
    var status = 0
    var passowrd = ""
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
    func testPasswordVallidation(){
        
        //XCTAssert(true)
        self.setMockDataForValidatePassword()
        XCTAssertNotNil(self.passowrd)
        XCTAssertTrue(self.passowrd.count >= 6)//mandatory
       
    }
    func setMockDataForValidatePassword(){
       self.passowrd = "123456"
    }
}
