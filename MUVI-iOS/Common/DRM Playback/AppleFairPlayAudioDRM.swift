//
//  AppleFairPlayAudioDRM.swift
//  Sapphire
//
//  Created by Anshuman Das on 04/11/26.
//  Copyright © 2026 Muvi. All rights reserved.
//


import Foundation
import AVFoundation

final class AppleFairPlayAudioDRM: NSObject {

    static let shared = AppleFairPlayAudioDRM()

    private var asset: AVURLAsset?
    private var resourceLoaderDelegate: FairPlayResourceLoader?
    
    private var playerItemObserver: NSKeyValueObservation?
    private var playerTimeControlObserver: NSKeyValueObservation?

    private override init() {
        super.init()
    }

    func play(
        audioURL: String,
        licenseURL: String,
        manager: AudioPlayerManager
    ) {
        guard let url = URL(string: audioURL),
              let scheme = url.scheme?.lowercased(),
              ["https", "http"].contains(scheme) else {
            print("FairPlay: Invalid audio URL")
            return
        }

        guard !licenseURL.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {
            print("FairPlay: License URL missing")
            return
        }

        let asset = AVURLAsset(url: url)

        let loader = FairPlayResourceLoader(
            licenseURL: licenseURL
        )

        asset.resourceLoader.setDelegate(
            loader,
            queue: DispatchQueue.main
        )

        // Keep strong references while playback is active.
        self.asset = asset
        self.resourceLoaderDelegate = loader

        let playerItem = AVPlayerItem(asset: asset)

        // Reuse the existing player.
        manager.player?.pause()

        if manager.player == nil {
            manager.player = AVPlayer()
        }
        
        manager.player?.replaceCurrentItem(with: playerItem)

        // Observe player item status
        playerItemObserver = playerItem.observe(
            \.status,
            options: [.initial, .new]
        ) { item, _ in

            switch item.status {
            case .readyToPlay:
                print("FairPlay: Player item READY")

            case .failed:
                print("FairPlay: Player item FAILED")
                print("FairPlay error:", item.error as Any)

                if let error = item.error as NSError? {
                    print("Error domain:", error.domain)
                    print("Error code:", error.code)
                    print("Error details:", error.userInfo)
                }

                if let events = item.errorLog()?.events {
                    for event in events {
                        print("FairPlay error log:", event.errorComment ?? "")
                    }
                }

            case .unknown:
                print("FairPlay: Player item UNKNOWN")

            @unknown default:
                break
            }
        }

        // Observe whether AVPlayer is actually playing
        playerTimeControlObserver = manager.player?.observe(
            \.timeControlStatus,
            options: [.initial, .new]
        ) { player, _ in

            switch player.timeControlStatus {
            case .playing:
                print("FairPlay: AVPlayer PLAYING")

            case .paused:
                print("FairPlay: AVPlayer PAUSED")

            case .waitingToPlayAtSpecifiedRate:
                print("FairPlay: AVPlayer WAITING")
                print(
                    "Waiting reason:",
                    player.reasonForWaitingToPlay as Any
                )

            @unknown default:
                break
            }
        }

        manager.player?.volume = 1.0
        manager.player?.isMuted = false
        manager.player?.play()
        
        print("FairPlay: DRM audio playback requested")
    }
}

// MARK: - FairPlay Resource Loader
final class FairPlayResourceLoader: NSObject, AVAssetResourceLoaderDelegate {

    private let licenseURL: String
    private let session: URLSession

    init(licenseURL: String) {
        self.licenseURL = licenseURL
        self.session = URLSession.shared
        super.init()
    }

    func resourceLoader(
        _ resourceLoader: AVAssetResourceLoader,
        shouldWaitForLoadingOfRequestedResource
            loadingRequest: AVAssetResourceLoadingRequest
    ) -> Bool {

        guard let requestURL = loadingRequest.request.url,
              requestURL.scheme?.lowercased() == "skd" else {
            return false
        }

        print("FairPlay: Received SKD key request")

        // 1. Load certificate from app bundle.
        guard let certificateURL = Bundle.main.url(
            forResource: "fairplay",
            withExtension: "cer"
        ) else {
            finishWithError(
                loadingRequest,
                message: "fairplay.cer not found in app bundle"
            )
            return true
        }

        // 2. Validate license endpoint.
        guard let licenseEndpoint = URL(string: licenseURL),
              licenseEndpoint.scheme?.lowercased() == "https" else {
            finishWithError(
                loadingRequest,
                message: "Invalid HTTPS license URL"
            )
            return true
        }

        do {
            let certificateData = try Data(
                contentsOf: certificateURL
            )

            guard !certificateData.isEmpty else {
                finishWithError(
                    loadingRequest,
                    message: "FairPlay certificate is empty"
                )
                return true
            }

            // 3. Extract content ID from SKD URL.
            // Adjust this to match your DRM provider's
            // content identifier requirements.
            let contentID = requestURL.host
                ?? requestURL.absoluteString

            let contentIDData = Data(contentID.utf8)

            // 4. Generate SPC using the certificate.
            let spcData = try loadingRequest
                .streamingContentKeyRequestData(
                    forApp: certificateData,
                    contentIdentifier: contentIDData,
                    options: nil
                )

            print("FairPlay: SPC generated")

            // 5. Send SPC to the license server.
            var request = URLRequest(
                url: licenseEndpoint
            )

            request.httpMethod = "POST"
            request.timeoutInterval = 30
            request.httpBody = spcData

            request.setValue(
                "application/octet-stream",
                forHTTPHeaderField: "Content-Type"
            )

            session.dataTask(with: request) {
                [weak self] data, response, error in

                if let error = error {
                    loadingRequest.finishLoading(
                        with: error
                    )
                    return
                }

                guard let httpResponse =
                        response as? HTTPURLResponse else {
                    self?.finishWithError(
                        loadingRequest,
                        message: "Invalid license server response"
                    )
                    return
                }

                guard (200...299).contains(
                    httpResponse.statusCode
                ) else {
                    self?.finishWithError(
                        loadingRequest,
                        message:
                            "License server HTTP \(httpResponse.statusCode)"
                    )
                    return
                }
                
                print("FairPlay: CKC size =", data?.count)

                guard let ckcData = data,
                      !ckcData.isEmpty else {
                    self?.finishWithError(
                        loadingRequest,
                        message: "Empty CKC response"
                    )
                    return
                }

                // 6. Supply CKC to AVFoundation.
                loadingRequest.dataRequest?.respond(
                    with: ckcData
                )

                loadingRequest.finishLoading()

                print("FairPlay: CKC loaded successfully")

            }.resume()

        } catch {
            print(
                "FairPlay: SPC generation failed: \(error)"
            )

            loadingRequest.finishLoading(
                with: error
            )
        }

        return true
    }

    private func finishWithError(
        _ loadingRequest: AVAssetResourceLoadingRequest,
        message: String
    ) {
        print("FairPlay Error: \(message)")

        let error = NSError(
            domain: "FairPlayAudioDRM",
            code: -1,
            userInfo: [
                NSLocalizedDescriptionKey: message
            ]
        )

        loadingRequest.finishLoading(
            with: error
        )
    }
}

