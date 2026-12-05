//
//  NetworkSingletone.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 13/09/19.
//  Copyright © 2019 Muvi. All rights reserved.
//

import Foundation
import UIKit

 class NetworkSingletone {
    
    
    let appD = UIApplication.shared.delegate as! AppDelegate
     func postRequestFunction(url: String , params : Dictionary<String, String>, onCompletion: @escaping (_ success: Bool, _ error: Error?, _ result: [String: Any]?)->()) {
        
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }

        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        var returnRes:[String:Any] = [:]
        let task = session.dataTask(with: request) { data, response, error in
            
            if let error = error {
                onCompletion(false, error, nil)
            } else {
                guard let data = data else {
                    onCompletion(false, error, nil)
                    return
                }
                
                if let httpStatus = response as? HTTPURLResponse, httpStatus.statusCode == 200 {
                    do {
                        returnRes = try JSONSerialization.jsonObject(with: data, options: []) as! [String : Any]
                        onCompletion(true, nil, returnRes)
                        
                    } catch let error as NSError {
                        onCompletion(false, error, nil)
                    }
                } else {
                       onCompletion(false, error, nil)
                }
            }
        }
        task.resume()
  }
    
    func postLoginRequestFunction(url: String , params : Dictionary<String, String>, onCompletion: @escaping (_ success: Bool, _ error: Error?, _ result: [String: Any]?)->()) {
        
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        //       for index:Int in 0  ..< params.keys.count {
        //           request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        //       }
        //
        //       request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let boundary = UUID().uuidString
        var bodyString = generateRequestBodyString(named: "authToken", value: self.appD.authToken, using: boundary)
        for index:Int in 1  ..< params.keys.count {
            bodyString.append(generateRequestBodyString(named: Array(params.keys)[index], value: params[Array(params.keys)[index]] ?? "", using: boundary))
        }
        
        let paramData:Data = bodyString.data(using: .utf8)!
        
        request.httpBody = paramData
        
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        
        var returnRes:[String:Any] = [:]
        let task = session.dataTask(with: request) { data, response, error in
            
            if let error = error {
                onCompletion(false, error, nil)
            } else {
                guard let data = data else {
                    onCompletion(false, error, nil)
                    return
                }
                
                if let httpStatus = response as? HTTPURLResponse, httpStatus.statusCode == 200 {
                    do {
                        returnRes = try JSONSerialization.jsonObject(with: data, options: []) as! [String : Any]
                        onCompletion(true, nil, returnRes)
                        
                    } catch let error as NSError {
                        onCompletion(false, error, nil)
                    }
                } else {
                    onCompletion(false, error, nil)
                }
            }
        }
        task.resume()
    }
    func generateRequestBodyString(named name: String, value: String, using boundary: String) -> String {
        var fieldString = "--\(boundary)\r\n"
        fieldString += "Content-Disposition: form-data; name=\"\(name)\"\r\n"
        fieldString += "\r\n"
        fieldString += "\(value)\r\n"
        
        return fieldString
    }
}


