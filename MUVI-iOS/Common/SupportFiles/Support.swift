//
//  Support.swift
//  InfiniteScrollViewDemoSwift
//
//  Created by pronebird on 4/15/18.
//  Copyright © 2018 pronebird. All rights reserved.
//

import Foundation

enum ResultHome<T, E: Error> {
    case ok(T)
    case error(E)
}

enum FetchError: Error {
    case load(Error)
    case noData
    case deserialization(Error)
}

enum TextFields {
    case txtEmail
    case txtPassword
    case txtNewPassword
    case txtFullName
    case txtConfirmPassword
    case txtMobile
    case txtCountryCode
}

extension FetchError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .load(_):
            return NSLocalizedString("fetchError.load", comment: "")
        case .deserialization(_):
            return NSLocalizedString("fetchError.deserialization", comment: "")
        case .noData:
            return NSLocalizedString("fetchError.noData", comment: "")
        }
    }
}

func handleFetchResponse<T: Decodable>(data: Data?, networkError: Error?) -> ResultHome<T, FetchError> {
    if let networkError = networkError {
        return .error(FetchError.load(networkError))
    }
    
    guard let data = data else {
        return .error(FetchError.noData)
    }
    
    do {
        let response = try JSONDecoder().decode(T.self, from: data)
        return .ok(response)
    } catch {
        return .error(FetchError.deserialization(error))
    }
}
