//
//  FairPlayKeyManager.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 29/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import AVFoundation

final class FairPlayKeyManager: NSObject, AVContentKeySessionDelegate {
    private let session = AVContentKeySession(keySystem: .fairPlayStreaming)
    private let certificateURL: URL
    private let licenseURL: URL
    private let headers: [String: String]
    private let queue = DispatchQueue(label: "fairplay.key.queue")
    private var cachedCertificate: Data?

    init(certificateURL: URL, licenseURL: URL, headers: [String: String] = [:]) {
        self.certificateURL = certificateURL
        self.licenseURL = licenseURL
        self.headers = headers
        super.init()
        session.setDelegate(self, queue: queue)
    }

    func attach(to asset: AVURLAsset) {
        session.addContentKeyRecipient(asset)
    }

    // MARK: AVContentKeySessionDelegate
    func contentKeySession(_ session: AVContentKeySession, didProvide keyRequest: AVContentKeyRequest) {
        handle(keyRequest)
    }

    func contentKeySession(_ session: AVContentKeySession, didProvideRenewingContentKeyRequest keyRequest: AVContentKeyRequest) {
        handle(keyRequest)
    }

    func contentKeySession(_ session: AVContentKeySession, contentKeyRequest keyRequest: AVContentKeyRequest, didFailWithError err: Error) {
        print("FairPlay key request failed: \(err)")
    }

    // MARK: Key flow
    private func handle(_ request: AVContentKeyRequest) {
        guard let skd = request.identifier as? String,
              let assetID = skd.replacingOccurrences(of: "skd://", with: "").data(using: .utf8) else {
            request.processContentKeyResponseError(Self.error("Invalid key identifier"))
            return
        }

        fetchCertificate { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let e):
                request.processContentKeyResponseError(e)
            case .success(let cert):
                request.makeStreamingContentKeyRequestData(forApp: cert,
                                                           contentIdentifier: assetID,
                                                           options: [AVContentKeyRequestProtocolVersionsKey: [1]]) { spc, error in
                    guard let spc = spc else {
                        request.processContentKeyResponseError(error ?? Self.error("No SPC"))
                        return
                    }
                    self.fetchCKC(spc: spc) { ckcResult in
                        switch ckcResult {
                        case .success(let ckc):
                            request.processContentKeyResponse(AVContentKeyResponse(fairPlayStreamingKeyResponseData: ckc))
                        case .failure(let e):
                            request.processContentKeyResponseError(e)
                        }
                    }
                }
            }
        }
    }

    private func fetchCertificate(_ completion: @escaping (Result<Data, Error>) -> Void) {
        if let c = cachedCertificate { return completion(.success(c)) }
        URLSession.shared.dataTask(with: certificateURL) { data, _, error in
            if let data = data { self.cachedCertificate = data; completion(.success(data)) }
            else { completion(.failure(error ?? Self.error("No certificate"))) }
        }.resume()
    }

    private func fetchCKC(spc: Data, completion: @escaping (Result<Data, Error>) -> Void) {
        var req = URLRequest(url: licenseURL)
        req.httpMethod = "POST"
        req.httpBody = spc   // some providers want base64 or JSON-wrapped SPC, check their docs
        req.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        headers.forEach { req.setValue($1, forHTTPHeaderField: $0) }

        URLSession.shared.dataTask(with: req) { data, _, error in
            if let data = data { completion(.success(data)) }   // decode here if the server returns base64/JSON
            else { completion(.failure(error ?? Self.error("No CKC"))) }
        }.resume()
    }

    private static func error(_ msg: String) -> NSError {
        NSError(domain: "FairPlay", code: -1, userInfo: [NSLocalizedDescriptionKey: msg])
    }
}
