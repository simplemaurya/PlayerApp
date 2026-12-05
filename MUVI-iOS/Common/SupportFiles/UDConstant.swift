//
//  UDConstant.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 26/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation

class UDConstant{
    
    
    static let defaults = UserDefaults.standard
    
    
    //MARK: ALL GETTER FUNCTION
    public static func getIntFromDefaults(key:String) -> Int{
        return defaults.integer(forKey: key)
    }
    public static func getFloatFromDefaults(key:String) -> Float{
        return defaults.float(forKey: key)
    }
    public static func getDoubleFromDefaults(key:String) -> Double{
        return defaults.double(forKey: key)
    }
    public static func getBoolFromDefaults(key:String) -> Bool{
        return defaults.bool(forKey: key)
    }
    public static func getStringFromDefaults(key:String) -> String{
        return defaults.string(forKey: key) ?? ""
    }
    public static func getObjectFromDefaults(key:String) -> Any{
        return defaults.object(forKey: key)
    }
    
    
    //MARK: ALL SETTER FUNCTION
    
    public static func setIntFromDefaults(key:String, value:Int){
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }
    public static func setFloatFromDefaults(key:String, value:Float){
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }
    public static func setDoubleFromDefaults(key:String, value:Float){
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }
    public static func setBoolFromDefaults(key:String, value:Bool){
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }
    public static func setStringFromDefaults(key:String, value:String) {
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }
    
    //MARK: ALL DELETE FUNCTIONS
    
    public static func remveFromDefaults(key:String){
        defaults.removeObject(forKey: key)
        defaults.synchronize()
    }
    public static func remveAllFromDefaults(){
        let domain = Bundle.main.bundleIdentifier!
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
    }
    
    //MARK: LANGUAGE FUNCTIONS
    
    public static func getLangString(language:(key:String,defaultValue:String)) -> String{
        return defaults.string(forKey: language.key) ?? language.defaultValue
    }
    
    
}
