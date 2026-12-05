//
//  PallyConFairPlayAudioDRM.swift
//  Sapphire
//
//  Created by Anshuman Das on 04/11/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import AVFoundation

final class PallyConFairPlayDRM: NSObject {
    
    static let shared = PallyConFairPlayDRM()
    
    private var asset: AVURLAsset?
    private var loader: PallyConResourceLoader?
    private var itemObserver: NSKeyValueObservation?
    private var controlObserver: NSKeyValueObservation?
    
    private override init() { super.init() }
    
    func play(audioURL: String, licenseURL: String, drmToken: String?, manager: AudioPlayerManager) {
        guard let url = URL(string: audioURL),
              ["https", "http"].contains(url.scheme?.lowercased() ?? "") else {
            print("PallyCon: invalid audio URL"); return
        }
        
        itemObserver?.invalidate()
        controlObserver?.invalidate()
        
        // Token: explicit param wins, else take it from the license URL query (same as video)
        let token = (drmToken?.isEmpty == false) ? drmToken
        : Self.queryValue(licenseURL, "pallycon-customdata-v2")
        
        let asset = AVURLAsset(url: url)
        let loader = PallyConResourceLoader(drmToken: token)
        asset.resourceLoader.setDelegate(loader, queue: loader.queue)
        self.asset = asset
        self.loader = loader
        
        let item = AVPlayerItem(asset: asset)
        
        if manager.player == nil { manager.player = AVPlayer() }

        manager.player?.pause()

        // Update AudioPlayerManager's current track BEFORE replacing the player item.
        manager.updateCurrentTrackForDRM(urlString: audioURL)

        manager.player?.replaceCurrentItem(with: item)

        itemObserver = item.observe(\.status, options: [.initial, .new]) { item, _ in
            if item.status == .failed {
                let e = item.error as NSError?
                print("PallyCon: item failed", e?.domain ?? "", e?.code ?? 0)
            } else if item.status == .readyToPlay {
                print("PallyCon: item ready")
            }
        }

        manager.player?.volume = 1.0
        manager.player?.isMuted = false
        manager.player?.play()
        
        // Notify registered AudioPlayerManager callbacks.
        manager.play(updateNowPlayingInfo: true)
    }
    
    static func queryValue(_ urlString: String, _ name: String) -> String? {
        URLComponents(string: urlString)?.queryItems?.first(where: { $0.name == name })?.value
    }
}

final class PallyConResourceLoader: NSObject, AVAssetResourceLoaderDelegate {
    
    let queue = DispatchQueue(label: "pallycon.audio.loader")
    private let drmToken: String?
    
    private static let certURL    = URL(string: "https://license.pallycon.com/ri/fpsKeyManager.do?siteId=PPKT")!
    private static let licenseURL = URL(string: "https://license.pallycon.com/ri/licenseManager.do")!
    private static var cachedCert: Data?
    
    init(drmToken: String?) {
        self.drmToken = drmToken
        super.init()
    }
    
    func resourceLoader(_ resourceLoader: AVAssetResourceLoader,
                        shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest) -> Bool {
        handle(loadingRequest)
    }
    
    func resourceLoader(_ resourceLoader: AVAssetResourceLoader,
                        shouldWaitForRenewalOfRequestedResource renewalRequest: AVAssetResourceRenewalRequest) -> Bool {
        handle(renewalRequest)
    }
    
    private func handle(_ req: AVAssetResourceLoadingRequest) -> Bool {
        guard let url = req.request.url, url.scheme == "skd" else { return false }
        
        // Content ID exactly as the video player does it (case preserved)
        let full = url.absoluteString
        let assetID = String(full.dropFirst("skd://".count))
        guard let assetIDData = assetID.data(using: .utf8) else { return false }
        
        guard let token = drmToken, !token.isEmpty else {
            fail(req, "Missing pallycon-customdata-v2 token"); return true
        }
        
        fetchCertificate { [weak self] cert in
            guard let self = self, let cert = cert else {
                self?.fail(req, "Could not fetch FairPlay certificate"); return
            }
            do {
                let spc = try req.streamingContentKeyRequestData(forApp: cert,
                                                                 contentIdentifier: assetIDData,
                                                                 options: nil)
                self.requestCKC(spc: spc, token: token, req: req)
            } catch {
                print("PallyCon: SPC failed", error)
                req.finishLoading(with: error)
            }
        }
        return true
    }
    
    private func fetchCertificate(_ done: @escaping (Data?) -> Void) {
        if let c = Self.cachedCert { done(c); return }
        var r = URLRequest(url: Self.certURL)
        r.httpMethod = "POST"
        r.timeoutInterval = 10
        URLSession.shared.dataTask(with: r) { data, resp, err in
            guard err == nil, (resp as? HTTPURLResponse)?.statusCode == 200,
                  let data = data, let cert = Data(base64Encoded: data) else {
                print("PallyCon: cert fetch failed", err as Any); done(nil); return
            }
            self.queue.async { Self.cachedCert = cert; done(cert) }
        }.resume()
    }
    
    private func requestCKC(spc: Data, token: String, req: AVAssetResourceLoadingRequest) {
        var r = URLRequest(url: Self.licenseURL)
        r.httpMethod = "POST"
        r.timeoutInterval = 15
        r.addValue(token, forHTTPHeaderField: "pallycon-customdata-v2")
        r.httpBody = ("spc=" + spc.base64EncodedString()).data(using: .utf8)   // same as video
        
        URLSession.shared.dataTask(with: r) { [weak self] data, resp, err in
            if let err = err { req.finishLoading(with: err); return }
            let code = (resp as? HTTPURLResponse)?.statusCode ?? -1
            guard code == 200, let data = data else {
                self?.fail(req, "License HTTP \(code): \(String(data: data ?? Data(), encoding: .utf8) ?? "")")
                return
            }
            print("PallyCon: license response:", String(data: data, encoding: .utf8) ?? "<binary>")
            guard let ckc = Data(base64Encoded: data) else {   // same as video
                self?.fail(req, "CKC base64 decode failed"); return
            }
            req.contentInformationRequest?.contentType = AVStreamingKeyDeliveryContentKeyType
            req.dataRequest?.respond(with: ckc)
            req.finishLoading()
            print("PallyCon: CKC delivered", ckc.count)
        }.resume()
    }
    
    private func fail(_ req: AVAssetResourceLoadingRequest, _ msg: String) {
        print("PallyCon error:", msg)
        req.finishLoading(with: NSError(domain: "PallyConFairPlay", code: -1,
                                        userInfo: [NSLocalizedDescriptionKey: msg]))
    }
}
