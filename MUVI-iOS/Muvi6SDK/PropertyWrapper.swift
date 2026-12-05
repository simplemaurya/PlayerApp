//
//  PropertyWrapper.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 31/03/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation
@propertyWrapper
public struct NonNullString<Value: StringProtocol> : Codable {
    var value: Value?

    public init(wrappedValue value: Value?) {
        self.value = value
    }
    
    public var wrappedValue: Value? {
        didSet {
            if self.wrappedValue == nil {
                self.wrappedValue = ""
            }
        }
    }
    public init(from decoder: Decoder) throws {
        
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            wrappedValue = ""
        } else {
            let string = try container.decode(String.self)
            wrappedValue = (string as! Value)
        }
    }
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        if let value = wrappedValue {
            try container.encode("\(value)")
        } else {
            try container.encodeNil()
        }
    }

}
