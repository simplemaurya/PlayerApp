//
//  ChatModel.swift
//  MUVI-iOS
//
//  Created by Abdul Jaafar on 19/05/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK
import IQKeyboardManager

class ChatModel {
    
    var pinMessageData: PinnedMessageResponse?
    var allChatData: GetAllChatInfoOutput?
    var onChatContentReady: (() -> Void)?
    var onStateChanged: (() -> Void)?
    
    var currentContentUuid: String = "" {
        didSet {
            guard oldValue != currentContentUuid else { return }
            prepareInitialState()
        }
    }
    
    var shouldShowGuestUI: Bool = true
    var isGuestFormVisible: Bool = false
    var isMessageLinkClickable: Bool = false
    
    var pinnedMessage: LiveChatMessage?
    
    var selectedDeleteMsg: LiveChatMessage?

    var messages: [LiveChatMessage] = [ ]
    
    var hasChatAccess: Bool {
        return !UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN).isEmpty ||
            !UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN).isEmpty
    }
    
    func prepareInitialState() {
        if hasChatAccess {
            fetchChatRoomInfoIfNeeded()
        } else {
            showGuestFormUI()
        }
    }
    
    func showGuestUI() {
        shouldShowGuestUI = true
        isGuestFormVisible = false
        notifyStateChanged()
    }
    
    func showGuestFormUI() {
        IQKeyboardManager.shared().isEnabled = true
        shouldShowGuestUI = true
        isGuestFormVisible = true
        notifyStateChanged()
    }
    
    func showChatContentUI() {
        shouldShowGuestUI = false
        isGuestFormVisible = false
        notifyChatContentReady()
    }
    
    func clearGuestForm() {
        showGuestUI()
    }
    
    func removePinnedMessage() {
        pinnedMessage = nil
        notifyStateChanged()
    }
    
    func mergeMessages(_ newMessages: [LiveChatMessage]) {
        var mergedMessages: [LiveChatMessage] = []
        var messageIndexById: [String: Int] = [:]

        (messages + newMessages).forEach { message in
            let messageId = uniqueMessageId(for: message)
            guard !messageId.isEmpty else { return }

            if let existingIndex = messageIndexById[messageId] {
                mergedMessages[existingIndex] = message
            } else {
                messageIndexById[messageId] = mergedMessages.count
                mergedMessages.append(message)
            }
        }

        messages = mergedMessages.sortedByDate(latestFirst: false)
    }

    func removeMessage(withId id: String) {
        let messageId = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !messageId.isEmpty else { return }

        messages.removeAll {
            $0.id == messageId || $0.messageId == messageId
        }
    }

    private func uniqueMessageId(for message: LiveChatMessage) -> String {
        let id = message.id.trimmingCharacters(in: .whitespacesAndNewlines)
        if !id.isEmpty {
            return id
        }

        return message.messageId.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func submitGuest(fullName: String, email: String, completionHandler: @escaping (String?) -> Void) {
        guard !fullName.isEmpty else {
            completionHandler("Please enter full name.")
            return
        }
        
        guard !email.isEmpty else {
            completionHandler("Please enter email address.")
            return
        }
        
        guard isValidEmail(email) else {
            completionHandler("Please enter a valid email address.")
            return
        }
        
        IQKeyboardManager.shared().isEnabled = false
        UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: fullName)
        UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS, value: email)
        NotificationCenter.default.post(name: .chatGuestProfileDidChange, object: nil)

        guard UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN).isEmpty else {
            completionHandler(nil)
            self.fetchChatRoomInfoIfNeeded()
            return
        }

        getChatAuthForGuest { [weak self] result in
            guard let self = self, result != nil else {
                completionHandler(nil)
                return
            }
            completionHandler(nil)
            self.fetchChatRoomInfoIfNeeded()
        }
    }
    
    private func isValidEmail(_ value: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: value)
    }
    
    private func fetchChatRoomInfoIfNeeded() {
        guard hasChatAccess, !currentContentUuid.isEmpty else { return }
        
        guard UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN).isEmpty else {
            self.getEnablePinMessage()
            self.getEnableClickableURL { _ in }
            self.getAllChat()
            SocketManager.shared.joinRoom()
            self.showChatContentUI()
            return
        }

        getChatAuthForGuest { [weak self] result in
            if result != nil {
                self?.getEnablePinMessage()
                self?.getEnableClickableURL { _ in }
                self?.getAllChat()
                SocketManager.shared.joinRoom()
                self?.showChatContentUI()
            }
        }
    }
    
    private func notifyChatContentReady() {
        DispatchQueue.main.async { [weak self] in
            self?.onChatContentReady?()
            self?.onStateChanged?()
        }
    }
    
    private func notifyStateChanged() {
        DispatchQueue.main.async { [weak self] in
            self?.onStateChanged?()
        }
    }
    
    func getChatAuthForGuest(completionHandler: @escaping (ChatAuthOutput?) -> Void) {
        
        ProgressIndicator.shared.show()
        let appToken = UDConstant.getStringFromDefaults(key: "app_token")
        
        ApiGateway.shared.getChatAuthForGuest { output, error in
            ProgressIndicator.shared.hide()
            
            if let output = output {
                UDConstant.setStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN, value: output.data?.authKey ?? "")
                NotificationCenter.default.post(name: .chatGuestProfileDidChange, object: nil)
                completionHandler(output)
                
            } else if let _ = error {
                completionHandler(nil)
            }
        }
    }
    
    func getChatRoomInfo(contentUuid: String, completionHandler: @escaping (ChatRoomInfoOutput?) -> Void) {
        
        ProgressIndicator.shared.show()
        
        ApiGateway.shared.getChatRoomInfo(contentUuid: contentUuid) { output, error in
            ProgressIndicator.shared.hide()
            
            if let output = output {
                UDConstant.setStringFromDefaults(key: UDKey.CHAT_ROOM_KEY, value: output.data?.roomKey ?? "")
                completionHandler(output)
                
            } else if let _ = error {
                completionHandler(nil)
            }
        }
    }
    
    func getAllChat() {
        
        let authToken = UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN)
        let roomkey = UDConstant.getStringFromDefaults(key: UDKey.CHAT_ROOM_KEY)
        guard !authToken.isEmpty, !roomkey.isEmpty else { return }
        
        ProgressIndicator.shared.show()

        ApiGateway.shared.getAllChat { output, error in
            ProgressIndicator.shared.hide()
            
            if let output = output {
                self.allChatData = output
                self.mergeMessages(output.data?.compactMap { LiveChatMessage(chat: $0) } ?? [])
                self.notifyStateChanged()
                
            } else if let _ = error { }
        }
    }
    
    func getEnablePinMessage() {
         
        ProgressIndicator.shared.show()
        let authToken = UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN)
        let roomkey = UDConstant.getStringFromDefaults(key: UDKey.CHAT_ROOM_KEY)

        
        ApiGateway.shared.getEnablePinMessage { [weak self] output, error in
            ProgressIndicator.shared.hide()
            
            if let output = output {
                if let outputData = output.data {
                    self?.pinMessageData = output
                    self?.pinnedMessage = LiveChatMessage(id: outputData.id ?? "",
                                                         userId: "",
                                                         messageId: "\(outputData.msgId ?? 0)",
                                                         name: outputData.customerName ?? "",
                                                         time: "",
                                                         message: outputData.msg ?? "",
                                                         imageURL: "")
                } else {
                    self?.pinMessageData = nil
                    self?.pinnedMessage = nil
                }
                self?.notifyStateChanged()
                
            } else if let _ = error { }
        }
    }
    
    func getEnableClickableURL(completionHandler: @escaping (Bool) -> Void) {
        ProgressIndicator.shared.show()
        ApiGateway.shared.getEnableClickableURL { isEnabled, error in
            ProgressIndicator.shared.hide()

            if error == nil {
                self.isMessageLinkClickable = isEnabled
                DispatchQueue.main.async {
                    self.onStateChanged?()
                }
                if isEnabled {
                    print("✅ Message links enabled")
                } else {
                    print("❌ Message links disabled")
                }
                completionHandler(isEnabled)
            } else {
                completionHandler(false)
            }
        }
    }
}
