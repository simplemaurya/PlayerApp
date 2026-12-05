//
//  Muvi6ApiController.swift
//  MUVI-iOS
//
//  Created by Sujit MacBook on 20/03/20.
//  Copyright © 2020 Muvi. All rights reserved.
//

import Foundation

import Muvi6APISDK

class Muvi6ApiController {
    
    
    func getGraphQLQueryString(with methodName:String, requestParams:[String:String], outputString: String) -> String {
        
        var queryStr: String = ""
        
        var inputString : String = ""
        for (key, value) in requestParams {
            inputString += "\(key): \"\(value)\","
        }
        inputString.removeLast()
        
        queryStr = "{\(methodName)(\(inputString)) \(outputString)}"
        
        return queryStr
    }
    
    static func vdAPIDataTask(_ postCompleted: @escaping (Swift.Result<(VDOutputModel, NSDictionary),MSError>) -> Void) {
        
        var request = URLRequest(url: URL(string: APIName.storeVD)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        let token = "Bearer " +  "eyJ1c2VyX3V1aWQiOiIyYWNkYmMzMzkwNTY0ZGFlOTU2YWRkMmU2MjM1MTYxZCIsImV4cCI6MTYwNDU1NDc1M30"
        //        let token = "Bearer \(UserDefaults.standard.string(forKey: "jwtToken")!)"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        //        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseModel = try decoder.decode(VDOutputResponse.self, from: data)
                        
                        let vdOutputModel: VDOutputModel = parseModel.data!
                        postCompleted(.success((vdOutputModel, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: 0, message: "Invalid response")))
                    //                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    static func refreshExpiredToken(_ postCompleted: @escaping (Swift.Result<(String, NSDictionary),MSError>) -> Void) {
        
        let inputParameters = [
            "token" : UserDefaults.standard.string(forKey: "jwtToken")
        ]
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: inputParameters, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
                
        var request = URLRequest(url: URL(string: APIName.refreshToken)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        //        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiJmYWUzYjUzOGFlMWQ0NmQ3YWQ0OWZiYzUwYmE2NWM3MyIsImV4cCI6MTU5MzQ5NDc2MX0"
        let token = "Bearer \(UserDefaults.standard.string(forKey: "jwtToken")!)"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        postCompleted(.success((jsonObject.value(forKey: "token") as! String, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: 0, message: "Invalid response")))
                    //                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    /// Stores FCM related notification in our backend
    ///
    /// - Parameters:
    ///   - params: Input model i.e. RegisterDeviceInput, to set inputs for registerDeviceDataTask
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///     The success case of Result holds a tuple of RegisterDeviceOutput model and
    ///     NSDictionary (JSON response) and the failure case holds MSError object.
    func addDeviceDataTask(_ params: AddDeviceInput, postCompleted: @escaping (Swift.Result<(AddDeviceOutput, NSDictionary),MSError>) -> Void) {
        
        
        
        let url = APIName.addDevice
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        // request.setValue(params.token, forHTTPHeaderField: "authToken")
        //           request.setValue(params.deviceIdentifierNumber, forHTTPHeaderField: "device_identifier_number")
        //           request.setValue(params.deviceInfo, forHTTPHeaderField: "device_type")
        //           request.setValue(params.deviceType, forHTTPHeaderField: "device_info")
        //           request.setValue(params.fcmToken, forHTTPHeaderField: "fcm_token")
        //           request.setValue(params.countryCode, forHTTPHeaderField: "country_code")
        //           request.setValue(params.languageCode, forHTTPHeaderField: "lang_code")
        //           request.setValue(params.userUuid, forHTTPHeaderField: "user_id")
        let parameterDict = [
            "device_identifier_number": params.deviceIdentifierNumber,
            "device_type" : params.deviceType,
            "device_info" : params.deviceInfo,
            "fcm_token" : params.fcmToken,
            "user_id" : params.userUuid
        ] as [String : String]
        var jsonData: Data? = nil
        
        //        guard let data = parameterDict else {
        //        postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
        //        return
        //        }
        do {
            jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
        } catch {
        }
        
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiJmYWUzYjUzOGFlMWQ0NmQ3YWQ0OWZiYzUwYmE2NWM3MyIsImV4cCI6MTU5MzQ5NDc2MX0"//Utility.shared.authToken
        request.setValue(token, forHTTPHeaderField: "Authorization")
        
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseModel = try decoder.decode(AddDeviceOutput.self, from: data)
                        postCompleted(.success((parseModel, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    
    /// LanguageList API for getting the list of language
    /// - Parameters:
    ///   - input: LanguageListInput
    ///   - postCompleted: LangugeOutputResponse
    func getLanguageList(input: LanguageListInput, postCompleted: @escaping (Swift.Result<(LangugeOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getLanguageList,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
        ]
        var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.language)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiJmYWUzYjUzOGFlMWQ0NmQ3YWQ0OWZiYzUwYmE2NWM3MyIsImV4cCI6MTU5MzQ5NDc2MX0"//Utility.shared.authToken
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(LangugeOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    //MARK: - Method to get all config data.
    /// - Parameters:
    ///   - params: Input model i.e. AllConfigDataInput, to get all config data.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of AllConfigDataOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func getAllConfigData(_ params: AllConfigDataInput, postCompleted: @escaping (Swift.Result<(AllConfigDataOutputResponse, NSDictionary),MSError>) -> Void) {
        
        //        let inputParameters = [
        //            "methodName": MethodName.getallconfig,
        //            "app_token" : params.appToken,
        //            "product_key"     : ":product_key",
        //            "store_key"    : params.storeKey,
        //            "language_code"    : params.languageCode
        //
        //        ]
        //        var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
        //        for (key, value) in inputParameters{
        //            if key != "methodName"{
        //                apiBodyString += "\(key): \"\(value)\","
        //            }
        //        }
        //        apiBodyString.removeLast()
        //        apiBodyString.append(")")
        //        apiBodyString.append(contentsOf: params.outputString)
        //        apiBodyString.append("}")
        //        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": params.outputString]
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
                
        var request = URLRequest(url: URL(string: APIName.getAllConfig)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer \(UserDefaults.standard.string(forKey:"jwtToken")!)"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "data") as? NSDictionary {
                    //                    if success == 200 {
                    let decoder = JSONDecoder()
                    decoder.keyDecodingStrategy = .convertFromSnakeCase
                    let parseData = try decoder.decode(AllConfigDataOutputResponse.self, from: data)
                    postCompleted(.success((parseData, jsonObject)))
                    //                    }
                    //                    else
                    //                    {
                    //                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    //                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    //MARK: - Method to get UnreadNotification count.
    /// - Parameters:
    ///   - input: UnreadNotificationCountInput
    ///   - postCompleted: UnreadNotificationOutputResponse
    
    func getUnreadNotification(input: UnreadNotificationCountInput, postCompleted: @escaping (Swift.Result<(UnreadNotificationOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName" : MethodName.getUnreadNotification,
            
            "app_token" : ":app_token",
            "product_key" : ":product_key",
            "device_uuid" : input.deviceUuid,
            "before_days" : input.beforeDays,
            "store_key"   : ":store_key",
            "language_code" : input.languageCode,
            "country_code" : input.countryCode
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.getUnreadNotification)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(UnreadNotificationOutputResponse.self, from: data)
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    //MARK: - Method to get isSubscriptionEnabled .
    /// - Parameters:
    ///   - input: SubscriptionEnabledInput
    ///   - postCompleted: UnreadNotificationOutputResponse
    
    func isSubscriptionEnabled(input: SubscriptionEnabledInput, postCompleted: @escaping (Swift.Result<(SubscriptionEnabledOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName" : MethodName.isSubscriptionEnabled,
            
            "app_token" : ":app_token",
            "product_key" : ":product_key",
            "user_uuid" : input.userUuid,
            "store_key"   : ":store_key",
            // "language_code" : input.languageCode,
            "country_code" : input.countryCode
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
                
        var request = URLRequest(url: URL(string: APIName.isSubscriptionEnabled)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(SubscriptionEnabledOutputResponse.self, from: data)
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getAppmenu API for getting the categories
    /// - Parameters:
    ///   - input: AppMenuInput
    ///   - postCompleted: CategoryListResponse
    func getAppmenu(params: AppMenuInput, postCompleted: @escaping (Swift.Result<(AppMenuOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let url = APIName.appMenu
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        // request.setValue(params.appToken, forHTTPHeaderField: "app_token")
        request.setValue(":product_key", forHTTPHeaderField: "product_key")
        //request.setValue(params.storeKey, forHTTPHeaderField: "store_key")
        request.setValue(params.languageCode, forHTTPHeaderField: "language_code")
        request.setValue(params.countryCode, forHTTPHeaderField: "country_code")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        // request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(AppMenuOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// BannerList API for getting the Banner List (GrphQL API)
    /// - Parameters:
    ///   - input: BannerListInput
    ///   - postCompleted: BannerListOutput
    
    func getBannerList(input: BannerListInput, postCompleted: @escaping (Swift.Result<(BannerListOutput, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getBannerList,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "user_uuid"    : input.userUuid,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
            "device_type"    : 2
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.banner)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        // request.setValue("authToken", forHTTPHeaderField: "auth")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(BannerOutputResponse.self, from: data)
                        let bannerList : BannerListOutput = parseJSON.data!
                        postCompleted(.success((bannerList, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    
    
    
    /// CategoryList API for getting the categories
    /// - Parameters:
    ///   - input: CategoryListInput
    ///   - postCompleted: CategoryListResponse
    func getCategoryList(input: CategoryListInput, postCompleted: @escaping (Swift.Result<(CategoryListResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getCategoryList,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "language_code"    : input.languageCode,
            "page"        : input.page,
            "perPage"       : input.perPage,
            "country_code"    : input.countryCode,
        ] as [String:Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as! String) + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
                
        var request = URLRequest(url: URL(string: APIName.category)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(CategoryListResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    /// SearchData API for getting the Searchdata
    /// - Parameters:
    ///   - input: SearchDataInput
    ///   - postCompleted: SearchDataOutputResponse
    func SearchData(input: SearchDataInput, postCompleted: @escaping (Swift.Result<(SearchDataOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getSearchData,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            // "language_code"    : input.languageCode,
            "q"            : input.q
            // "page"        : input.page,
            // "per_page"       : input.per_page,
            // "country_code"    : input.countryCode
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.searchData)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(SearchDataOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getContentList
    /// - Parameters:
    ///   - input: ContentListInput
    ///   - postCompleted: ContentListOutputResponse
    func getContentList(input: ContentListInput, postCompleted: @escaping (Swift.Result<(ContentListOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.contentList,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "content_category_uuid" : input.contentCategoryUuid
            //                  "order" : input.order,
            //                  "user_uuid" : input.userUuid,
            //                  "per_page" : input.perPage,
            //                  "page"    : input.page,
            //                  "language_code"    : input.languageCode,
            //                  "country_code"    : input.countryCode,
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
                
        var request = URLRequest(url: URL(string: APIName.contentList)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(ContentListOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getContentList
    /// - Parameters:
    ///   - input: ContentDetailsInput
    ///   - postCompleted: ContentListOutputResponse
    func getContentDetails(input: ContentDetailsInput, postCompleted: @escaping (Swift.Result<(ContentListOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //               "methodName": MethodName.contentList,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "content_uuid" : input.contentUuid
            //"user_uuid" : input.userUuid,
            // "device_type" : 2
            //               "language_code"    : input.languageCode,
            //               "country_code"    : input.countryCode,
        ] as [String : Any]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.contentList, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.contentList)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(ContentListOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    //MARK: - Method for contact us.
    /// - Parameters:
    ///   - params: Input model i.e. ContactUsInput, for contact us.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of ContactUsOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func contactUs(_ params: ContactUsInput, postCompleted: @escaping (Swift.Result<(ContactUsOutputResponse, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.contactUs
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params.apptoken, forHTTPHeaderField: "authToken")
        request.setValue(params.email, forHTTPHeaderField: "email")
        request.setValue(params.firstname, forHTTPHeaderField: "name")
        request.setValue(params.message, forHTTPHeaderField: "message")
        request.setValue(params.languagecode, forHTTPHeaderField: "language_code")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(ContactUsOutputResponse.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msessage") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msessage") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    /// myPlans
    /// - Parameters:
    ///   - input: MyPlansInput
    ///   - postCompleted: MyPlansOutput
    func subScriptionPlans(input: SubscriptionPlansInput, postCompleted: @escaping (Swift.Result<(SubscriptionPlansOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.subscriptionPlans,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            // "user_uuid"    : ":me"
            //  "language_code"    : input.languageCode,
            // "country_code"    : input.countryCode,
            
        ]
        var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
                
        var request = URLRequest(url: URL(string: APIName.subscriptionPlans)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(SubscriptionPlansOutputResponse.self, from: data)
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    /// myPlans
    /// - Parameters:
    ///   - input: MyPlansInput
    ///   - postCompleted: MyPlansOutput
    func myPlans(input: MyPlansInput, postCompleted: @escaping (Swift.Result<(MyPlansOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //               "methodName": MethodName.myPlans,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "user_uuid"    : ":me"
            //  "language_code"    : input.languageCode,
            // "country_code"    : input.countryCode,
            
        ]
        //           var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
        //           for (key, value) in inputParameters{
        //               if key != "methodName"{
        //                   apiBodyString += "\(key): \"\(value)\","
        //               }
        //           }
        //           apiBodyString.removeLast()
        //           apiBodyString.append(")")
        //           apiBodyString.append(contentsOf: input.outputString)
        //           apiBodyString.append("}")
        //           print("input: \(apiBodyString)")
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.myPlans, requestParams: inputParameters , outputString: input.outputString)
        
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.myPlans)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MyPlansOutputData.self, from: data)
                        let myPlans : MyPlansOutputResponse = parseJSON.data!
                        postCompleted(.success((myPlans, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    func getDevices(input: DevicesInput, postCompleted: @escaping (Swift.Result<(DeviceOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getDevices,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "user_uuid"    : input.userUuid,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
            "per_page"          : input.perPage,
            "page"        : input.page,
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        //    let apiBodyString = self.getGraphQLQueryString(with: MethodName.getDevices, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
                
        var request = URLRequest(url: URL(string: APIName.devices)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(DeviceOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    
    
    /// playListDetails
    /// - Parameters:
    ///   - input: PlayListDetailsInput
    ///   - postCompleted: playListDetailsOutput
    func playListDetails(input: PlayListDetailsInput, postCompleted: @escaping (Swift.Result<([PlayListDetailsOutput], NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.playListDetails,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "playlist_uuid"    : input.playlistUuid,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
            
        ]
        var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        //        let apiBodyString = self.getGraphQLQueryString(with: MethodName.playListDetails, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
        
        
        
        var request = URLRequest(url: URL(string: APIName.playListDetails)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(PlayListDetailsOutputResponse.self, from: data)
                        let playLists : [PlayListDetailsOutput] = parseJSON.data!
                        postCompleted(.success((playLists, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getUserDetails
    /// - Parameters:
    ///   - input: UserDetailsInput
    ///   - postCompleted: UserDetailsOutputResponse
    func getUserDetails(input: UserDetailsInput, postCompleted: @escaping (Swift.Result<(UserDetailsOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //                  "methodName": MethodName.getUserDetails,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            // "store_key"    : ":store_key",
            //  "user_uuid" : input.us,
            //"language_code"    : input.languageCode,
            // "country_code"    : input.countryCode,
        ]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.getUserDetails, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        //        let parameterDict = [
        //        "query":"{getUserDetails(product_key:\":product_key\",app_token:\":app_token\", user_uuid:\":me\") {username name email mobile company_name location ip_address address product_name user_status profile_image_url custom_fields is_activate}}"
        //        ] as [String : String]
        //
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        
        var request = URLRequest(url: URL(string: APIName.UserDetails)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        // let token = "Bearer " + Utility.shared.token
        let token = "Bearer " + UserDefaults.standard.string(forKey:"jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if jsonObject == nil{
                    return
                }
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(UserDetailsOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    
    
    /// getFeatureContentsList API for getting the categories
    /// - Parameters:
    ///   - input: FeatureContentsListInput
    ///   - postCompleted: FeatureContentsOutputResponse
    //       func getFeatureContentsList(input: FeatureContentsListInput, postCompleted: @escaping (Swift.Result<(FeatureContentsListOutputResponse, NSDictionary), MSError>) -> ()) {
    //
    //             let inputParameters = [
    ////                        "methodName": MethodName.getFeatureContentsList,
    //                        "app_token" : ":app_token",
    //                        "product_key": ":product_key",
    //                        "store_key": ":store_key"
    //                       // "user_uuid" : input.userUuid,
    //                       // "language_code"    : input.languageCode,
    //                       // "country_code"    : input.countryCode,
    //                      // "device_type"    : 2
    //               ] as [String : Any]
    //
    //
    //        let apiBodyString = self.getGraphQLQueryString(with: MethodName.getFeatureContentsList, requestParams: inputParameters as! [String : String], outputString: input.outputString)
    //
    //                    let dictionary = [
    //                    "query": apiBodyString]
    //
    //        // let parameterDict = [
    ////                "query":"{featureContentList(app_token:":app_token", product_key:":product_key", store_key:":store_key"){feature_section_name, feature_section_uuid, feature_section_type, app_token, product_key, content_list{content_uuid, content_name, content_desc, content_permalink, content_search_tag, content_parent_uuid, content_asset_type, content_asset_uuid, content_poster_uuid, store_key, app_token, product_key, content_user_uuid, content_accessibility, content_season, content_episode, content_level, tags posters{website{file_uuid, file_name, file_url},mobile_apps{file_uuid, file_name, file_url},tv_apps{file_uuid, file_name, file_url}},bannerswebsite{file_uuid}}}}
    ////                }"
    ////                ] as [String : String]
    //
    //                    var jsonData:Data!
    //
    //                    do {
    //                        jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
    //                    } catch {
    //                        print(error.localizedDescription)
    //                    }
    //
    //                    
    //
    //                    var request = URLRequest(url: URL(string: APIName.featureContentsList)!)
    //
    //                    let session = URLSession.shared
    //                   request.httpMethod = "POST"
    //
    //                   let token = "Bearer " + UserDefaults.standard.string(forKey:"jwtToken")!
    //                   request.setValue(token, forHTTPHeaderField: "Authorization")
    //                   request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    //
    //                    request.httpBody = jsonData
    //
    //                    let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
    //                        var jsonObject : NSDictionary!
    //                        guard let data = data else {
    //                            postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
    //                            return
    //                        }
    //                        do {
    //                            jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
    //
    //                        } catch let myJSONError {
    //                            postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
    //                        }
    //
    //                        if jsonObject == nil {
    //                            postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
    //                            return
    //                        }
    //                        do {
    //                            if let success = jsonObject.value(forKey: "code") as? Int {
    //                                if success == 200 {
    //                                    let decoder = JSONDecoder()
    //                                    decoder.keyDecodingStrategy = .convertFromSnakeCase
    //
    //                                 let parseJSON = try decoder.decode(FeatureContentsListOutputResponse.self, from: data)
    //                                 //let FeatureList : [FeatureContentsOutput] = parseJSON.data!
    //                                    postCompleted(.success((parseJSON, jsonObject)))
    //                                }
    //                                else
    //                                {
    //                                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
    //                                }
    //                            } else {
    //                                postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
    //                            }
    //                        }
    //                        catch let error{
    //                            postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
    //                            return
    //                        }
    //                    })
    //                    task.resume()
    //             }
    
    /// getFeatureContents API for getting the categories
    /// - Parameters:
    ///   - input: FeatureContentsInput
    ///   - postCompleted: FeatureContentsOutputResponse
    func getFeatureContents(input: FeatureContentsInput, postCompleted: @escaping (Swift.Result<(FeatureContentsListOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //                        "methodName": MethodName.getFeatureContents,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            // "user_uuid" : input.userUuid,
            "feature_section_uuid" : input.featureSectionUuid
            //                        "language_code"    : input.languageCode,
            //                        "country_code"    : input.countryCode,
            //                       "device_type"    : "2"
        ]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.getFeatureContents, requestParams: inputParameters, outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.featureContents)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(FeatureContentsListOutputResponse.self, from: data)
                        // let FeatureList : [FeatureContentsOutput] = parseJSON.data!
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// DescriptiongetMerlineBBOffline
    /// - Parameters:
    ///   - input: MerlinBBOfflineInput
    ///   - postCompleted: MerlinBBOfflineOutputResponse
    func getMerlineBBOffline(input: MerlinBBOfflineInput, postCompleted: @escaping (Swift.Result<(MerlinBBOfflineOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getMarlinBBOffline,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "content_uuid" : input.contentUuid,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
        ]
        var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.merlinBBoffline)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MerlinBBOfflineOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    
    /// getMonetizationDetails
    /// - Parameters:
    ///   - input: MonetizationDetailsInput
    ///   - postCompleted: MonetizationDetailsOutputResponse
    func getMonetizationDetails(input: MonetizationDetailsInput, postCompleted: @escaping (Swift.Result<(MonetizationDetailsOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //                  "methodName": MethodName.getMonetizationDetails,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            //   "content_uuid" : input.contentUuid,
            //  "language_code"    : input.languageCode,
            //  "country_code"    : input.countryCode,
        ]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.getMonetizationDetails, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.monetizationDetails)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MonetizationDetailsOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getVideoMediaDetails
    /// - Parameters:
    ///   - input: MediaVideoDetailsInput
    ///   - postCompleted: MediaVideoDetailsOutputResponse
    func getVideoMediaDetails(input: MediaVideoDetailsInput, postCompleted: @escaping (Swift.Result<(MediaVideoDetailsOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //                  "methodName": MethodName.getMediaDetails,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "content_uuid" : input.contentUuid,
            //         "content_type" : 1,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
            "user_uuid" : ":me"
        ] as [String : Any]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.getMediaDetails, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.MediaDetails)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MediaVideoDetailsOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    /// getTrailerMediaDetails
    /// - Parameters:
    ///   - input: MediaTrailerDetailsInput
    ///   - postCompleted: MediaTrailerDetailsOutputResponse
    func getTrailerMediaDetails(input: MediaTrailerDetailsInput, postCompleted: @escaping (Swift.Result<(MediaTrailerDetailsOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //                  "methodName": MethodName.getMediaDetails,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "content_uuid" : input.contentUuid,
            // "content_type" : 2,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode
        ] as [String : Any]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.getMediaDetails, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.MediaDetails)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MediaTrailerDetailsOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getMediaQueue
    /// - Parameters:
    ///   - input: MediaQueueInput
    ///   - postCompleted: MediaQueueOutputResponse
    func getMediaQueue(input: MediaQueueInput, postCompleted: @escaping (Swift.Result<(MediaQueueOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getMediaQueue,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "content_uuid" : input.contentUuid,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
        ]
        var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.mediaQueue)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MediaQueueOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getStaticPagedetails
    /// - Parameters:
    ///   - input: StaticPagedetailsInput
    ///   - postCompleted: StaticPagedetailsOutputResponse
    /*
     func getStaticPagedetails(input: StaticPagedetailsInput, postCompleted: @escaping (Swift.Result<(StaticPagedetailsOutputResponse, NSDictionary), MSError>) -> ()) {
     
     let inputParameters = [
     "methodName": MethodName.getStaticPagedetails,
     "app_token" : ":app_token",
     "product_key"     : ":product_key",
     "store_key"    : ":store_key",
     "permalink" : input.permalink,
     "language_code"    : input.languageCode,
     "country_code"    : input.countryCode,
     ]
     var apiBodyString = "{" + (inputParameters["methodName"] ?? "") + "("
     for (key, value) in inputParameters{
     if key != "methodName"{
     apiBodyString += "\(key): \"\(value)\","
     }
     }
     apiBodyString.removeLast()
     apiBodyString.append(")")
     apiBodyString.append(contentsOf: input.outputString)
     apiBodyString.append("}")
     print("input: \(apiBodyString)")
     
     let dictionary = [
     "query": apiBodyString]
     
     var jsonData:Data!
     do {
     jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
     } catch {
     print(error.localizedDescription)
     }
     

     
     var request = URLRequest(url: URL(string: APIName.staticPagedetails)!)
     
     let session = URLSession.shared
     request.httpMethod = "POST"
     request.httpBody = jsonData
     let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
     request.setValue(token, forHTTPHeaderField: "Authorization")
     request.addValue("application/json", forHTTPHeaderField: "Content-Type")
     let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
     var jsonObject : NSDictionary!
     guard let data = data else {
     postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
     return
     }
     do {
     jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
     
     } catch let myJSONError {
     postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
     }
     if jsonObject == nil {
     postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
     return
     }
     
     do {
     if let success = jsonObject.value(forKey: "code") as? Int {
     if success == 200 {
     let decoder = JSONDecoder()
     decoder.keyDecodingStrategy = .convertFromSnakeCase
     
     let parseJSON = try decoder.decode(StaticPagedetailsOutputResponse.self, from: data)
     
     postCompleted(.success((parseJSON, jsonObject)))
     }
     else
     {
     postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
     }
     } else {
     postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
     }
     }
     catch let error{
     postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
     return
     }
     })
     task.resume()
     }
     */
    
    /*/// getMyLibrary
    /// - Parameters:
    ///   - input: MyLibraryInput
    ///   - postCompleted: MyLibraryOutputResponse
    func getMyLibrary(input: MyLibraryInput, postCompleted: @escaping (Swift.Result<(MyLibraryOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getMyLibrary,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
        
        
        
        var request = URLRequest(url: URL(string: APIName.myLibrary)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MyLibraryOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }*/
    
    /// paymentHistory
    /// - Parameters:
    ///   - input: PaymentHistoryInput
    ///   - postCompleted: PaymentHistoryOutputResponse
    func paymentHistory(input: PaymentHistoryInput, postCompleted: @escaping (Swift.Result<(PaymentHistoryOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.paymentHistory,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "user_uuid"   : ":me"
            // "language_code"    : input.languageCode,
            // "country_code"    : input.countryCode,
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
        
        var request = URLRequest(url: URL(string: APIName.paymentHistory)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(PaymentHistoryOutputResponse.self, from: data)
                        // let paymentHistory : PaymentHistoryOutput = parseJSON.data!
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// getFooterMenu
    /// - Parameters:
    ///   - input: FooterMenuInput
    ///   - postCompleted: FooterMenuOutputResponse
    func getFooterMenu(input: FooterMenuInput, postCompleted: @escaping (Swift.Result<(FooterMenuOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getFooterMenu,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.footerMenu)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(FooterMenuOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// restrictSimultaneousStreaming
    /// - Parameters:
    ///   - input: RestrictSimultaneousStreamingInput
    ///   - postCompleted: RestrictSimultaneousStreamingOutputResponse
    func restrictSimultaneousStreaming(input: RestrictSimultaneousStreamingInput, postCompleted: @escaping (Swift.Result<(RestrictSimultaneousStreamingOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.restrictSimultaneousStreaming,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "content_uuid" : input.contentUuid,
            "language_code"    : input.languageCode,
            "country_code"    : input.countryCode,
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.restrictSimultaneousStreaming)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(RestrictSimultaneousStreamingOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// Add a Content to Favorite List
    ///
    /// - Parameters:
    ///   - params: Input model i.e. AddFavoriteInput, to set inputs for addToFavDataTask
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of AddFavoriteOutput model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func addToFavDataTask(_ params: AddFavoriteInput, postCompleted: @escaping (Swift.Result<(AddFavoriteOutput, NSDictionary),MSError>) -> Void) {
        
        
        let url = APIName.addFavorite
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params.token, forHTTPHeaderField: "authToken")
        request.setValue(params.contentUuid, forHTTPHeaderField: "content_uuid")
        request.setValue(params.contentType, forHTTPHeaderField: "content_type")
        request.setValue(params.countryCode, forHTTPHeaderField: "country_code")
        request.setValue(params.languageCode, forHTTPHeaderField: "language_code")
        
        //request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(AddFavoriteOutput.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    /// checkGeoBlock API for getting the list of language
    /// - Parameters:
    ///   - input: CheckGeoBlockInput
    ///   - postCompleted: CheckGeoBlockOutput
    func checkGeoBlock(input: CheckGeoBlockInput, token: String, postCompleted: @escaping (Swift.Result<(CheckGeoBlockOutputResponse, NSDictionary), MSError>) -> ()) {
        
        //        let inputParameters = [
        //            //                  "methodName": MethodName.checkGeoBlock,
        //            //                  "app_token" : ":app_token",
        //            //                  "product_key"     : ":product_key",
        //            //                  "store_key"    : ":store_key",
        //            "ip"    : "103.117.168.1"
        //        ]
        
        let inputParameters = [
            "ip"    : input.ipAddress
        ]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: inputParameters, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.checkGeoBlock)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + token
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
                        
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(CheckGeoBlockOutputResponse.self, from: data)
                        postCompleted(.success((parseJSON, jsonObject)))
                        //                        let geoBlockOutput = (parseJSON.data?[0])! as CheckGeoBlockOutput
                        //                        postCompleted(.success((geoBlockOutput, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    // ---------------- Changes By Narayan Mallick -------------------------------
    
    //MARK: - Method to get all the favorite data.
    /// getFavorites - View Favorites
    /// - Parameters:
    ///   - input: FavoritesInput
    ///   - postCompleted: FavoritesOutput
    func getFavorites(input: FavoritesInput, postCompleted: @escaping (Swift.Result<(FavoritesDataOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getFavorites,
            "user_uuid" : input.userUuid,
            "app_token" : ":app_token",
            "product_key" : ":product_key",
            "store_key" : ":store_key",
            "per_page" : input.perPage,
            "page" : input.page,
            "language_code" : input.languageCode,
            "country_code" : input.countryCode
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.restrictSimultaneousStreaming)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(FavoritesDataOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    /// To generate body string while uploading data to server
    /// - Parameters:
    ///   - name: key
    ///   - value: value
    ///   - boundary: boundary
    func generateRequestBodyString(named name: String, value: String, using boundary: String) -> String {
        var fieldString = "--\(boundary)\r\n"
        fieldString += "Content-Disposition: form-data; name=\"\(name)\"\r\n"
        fieldString += "\r\n"
        fieldString += "\(value)\r\n"
        
        return fieldString
    }
    
    //MARK: - Method to update the user profile information.
    /// - Parameters:
    ///   - params: Input model i.e. UpdateProfileInput, to set inputs for update profile.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of UpdateProfileOutput model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func updateProfile(_ params: UpdateProfileInput, postCompleted: @escaping (Swift.Result<(UpdateProfileOutput, NSDictionary),MSError>) -> Void) {
        
        
        let url = APIName.updateProfile
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "PUT"
        
        let boundary = UUID().uuidString
        
        var bodyString = generateRequestBodyString(named: "username", value: params.userName, using: boundary)
        bodyString.append(generateRequestBodyString(named: "address", value: params.address, using: boundary))
        bodyString.append(generateRequestBodyString(named: "mobile", value: params.mobile, using: boundary))
        bodyString.append(generateRequestBodyString(named: "account_type", value: "3", using: boundary))
        
        var paramData:Data = bodyString.data(using: .utf8)!
        
        request.httpBody = paramData
        
        let token = "Bearer \(UserDefaults.standard.string(forKey:"jwtToken")!)"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        let task = session.uploadTask(with: request, from: paramData) { (data, response, error) in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(UpdateProfileOutput.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        }
        task.resume()
        
    }
    
    
    //MARK: - Method to remove content from favorite list.
    /// - Parameters:
    ///   - params: Input model i.e. FavoritesDeleteInput, to set inputs for remove content from favorite.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of FavoritesDeleteOutput model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func deleteFavorite(_ params: FavoritesDeleteInput, postCompleted: @escaping (Swift.Result<(FavoritesDeleteOutput, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.deleteFavorite
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params.token, forHTTPHeaderField: "authToken")
        request.setValue(params.contentUuid, forHTTPHeaderField: "content_uuid")
        request.setValue(params.languageCode, forHTTPHeaderField: "language_code")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(FavoritesDeleteOutput.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method to get sub category wise content list.
    /// subcategoryWiseContentList - subcategoryWiseContentList
    /// - Parameters:
    ///   - input: SubCategoryWiseContentListInput
    ///   - postCompleted: SubCategoryWiseContentListOutputResponse
    func getSubcategoryWiseContentList(input: SubCategoryWiseContentListInput, postCompleted: @escaping (Swift.Result<(SubCategoryWiseContentListOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.contentList,
            "app_token" : ":app_token",
            "product_key" : ":product_key",
            "store_key" : ":store_key",
            "subcategory_uuid" : input.subcategoryUuid,
            "language_code" : input.languageCode,
            "per-page" : input.perPage,
            "page" : input.page,
            "country_code" : input.countryCode
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.restrictSimultaneousStreaming)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(SubCategoryWiseContentListOutputResponse.self, from: data)
                        
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method to reset the password.
    /// - Parameters:
    ///   - params: Input model i.e. ResetPasswordInput, to set inputs to reset the password.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of ResetPasswordOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func resetPassword(_ params: ResetPasswordInput, postCompleted: @escaping (Swift.Result<(ResetPasswordOutputResponse, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.deleteFavorite
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params.token, forHTTPHeaderField: "authToken")
        request.setValue(params.passwordKey, forHTTPHeaderField: "password_key")
        request.setValue(params.newPassword, forHTTPHeaderField: "new_password")
        request.setValue(params.cnfPassword, forHTTPHeaderField: "cnf_password")
        request.setValue(params.languageCode, forHTTPHeaderField: "language_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(ResetPasswordOutputResponse.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method to get related content list.
    /// getRelatedContent  - getRelatedContent
    /// - Parameters:
    ///   - input: RelatedContentInput
    ///   - postCompleted: RelatedContentOutputResponse
    func getRelatedContent(input: RelatedContentInput, postCompleted: @escaping (Swift.Result<(RelatedContentOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            "methodName": MethodName.getRelatedContent,
            // "user_uuid" : input.userUuid,
            "app_token" : ":app_token",
            "product_key" : ":product_key",
            // "store_key" : ":store_key",
            "parent_uuid" : input.parentUuid
            //"language_code" : input.languageCode,
            //"country_code" : input.countryCode
        ] as [String : Any]
        var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
        for (key, value) in inputParameters{
            if key != "methodName"{
                apiBodyString += "\(key): \"\(value)\","
            }
        }
        apiBodyString.removeLast()
        apiBodyString.append(")")
        apiBodyString.append(contentsOf: input.outputString)
        apiBodyString.append("}")
        print("input: \(apiBodyString)")
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.getRelatedContent)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(RelatedContentOutputResponse.self, from: data)
                        //let relatedContent:
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method to get the cast details.
    /// - Parameters:
    ///   - input: GetCastDetailsInput
    ///   - postCompleted: GetCastDetailsOutputResponse
    
    func getCastDetails(input: CastDetailsInput, postCompleted: @escaping (Swift.Result<(CastDetailsOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //               "methodName": MethodName.getCastDetails,
            "app_token" : ":app_token",
            "product_key"     : ":product_key",
            "store_key"    : ":store_key",
            "cast_uuid"    : input.castUuid
            //  "language_code"    : input.languageCode,
            // "user_uuid"    : input.userUuid
            // "country_code"    : input.countryCode,
            // "device_type"    : 2
        ] as [String : Any]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.getCastDetails, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }
        
        
        
        var request = URLRequest(url: URL(string: APIName.getCastDetails)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(CastDetailsOutputResponse.self, from: data)
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method to get media played history.
    /// - Parameters:
    ///   - input: MediaPlayedHistoryInput
    ///   - postCompleted: MediaPlayedHistoryOutputResponse
    
    func getMediaPlayedHistory(input: MediaPlayedHistoryInput, postCompleted: @escaping (Swift.Result<(MediaPlayedHistoryOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
            //               "methodName" : MethodName.getMediaPlayedHistory,
            "app_token" : ":app_token",
            "product_key" : ":product_key",
            "store_key" : ":store_key",
            "user_uuid" : ":me"
            //               "language_code" : input.languageCode,
            //               "country_code" : input.countryCode,
            //               "per_page" : input.perPage,
            //               "page" : input.page
        ] as [String : Any]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.mediaPlayedHistory, requestParams: inputParameters as! [String : String], outputString: input.outputString)
        
        let dictionary = [
            "query": apiBodyString]
        //=======
        // var vv = "{ total content_list{ content_asset_type content_uuid content_name posters{ website{ file_url } tv_apps{ file_url } mobile_apps{ file_url } } } }"
        /* { mediaPlayedHistory(app_token: ":app_token", product_key: ":product_key", user_uuid: ":me", store_key: ":store_key")
         {
         total
         content_list{
         content_asset_type
         content_uuid
         content_name
         posters{
         website{
         file_url
         }
         tv_apps{
         file_url
         }
         mobile_apps{
         file_url
         }
         }
         }
         }
         }*/
        //=======
        var jsonData:Data!
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.getMediaPlayedHistory)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(MediaPlayedHistoryOutputResponse.self, from: data)
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method to login user.
    /// - Parameters:
    ///   - params: Input model i.e. LoginUserInput, to set inputs for login user.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of LoginUserOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    /*  func loginUser(_ params: LoginUserInput, postCompleted: @escaping (Swift.Result<(LoginUserOutputResponse, NSDictionary),MSError>) -> Void) {
     
     let url = APIName.loginUser
     var request = URLRequest(url: URL(string: url)!)
     
     let session = URLSession.shared
     request.httpMethod = "POST"
     
     //           request.setValue(params.token, forHTTPHeaderField: "authToken")
     //           request.setValue(params.email, forHTTPHeaderField: "email")
     //           request.setValue(params.password, forHTTPHeaderField: "password")
     //           request.setValue(params.deviceType, forHTTPHeaderField: "device_type")
     //           request.setValue(params.deviceId, forHTTPHeaderField: "device_id")
     //request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
     
     let parameterDict = [
     "email": params.email,
     "password" : params.password,
     "device_type" : params.deviceType,
     "device_id" :params.deviceId,
     ] as [String : String]
     var jsonData: Data? = nil
     do {
     jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
     } catch {
     }
     let token = "Bearer " + UserDefaults.standard.string(forKey:"jwtToken")!
     //"eyJ1c2VyX3V1aWQiOiJmYWUzYjUzOGFlMWQ0NmQ3YWQ0OWZiYzUwYmE2NWM3MyIsImV4cCI6MTU5MzQ5NDc2MX0"
     request.setValue(token, forHTTPHeaderField: "Authorization")
     request.addValue("application/json", forHTTPHeaderField: "Content-Type")
     let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
     var jsonObject : NSDictionary!
     do {
     jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
     
     } catch let myJSONError {
     postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
     }
     
     guard let data = data else {
     postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
     return
     }
     do {
     if let success = jsonObject.value(forKey: "code") as? Int {
     if success == 200 {
     let decoder = JSONDecoder()
     decoder.keyDecodingStrategy = .convertFromSnakeCase
     let parseData = try decoder.decode(LoginUserOutputResponse.self, from: data)
     postCompleted(.success((parseData, jsonObject)))
     }
     else
     {
     postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
     }
     } else {
     postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
     }
     }
     catch let error{
     postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
     return
     }
     })
     task.resume()
     }*/
    
    
    //MARK: - Method to login user.
    /// - Parameters:
    ///   - params: Input model i.e. LoginUserInput, to set inputs for login user.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of LoginUserOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func loginUser(_ params: LoginUserInput, postCompleted: @escaping (Swift.Result<(LoginUserOutputResponse, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.loginUser
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        let parameterDict = [
            "email": params.email,
            "password" : params.password,
            "device_type" : "3",
            "device_id" :params.deviceId,
        ] as [String : String]
        var jsonData: Data? = nil
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
        } catch {
        }
        let token = "Bearer eyJ1c2VyX3V1aWQiOiJmYWUzYjUzOGFlMWQ0NmQ3YWQ0OWZiYzUwYmE2NWM3MyIsImV4cCI6MTU5MzQ5NDc2MX0"
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(LoginUserOutputResponse.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method for media log.
    /// - Parameters:
    ///   - params: Input model i.e. MediaLogInput, for media log.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of MediaLogOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func mediaLog(_ params: MediaLogInput, postCompleted: @escaping (Swift.Result<(MediaLogOutput, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.mediaLog
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        let nowDouble = Date().timeIntervalSince1970
        let timeStamp =  Int64(nowDouble*1000)
        
        let parameterDict = [
            "unique_timestamp": "\(timeStamp)",
            "content_uuid" : params.contentUuid,
            "device_type" : params.deviceType,
            "ip_address" : params.ipAddress,
            "played_length" : params.playedLength,
            "content_type" : params.contentType,
            "media_type" : params.mediaType,
            "resume_time" : params.resumeTime,
            "watch_status" : params.watchStatus,
            "language_code" : params.languageCode,
            "user_uuid" : ":me"
            
        ] as [String : String]
        var jsonData: Data? = nil
        
        do {
            jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
        } catch {
        }
        let token = "Bearer " + UserDefaults.standard.string(forKey:"jwtToken")!
        request.addValue(token, forHTTPHeaderField: "Authorization")
        
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(MediaLogOutput.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    //MARK: - Method to clear the watch history.
    /// - Parameters:
    ///   - params: Input model i.e. ClearWatchHistoryInput, for clear watch history.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of ClearWatchHistoryOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func clearWatchHistory(_ params: ClearWatchHistoryInput, postCompleted: @escaping (Swift.Result<(ClearWatchHistoryOutputResponse, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.clearWatchHistory
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        let token = "Bearer " + UserDefaults.standard.string(forKey:"jwtToken")!
        request.addValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(ClearWatchHistoryOutputResponse.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "mssage") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    
    
    
    //MARK: - Method to delete device.
    /// - Parameters:
    ///   - params: Input model i.e. DeleteDeviceInput, for delete registered device.
    ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
    ///   The success case of Result holds a tuple of DeleteDeviceOutputResponse model and
    ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func deleteDevice(_ params: DeleteDeviceInput, postCompleted: @escaping (Swift.Result<(DeleteDeviceOutput, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.deleteDevice
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        //           request.setValue(params.appToken, forHTTPHeaderField: "app_token")
        //           request.setValue(params.endUserUuid, forHTTPHeaderField: "end_user_uuid")
        //           request.setValue(params.manageDeviceUuid, forHTTPHeaderField: "manage_device_uuid")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(DeleteDeviceOutput.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
       
       //MARK: - Method for forgot password.
       /// - Parameters:
       ///   - params: Input model i.e. ForgotPasswordInput, for forgot password.
       ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
       ///   The success case of Result holds a tuple of ForgotPasswordOutputResponse model and
       ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func forgotPassword(_ params: ForgotPasswordInput, postCompleted: @escaping (Swift.Result<(ForgotPasswordOutputResponse, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.forgotPassword
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        let parameterDict = [
            "email": params.email,
            "send_email" : "true",
            "account_type" : "3",
            "app_token": UserDefaults.standard.string(forKey: "appToken")!
            ] as [String : String]
        var jsonData: Data? = nil
       
        do {
            jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
        } catch {
        }
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                           postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                           return
                       }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            
           if jsonObject == nil {
               postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
               return
           }
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(ForgotPasswordOutputResponse.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
       
       
       //MARK: - Method for register user.
       /// - Parameters:
       ///   - params: Input model i.e. RegisterUserInput, for register user.
       ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
       ///   The success case of Result holds a tuple of RegisterUserOutputResponse model and
       ///    NSDictionary (JSON response) and the failure case holds MSError object.
    func registerUser(_ params: RegisterUserInput, postCompleted: @escaping (Swift.Result<(RegisterUserOutputResponse, NSDictionary),MSError>) -> Void) {
        
        let url = APIName.registerUser
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        let parameterDict = [
            "email": params.email,
            "password" : params.password,
            "name" : params.fullName,
            "mobile" : params.mobile,
            "address" : ""
            ] as [String : String]
        var jsonData: Data? = nil
       
        do {
            jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
        } catch {
        }
        
        // request.setValue(params.token, forHTTPHeaderField: "authToken")
        //           request.setValue(params.fullName, forHTTPHeaderField: "name")
        //           request.setValue(params.mobile, forHTTPHeaderField: "mobile")
        //           request.setValue(params.email, forHTTPHeaderField: "email")
        //           request.setValue(params.password, forHTTPHeaderField: "password")
        // request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let token = "Bearer eyJ1c2VyX3V1aWQiOiJmYWUzYjUzOGFlMWQ0NmQ3YWQ0OWZiYzUwYmE2NWM3MyIsImV4cCI6MTU5MzQ5NDc2MX0"
         request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = jsonData
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }
            
            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        let parseData = try decoder.decode(RegisterUserOutputResponse.self, from: data)
                        postCompleted(.success((parseData, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
       
       
       //MARK: - Method to get filtered content.
       /// - Parameters:
       ///   - input: FilteredContentListInput
       ///   - postCompleted: FilteredContentListOutputResponse
       
      func getFilteredContent(input: FilteredContentListInput, postCompleted: @escaping (Swift.Result<(FilteredContentListOutputResponse, NSDictionary), MSError>) -> ()) {
           
           let inputParameters = [
               "methodName" : MethodName.mediaPlayedHistory,
               "app_token" : ":app_token",
               "product_key" : ":product_key",
               "store_key" : ":store_key",
               "user_uuid" : input.userUuid,
               "language_code" : input.languageCode,
               "is_episode" : input.isEpisode,
               "group_by_release" : input.groupByRelease,
               "group_by_starttime" : input.groupByStartTime,
               "group_by" : input.groupBy,
               "content_category_uuid" : input.contentCategoryUuid,
               "country_code" : input.countryCode,
               "per_page" : input.perPage,
               "page" : input.page,
               "order" : input.order,
               "country_code" : input.countryCode,
               "before_days" : input.beforeDays,
               "live_field" : input.liveField,
               "live_range" : input.liveRange,
               "range_field" : input.rangeField,
               "today_field" : input.todayField,
               "cast" : input.cast,
               "like_count" : input.likeCount,
               "played_count" : input.playedCount
               ] as [String : Any]
           var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
           for (key, value) in inputParameters{
               if key != "methodName"{
                   apiBodyString += "\(key): \"\(value)\","
               }
           }
           apiBodyString.removeLast()
           apiBodyString.append(")")
           apiBodyString.append(contentsOf: input.outputString)
           apiBodyString.append("}")
           print("input: \(apiBodyString)")
           
           let dictionary = [
               "query": apiBodyString]
           
           var jsonData:Data!
           do {
               jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
           } catch {
               print(error.localizedDescription)
           }

          var request = URLRequest(url: URL(string: APIName.getMediaPlayedHistory)!)
           
           let session = URLSession.shared
           request.httpMethod = "POST"
           request.httpBody = jsonData
           let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
           request.setValue(token, forHTTPHeaderField: "Authorization")
           request.addValue("application/json", forHTTPHeaderField: "Content-Type")
           let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
               var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
               do {
                   jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                   
               } catch let myJSONError {
                   postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
               }
               
               if jsonObject == nil {
                   postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                   return
               }
               do {
                   if let success = jsonObject.value(forKey: "code") as? Int {
                       if success == 200 {
                           let decoder = JSONDecoder()
                           decoder.keyDecodingStrategy = .convertFromSnakeCase
                           
                           let parseJSON = try decoder.decode(FilteredContentListOutputResponse.self, from: data)
                           postCompleted(.success((parseJSON, jsonObject)))
                       }
                       else
                       {
                           postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                       }
                   } else {
                       postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                   }
               }
               catch let error{
                   postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                   return
               }
           })
           task.resume()
       }
       
       
       //MARK: - Method to change password.
          /// - Parameters:
          ///   - params: Input model i.e. ChangePasswordInput, for change password.
          ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
          ///   The success case of Result holds a tuple of ChangePasswordOutputResponse model and
          ///    NSDictionary (JSON response) and the failure case holds MSError object.
          func changePassword(_ params: ChangePasswordInput, postCompleted: @escaping (Swift.Result<(ChangePasswordOutputResponse, NSDictionary),MSError>) -> Void) {
              
              let url = APIName.changePassword
              var request = URLRequest(url: URL(string: url)!)
              let session = URLSession.shared
              request.httpMethod = "POST"
              
//              request.setValue(params.token, forHTTPHeaderField: "authToken")
//              request.setValue(params.password, forHTTPHeaderField: "password")
//              request.setValue(params.newPassword, forHTTPHeaderField: "new_password")
//              request.setValue(params.cnfPassword, forHTTPHeaderField: "confirm_password")
//              request.setValue(params.languageCode, forHTTPHeaderField: "language_code")
            let parameterDict = [
                "password" : params.password,
                "new_password" : params.newPassword,
                "confirm_password" : params.cnfPassword
                ] as [String : String]
            var jsonData: Data? = nil
           
            do {
                jsonData = try JSONSerialization.data(withJSONObject: parameterDict, options: .prettyPrinted)
            } catch {
            }
                let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
                request.setValue(token, forHTTPHeaderField: "Authorization")
                request.addValue("application/json", forHTTPHeaderField: "Content-Type")
                
                request.httpBody = jsonData
            
              let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                  var jsonObject : NSDictionary!
                guard let data = data else {
                               postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                               return
                           }
                  do {
                      jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                      
                  } catch let myJSONError {
                      postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
                  }
                
                if jsonObject == nil {
                    postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                    return
                }
                
                  do {
                      if let success = jsonObject.value(forKey: "code") as? Int {
                          if success == 200 {
                              let decoder = JSONDecoder()
                              decoder.keyDecodingStrategy = .convertFromSnakeCase
                              let parseData = try decoder.decode(ChangePasswordOutputResponse.self, from: data)
                              postCompleted(.success((parseData, jsonObject)))
                          }
                          else
                          {
                              postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                          }
                      } else {
                          postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                      }
                  }
                  catch let error{
                      postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                      return
                  }
              })
              task.resume()
          }
       
       
       //MARK: - Method to get all config data.
       /// - Parameters:
       ///   - params: Input model i.e. AllConfigDataInput, to get all config data.
       ///   - postCompleted: Invoked when request failed or completed. A closure which is called with Result type.
       ///   The success case of Result holds a tuple of AllConfigDataOutputResponse model and
       ///    NSDictionary (JSON response) and the failure case holds MSError object.
     /*  func getAllConfigData(_ params: AllConfigDataInput, postCompleted: @escaping (Swift.Result<(AllConfigDataOutputResponse, NSDictionary),MSError>) -> Void) {
           
           let url = APIName.getAllConfig
           var request = URLRequest(url: URL(string: url)!)
           let session = URLSession.shared
           request.httpMethod = "POST"
           
           request.setValue(params.token, forHTTPHeaderField: "authToken")
           request.setValue(params.languageCode, forHTTPHeaderField: "language_code")
           request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
           
           let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
               var jsonObject : NSDictionary!
               do {
                   jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
                   
               } catch let myJSONError {
                   postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
               }
               
               guard let data = data else {
                   postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                   return
               }
               do {
                   if let success = jsonObject.value(forKey: "code") as? Int {
                       if success == 200 {
                           let decoder = JSONDecoder()
                           decoder.keyDecodingStrategy = .convertFromSnakeCase
                           let parseData = try decoder.decode(AllConfigDataOutputResponse.self, from: data)
                           postCompleted(.success((parseData, jsonObject)))
                       }
                       else
                       {
                           postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                       }
                   } else {
                       postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                   }
               }
               catch let error{
                   postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                   return
               }
           })
           task.resume()
       }*/
       
       
       //MARK: - Method to get category Wise Content List.
       /// - Parameters:
       ///   - input: CategoryWiseContentListInput
       ///   - postCompleted: CategoryWiseContentListOutputResponse
       
       func getCategoryWiseContentList(input: CategoryWiseContentListInput, postCompleted: @escaping (Swift.Result<(CategoryWiseContentListOutputResponse, NSDictionary), MSError>) -> ()) {
           
           let inputParameters = [
               "methodName" : MethodName.getCategoryWiseContentList,
               "content_category_uuid" : input.contentCategoryUuid,
               "app_token" : ":app_token",
               "product_key" : ":product_key",
               "store_key" : ":store_key",
               "language_code" : input.languageCode,
               "per_page" : input.perPage,
               "page" : input.page,
               "country_code" : input.countryCode
               ] as [String : Any]
           var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
           for (key, value) in inputParameters{
               if key != "methodName"{
                   apiBodyString += "\(key): \"\(value)\","
               }
           }
           apiBodyString.removeLast()
           apiBodyString.append(")")
           apiBodyString.append(contentsOf: input.outputString)
           apiBodyString.append("}")
           print("input: \(apiBodyString)")
           
           let dictionary = [
               "query": apiBodyString]
           
           var jsonData:Data!
           do {
               jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
           } catch {
               print(error.localizedDescription)
           }

           var request = URLRequest(url: URL(string: APIName.getCategoryWiseContentList)!)
           
           let session = URLSession.shared
           request.httpMethod = "POST"
           request.httpBody = jsonData
           let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
            request.setValue(token, forHTTPHeaderField: "Authorization")
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
       
           let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
               var jsonObject : NSDictionary!
            guard let data = data else {
                postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                return
            }
               do {
                   jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                   
               } catch let myJSONError {
                   postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
               }
               
               if jsonObject == nil {
                   postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                   return
               }
               do {
                   if let success = jsonObject.value(forKey: "code") as? Int {
                       if success == 200 {
                           let decoder = JSONDecoder()
                           decoder.keyDecodingStrategy = .convertFromSnakeCase
                           
                           let parseJSON = try decoder.decode(CategoryWiseContentListOutputResponse.self, from: data)
                           postCompleted(.success((parseJSON, jsonObject)))
                       }
                       else
                       {
                           postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                       }
                   } else {
                       postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                   }
               }
               catch let error{
                   postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                   return
               }
           })
           task.resume()
       }
       
       
       //MARK: - Method to get app forms.
       /// - Parameters:
       ///   - input: AppFormInput
       ///   - postCompleted: AppFormOutputResponse
       
   /*    func getAppForms(input: AppFormInput, postCompleted: @escaping (Swift.Result<(AppFormOutputResponse, NSDictionary), MSError>) -> ()) {
           
           let inputParameters = [
               "methodName" : MethodName.getAppForms,
               "code" : input.code,
               "entityId" : input.entityId,
               "app_token" : ":app_token",
               "product_key" : ":product_key",
               "store_key" : ":store_key",
               "language_code" : input.languageCode,
               "country_code" : input.countryCode
               ] as [String : Any]
           var apiBodyString = "{" + (inputParameters["methodName"] as? String ?? "") + "("
           for (key, value) in inputParameters{
               if key != "methodName"{
                   apiBodyString += "\(key): \"\(value)\","
               }
           }
           apiBodyString.removeLast()
           apiBodyString.append(")")
           apiBodyString.append(contentsOf: input.outputString)
           apiBodyString.append("}")
           print("input: \(apiBodyString)")
           
           let dictionary = [
               "query": apiBodyString]
           
           var jsonData:Data!
           do {
               jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
           } catch {
               print(error.localizedDescription)
           }
           
           
           
           var request = URLRequest(url: URL(string: APIName.getAppForms)!)
           
           let session = URLSession.shared
           request.httpMethod = "POST"
           request.httpBody = jsonData
           let token = "Bearer " + "eyJ1c2VyX3V1aWQiOiI5NzVkYmY5NDcwZTc0Y2QwYTI1MmExYTRiYmQ4NDY4ZiIsInByb2R1Y3Rfa2V5IjoiM0QyOEM4M0M4NTU0NEYwRDk1MTdERDJFN0M3RUVEQUEifQ"
           request.setValue(token, forHTTPHeaderField: "Authorization")
           let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
               var jsonObject : NSDictionary!
               do {
                   jsonObject = try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
                   
               } catch let myJSONError {
                   postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
               }
               guard let data = data else {
                   postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                   return
               }
               
               do {
                   if let success = jsonObject.value(forKey: "code") as? Int {
                       if success == 200 {
                           let decoder = JSONDecoder()
                           decoder.keyDecodingStrategy = .convertFromSnakeCase
                           
                           let parseJSON = try decoder.decode(AppFormOutputResponse.self, from: data)
                           postCompleted(.success((parseJSON, jsonObject)))
                       }
                       else
                       {
                           postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                       }
                   } else {
                       postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "msg") as! String))))
                   }
               }
               catch let error{
                   postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                   return
               }
           })
           task.resume()
       }*/
    
   
    //MARK: - Method to get Content Authorization.
    /// - Parameters:
    ///   - input: ContentAuthorizationInput
    ///   - postCompleted: AppFormOutputResponse
    
    func isContentAuthorized(input: ContentAuthorizationInput, postCompleted: @escaping (Swift.Result<(ContentAuthorizationOutputResponse, NSDictionary), MSError>) -> ()) {
        
        let inputParameters = [
//            "methodName" : MethodName.isContentAuthorized,
            "app_token" : ":app_token",
            "product_key" : ":product_key",
            "store_key" : ":store_key",
            "user_uuid" : ":me"
           // "language_code" : input.languageCode,
           // "country_code" : input.countryCode
            ] as [String : Any]
        
        let apiBodyString = self.getGraphQLQueryString(with: MethodName.isContentAuthorized, requestParams: inputParameters as! [String : String], outputString: input.outputString)

        let dictionary = [
            "query": apiBodyString]
        
        var jsonData:Data!
       
        do {
            jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: .prettyPrinted)
        } catch {
            print(error.localizedDescription)
        }

        var request = URLRequest(url: URL(string: APIName.isContentAuthorized)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.httpBody = jsonData
        let token = "Bearer " + UserDefaults.standard.string(forKey: "jwtToken")!
        request.setValue(token, forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            var jsonObject : NSDictionary!
            guard let data = data else {
                           postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                           return
                       }
            do {
                jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
            } catch let myJSONError {
                postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
            }
            if jsonObject == nil {
                postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                return
            }

            do {
                if let success = jsonObject.value(forKey: "code") as? Int {
                    if success == 200 {
                        let decoder = JSONDecoder()
                        decoder.keyDecodingStrategy = .convertFromSnakeCase
                        
                        let parseJSON = try decoder.decode(ContentAuthorizationOutputResponse.self, from: data)
                        postCompleted(.success((parseJSON, jsonObject)))
                    }
                    else
                    {
                        postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                    }
                } else {
                    postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as! String))))
                }
            }
            catch let error{
                postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                return
            }
        })
        task.resume()
    }
    
    //MARK: - Method to get Content Authorization.
     /// - Parameters:
     ///   - input: ContentAuthorizationInput
     ///   - postCompleted: AppFormOutputResponse
     
     
      func updateAmbienceSoundTrackDataTask( userName : String,companyName: String, custom_fields : [String : Any] , token: String, postCompleted: @escaping (Swift.Result<(UpdateProfileOutput, NSDictionary),MSError>) -> Void) {
         
 //        if MuviController.keyHash == "" {
 //            postCompleted(.failure(.authenticationError(code: 0, message: hashKeyErrorMsg)))
 //            return
 //        }
         let url = APIName.updateProfile
//          let url = "https://apigateway-staging.allthingsott.com/update-profile"
         var request = URLRequest(url: URL(string: url)!)
         
         let session = URLSession.shared
         request.httpMethod = "PUT"
         
         let boundary = UUID().uuidString
         
         
         var bodyString = generateRequestBodyString(named: "username", value: userName, using: boundary)
         bodyString.append(generateRequestBodyString(named: "company_name", value: companyName, using: boundary))
         do{
             let customFieldsData = try JSONSerialization.data(withJSONObject: custom_fields)
             
             let customFieldsString = String(data: customFieldsData, encoding: .utf8) ?? ""
             bodyString.append(generateRequestBodyString(named: "custom_fields", value: customFieldsString, using: boundary))
         }catch{
             postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
         }
         

         
         var paramData:Data = bodyString.data(using: .utf8)!
         
         request.httpBody = paramData
         
         let jwtToken = "Bearer " + token
         request.setValue(jwtToken, forHTTPHeaderField: "Authorization")
         request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
         
         let task = session.uploadTask(with: request, from: paramData) { (data, response, error) in
             var jsonObject : NSDictionary!
             guard let data = data else {
                 postCompleted(.failure(.invalidResponseError(code: 0, message: "No Data Found")))
                 return
             }
             do {
                 jsonObject = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                 
             } catch let myJSONError {
                 postCompleted(.failure(.apiError(code: 0, message: myJSONError.localizedDescription)))
             }
             
             if jsonObject == nil {
                 postCompleted(.failure(.apiError(code: 0, message: "Data is in invalid format")))
                 return
             }
             
             do {
                 if let success = jsonObject.value(forKey: "code") as? Int {
                     if success == 200 {
                         let decoder = JSONDecoder()
                         decoder.keyDecodingStrategy = .convertFromSnakeCase
                         let parseData = try decoder.decode(UpdateProfileOutput.self, from: data)
                         postCompleted(.success((parseData, jsonObject)))
                     }
                     else
                     {
                         postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as? String) ?? "")))
                     }
                 } else {
                     postCompleted(.failure(.invalidResponseError(code: jsonObject.value(forKey: "code") as! Int, message: (jsonObject.value(forKey: "message") as? String) ?? "")))
                 }
             }
             catch let error{
                 postCompleted(.failure(.decodingError(code: 0, message: error.localizedDescription)))
                 return
             }
         }
         task.resume()
     }


    
    
    
}
