//
//  SocketManager.swift
//  MUVI-iOS
//
//  Created by Abdul Jaafar on 28/04/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import Starscream
import UIKit
import Muvi6APISDK

// MARK: - Delegate
protocol SocketManagerDelegate: AnyObject {
    func socketDidConnect()
    func socketDidDisconnect(reason: String?, code: UInt16?)
    func socketDidReceiveMessage(_ message: String)
    func socketDidError(_ error: Error?)
}

final class SocketManager: NSObject {

    // MARK: - Singleton
    static let shared = SocketManager()

    // MARK: - Delegate (weak to avoid retain cycles)
    weak var delegate: SocketManagerDelegate?

    // MARK: - Properties
    private var socket: Starscream.WebSocket?
    private let socketQueue = DispatchQueue(label: "com.socket.queue")
    private let liveChatBaseUrl: String = Utility.shared.isStaging ? "wss://chat-staging.muvistaging.com/ws/chat/dm/v1" : "wss://chat.muvi.com/ws/chat/dm/v1"

    private var request: URLRequest?

    private var reconnectAttempts = 0
    private let maxReconnectAttempts = 10
    private let healthCheckInterval: TimeInterval = 5 * 60
    private let healthCheckTimeout: TimeInterval = 15

    private var isManuallyDisconnected = false
    private var isConnecting = false
    private var isWaitingForPong = false
    private var healthCheckSequence = 0
    private var healthCheckTimer: DispatchSourceTimer?
    private var lastBackgroundDate: Date?
    private var messageQueue: [String] = []

    private(set) var isConnected = false

    // MARK: - Init
    private override init() {
        super.init()
        setupLifecycleObservers()
    }

    // MARK: - Public API

    func configure() {
        guard let url = URL(string: liveChatBaseUrl) else { return }
        self.request = URLRequest(url: url)
    }

    func joinRoom() {
        let room = UDConstant.getStringFromDefaults(key: UDKey.CHAT_ROOM_KEY)
        guard !room.isEmpty else { return }
        let payload: [String: Any] = [
            "command": "join",
            "room": room
        ]
        
        do {
            
            let data = try JSONSerialization.data(withJSONObject: payload, options: [])
            
            if let jsonString = String(data: data, encoding: .utf8) {
                
                print("Joining room =====> \(jsonString)")
                send(message: jsonString)
            }
            
        } catch {
            print("Join Room Error =====> \(error.localizedDescription)")
        }
    }
    
    func sendMessage(_ input: SendMessageInput) {
        
        guard !input.message.isEmpty else { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy HH:mm:ss"
        
        let currentDate = formatter.string(from: Date())
        
        let payload: [String: Any] = [
            "command": "send",
            "room": input.roomId,
            "message": input.message,
            "from_user": input.userId,
            "authKey": input.authKey,
            "server_info": input.serverInfo,
            "chat_time": currentDate,
            "profileImageUrl": input.profileImageUrl,
            "userFullName": input.userFullName,
            "uniqueid": input.uniqueKey
        ]
        
        do {
            
            let data = try JSONSerialization.data(withJSONObject: payload, options: [])
            
            if let jsonString = String(data: data, encoding: .utf8) {
                
                print("📤 Sending =====> \(jsonString)")
                
                send(message: jsonString)
            }
            
        } catch {
            
            print("Send Message Error =====> \(error.localizedDescription)")
        }
    }
    
    func deleteMessage(
        messageId: String,
        userName: String,
        userId: String,
        authKey: String,
        serverInfo: String
    ) {
        
        let room = UDConstant.getStringFromDefaults(key: UDKey.CHAT_ROOM_KEY)
        
        guard !room.isEmpty else { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy HH:mm:ss"
        
        let currentDate = formatter.string(from: Date())
        
        let uniqueId = String(Int(Date().timeIntervalSince1970 * 1000))
        
        let payload: [String: Any] = [
            "command": "send",
            "room": room,
            "userFullName": userName,
            "message_id": messageId,
            "from_user": userId,
            "authKey": authKey,
            "server_info": serverInfo,
            "chat_time": currentDate,
            "profileImageUrl": "",
            "uniqueid": uniqueId
        ]
        
        do {
            
            let data = try JSONSerialization.data(withJSONObject: payload, options: [])
            
            if let jsonString = String(data: data, encoding: .utf8) {
                
                print("Deleting message =====> \(jsonString)")
                
                send(message: jsonString)
            }
            
        } catch {
            
            print("Delete Message Error =====> \(error.localizedDescription)")
        }
    }
    
    func connect() {
        guard let request else { return }

        socketQueue.async {
            self.isManuallyDisconnected = false
            self.startHealthCheckTimer()
            self.openSocket(with: request)
        }
    }

    func disconnect() {
        socketQueue.async {
            self.isManuallyDisconnected = true
            self.stopHealthCheckTimer()
            self.isConnecting = false
            self.isConnected = false
            self.reconnectAttempts = 0
            self.messageQueue.removeAll()

            let currentSocket = self.socket
            self.socket = nil
            currentSocket?.delegate = nil
            currentSocket?.disconnect()
        }
    }

    func send(message: String) {
        socketQueue.async {
            if self.isConnected {
                self.socket?.write(string: message)
            } else {
                self.messageQueue.append(message)
            }
        }
    }
}

// MARK: - WebSocketDelegate
extension SocketManager: WebSocketDelegate {    

    func didReceive(event: Starscream.WebSocketEvent, client: any Starscream.WebSocketClient) {
        switch event {

        case .connected:
            handleConnected()

        case .disconnected(let reason, let code):
            handleDisconnected(reason: reason, code: code)

        case .text(let string):
            DispatchQueue.main.async {
                self.delegate?.socketDidReceiveMessage(string)
            }

        case .pong:
            handlePong()

        case .error(let error):
            DispatchQueue.main.async {
                self.delegate?.socketDidError(error)
            }
            handleDisconnected(reason: nil, code: nil)

        case .viabilityChanged(let isViable):
            if !isViable {
                forceReconnect(reason: "Socket viability changed")
            }

        case .reconnectSuggested(let shouldReconnect):
            if shouldReconnect {
                forceReconnect(reason: "Starscream suggested reconnect")
            }

        case .cancelled:
            handleDisconnected(reason: "Cancelled", code: nil)

        case .peerClosed:
            handleDisconnected(reason: "Peer Closed", code: nil)

        default:
            break
        }
    }
}

// MARK: - Private Methods
private extension SocketManager {

    func openSocket(with request: URLRequest) {
        guard !isConnected, !isConnecting else { return }

        isConnecting = true

        let newSocket = WebSocket(request: request)
        newSocket.delegate = self
        socket = newSocket
        newSocket.connect()
    }

    func handleConnected() {
        socketQueue.async {
            self.isConnected = true
            self.isConnecting = false
            self.isWaitingForPong = false
            self.reconnectAttempts = 0
            self.startHealthCheckTimer()

            DispatchQueue.main.async {
                self.delegate?.socketDidConnect()
            }

            // Flush queued messages
            self.messageQueue.forEach {
                self.socket?.write(string: $0)
            }
            self.messageQueue.removeAll()
        }
    }

    func handleDisconnected(reason: String?, code: UInt16?) {
        socketQueue.async {
            self.isConnected = false
            self.isConnecting = false
            self.isWaitingForPong = false

            DispatchQueue.main.async {
                self.delegate?.socketDidDisconnect(reason: reason, code: code)
            }

            guard !self.isManuallyDisconnected else { return }
            self.scheduleReconnect()
        }
    }

    func scheduleReconnect() {
        guard reconnectAttempts < maxReconnectAttempts else { return }

        reconnectAttempts += 1
        let delay = pow(2.0, Double(reconnectAttempts))

        socketQueue.asyncAfter(deadline: .now() + delay) {
            guard let request = self.request, !self.isManuallyDisconnected else { return }
            self.openSocket(with: request)
        }
    }

    func startHealthCheckTimer() {
        guard healthCheckTimer == nil else { return }

        let timer = DispatchSource.makeTimerSource(queue: socketQueue)
        timer.schedule(deadline: .now() + healthCheckInterval, repeating: healthCheckInterval)
        timer.setEventHandler { [weak self] in
            self?.performHealthCheck()
        }

        healthCheckTimer = timer
        timer.resume()
    }

    func stopHealthCheckTimer() {
        healthCheckTimer?.setEventHandler {}
        healthCheckTimer?.cancel()
        healthCheckTimer = nil
        isWaitingForPong = false
    }

    func performHealthCheck() {
        guard !isManuallyDisconnected else {
            stopHealthCheckTimer()
            return
        }

        guard request != nil else { return }

        guard isConnected else {
            forceReconnect(reason: "Live chat health check found socket disconnected")
            return
        }

        guard !isWaitingForPong else {
            forceReconnect(reason: "Live chat health check ping timed out")
            return
        }

        isWaitingForPong = true
        healthCheckSequence += 1
        let currentSequence = healthCheckSequence

        socket?.write(ping: Data())

        socketQueue.asyncAfter(deadline: .now() + healthCheckTimeout) { [weak self] in
            guard let self = self else { return }
            guard self.isWaitingForPong,
                  self.healthCheckSequence == currentSequence,
                  !self.isManuallyDisconnected else { return }

            self.forceReconnect(reason: "Live chat health check did not receive pong")
        }
    }

    func handlePong() {
        socketQueue.async {
            self.isWaitingForPong = false
        }
    }

    func forceReconnect(reason: String) {
        socketQueue.async {
            guard !self.isManuallyDisconnected, let request = self.request else { return }

            print("Live chat socket reconnecting: \(reason)")

            self.isConnected = false
            self.isConnecting = false
            self.isWaitingForPong = false
            self.reconnectAttempts = 0

            self.socket?.delegate = nil
            self.socket?.forceDisconnect()
            self.socket = nil
            self.openSocket(with: request)
        }
    }
}

// MARK: - Lifecycle Handling
private extension SocketManager {

    func setupLifecycleObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
    }

    @objc func appDidBecomeActive() {
        socketQueue.async {
            guard !self.isManuallyDisconnected, let request = self.request else { return }

            let shouldForceReconnect = self.lastBackgroundDate.map {
                Date().timeIntervalSince($0) >= self.healthCheckInterval
            } ?? false

            self.lastBackgroundDate = nil
            self.startHealthCheckTimer()

            if shouldForceReconnect {
                self.forceReconnect(reason: "App returned after more than 5 minutes in background")
            } else if !self.isConnected {
                self.openSocket(with: request)
            } else {
                self.performHealthCheck()
            }
        }
    }

    @objc func appDidEnterBackground() {
        socketQueue.async {
            self.lastBackgroundDate = Date()
        }
    }
}
