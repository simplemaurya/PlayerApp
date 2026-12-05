//
//  ChatOverlayCell.swift
//  MUVI-iOS
//
//  Created by Abdul Jaafar on 21/04/26.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import ISEmojiView

extension Notification.Name {
    static let chatGuestProfileDidChange = Notification.Name("chatGuestProfileDidChange")
}

class ChatOverlayCell: UITableViewCell {

    static let identifier = "ChatOverlayCell"

    let chatView = ChatOverlayView() // the UI we built earlier
    
    var onInputTap: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        chatView.refreshAvatar()
        onInputTap = nil
    }

    private func setup() {
        contentView.addSubview(chatView)
        chatView.translatesAutoresizingMaskIntoConstraints = false
//        contentView.keyboardLayoutGuide.followsUndockedKeyboard = true
        NSLayoutConstraint.activate([
            chatView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            chatView.bottomAnchor.constraint(equalTo: contentView.keyboardLayoutGuide.topAnchor),
            chatView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            chatView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])

        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none
        
        // 👇 Add tap gesture to inputContainer
        chatView.isUserInteractionEnabled = true

        let tap = UITapGestureRecognizer(target: self, action: #selector(inputTapped))
        chatView.addGestureRecognizer(tap)
        
        chatView.chatTextField.isEnabled = false
        chatView.sendButton.isUserInteractionEnabled = false
        chatView.emojiButton.isUserInteractionEnabled = false
    }
    
    @objc private func inputTapped() {
        if !SocketManager.shared.isConnected {
            SocketManager.shared.configure()
            SocketManager.shared.connect()
        }
        onInputTap?()
    }
}


class ChatOverlayView: UIView, EmojiViewDelegate, UITextFieldDelegate {

    private let inputHeight: CGFloat = 40
    private let avatarSize: CGFloat = 40
    private let accessorySize: CGFloat = 30
    private let sendButtonSize: CGFloat = 25

    let titleLabel = UILabel()
    public let chatTextField = UITextField()
    private let avatarImageView = UIImageView()
    private let avatarInitialsLabel = UILabel()
    public let sendButton = UIButton(type: .custom)
    public let emojiButton = UIButton(type: .custom)
    let emojiView = EmojiView(keyboardSettings: KeyboardSettings(bottomType: .categories))
    var isEmojiVisible = false
    
    var onSendTap: ((String) -> Void)?

    private var titleTopConstraint: NSLayoutConstraint?
    private var inputTopToTitleConstraint: NSLayoutConstraint?
    private var inputTopToSuperviewConstraint: NSLayoutConstraint?
    private var inputBottomConstraint: NSLayoutConstraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func setTitleVisible(_ isVisible: Bool) {
        titleLabel.isHidden = !isVisible
        titleTopConstraint?.constant = isVisible ? 16 : 0
        inputTopToTitleConstraint?.isActive = isVisible
        inputTopToSuperviewConstraint?.isActive = !isVisible
        inputBottomConstraint?.isActive = isVisible
        setNeedsLayout()
    }

    private func setupUI() {

        // MARK: - Container Style
        self.backgroundColor = UIColor.placeHolderColor()
        self.layer.cornerRadius = 20

        // MARK: - Title
        titleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.LIVECHAT)
        titleLabel.textColor = UIColor.textColor()
        titleLabel.font = UIFont.lblHeader().withSize(16)
        

        // MARK: - Input Container
        chatTextField.setTextFieldDefaultProperty(font:UIFont.normalText().withSize(16),backgroundColor: UIColor.placeHolderColor().lighter(by: 15) ?? UIColor.placeHolderColor(),attributedPlaceholder: NSAttributedString(string:LanguageTranslation.shared.getLangString(key: LanguageKey.SENDMESSAGE), attributes: [NSAttributedString.Key.foregroundColor: UIColor.textColor().withAlphaComponent(0.5)]))

        chatTextField.layer.cornerRadius = inputHeight / 2
        chatTextField.delegate = self
        chatTextField.inputAccessoryView = UIView(frame: .zero)
        chatTextField.inputAssistantItem.leadingBarButtonGroups = []
        chatTextField.inputAssistantItem.trailingBarButtonGroups = []
        chatTextField.returnKeyType = .done
        
        emojiView.translatesAutoresizingMaskIntoConstraints = false
        emojiView.delegate = self

        // MARK: - Avatar
        configureAvatar()
        let size = accessorySize

        // LEFT BUTTON
        emojiButton.setImage(UIImage(named: "smile")?.withRenderingMode(.alwaysTemplate), for: .normal)
        emojiButton.frame = CGRect(x: 0, y: 0, width: size, height: size)
        emojiButton.addTarget(self, action: #selector(leftTapped), for: .touchUpInside)
        emojiButton.tintColor = UIColor.white
        

        let leftBtnContainer = UIView(frame: CGRect(x: 0, y: 0, width: accessorySize + 8, height: inputHeight))
        emojiButton.center = leftBtnContainer.center
        leftBtnContainer.addSubview(emojiButton)
        
        chatTextField.leftView = leftBtnContainer
        chatTextField.leftViewMode = .always

        // RIGHT BUTTON
        sendButton.frame = CGRect(x: 0, y: 0, width: sendButtonSize, height: sendButtonSize)

        // Arrow icon (SF Symbol)
        sendButton.setImage(UIImage(systemName: "arrow.up"), for: .normal)

        // Style
        sendButton.backgroundColor = UIColor.btnBackgroundColor()
        sendButton.tintColor = UIColor.textColor()
        sendButton.layer.cornerRadius = sendButtonSize / 2
        sendButton.clipsToBounds = true
        sendButton.isEnabled = false

        // Adjust icon size inside circle
        sendButton.imageEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)

        sendButton.addTarget(self, action: #selector(rightTapped), for: .touchUpInside)

        let rightBtnContainer = UIView(frame: CGRect(x: 0, y: 0, width: sendButtonSize + 8, height: inputHeight))
        sendButton.center = rightBtnContainer.center
        rightBtnContainer.addSubview(sendButton)

        chatTextField.rightView = rightBtnContainer
        chatTextField.rightViewMode = .always

        // MARK: - Add Views
        addSubview(titleLabel)
        addSubview(chatTextField)
        addSubview(avatarImageView)
        addSubview(avatarInitialsLabel)

        // Disable autoresizing
        [titleLabel, chatTextField, avatarImageView, avatarInitialsLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        setupConstraints()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(chatGuestProfileDidChange),
            name: .chatGuestProfileDidChange,
            object: nil
        )
        
        chatTextField.addTarget(
            self,
            action: #selector(textFieldDidChange),
            for: .editingChanged
        )
    }

    func refreshAvatar() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.refreshAvatar()
            }
            return
        }
        let hasText = chatTextField.text == ""
        sendButton.isEnabled = !hasText
        sendButton.alpha = hasText ? 0.5 : 1.0

        configureAvatar()
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {

        // Remove leading spaces
        if let text = textField.text {
            let trimmedLeading = text.replacingOccurrences(
                of: #"^\s+"#,
                with: "",
                options: .regularExpression
            )

            if trimmedLeading != text {
                textField.text = trimmedLeading
            }
        }

        let hasText = !(textField.text?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty ?? true)

        sendButton.isEnabled = hasText
        sendButton.alpha = hasText ? 1.0 : 0.5
    }
    
    @objc private func chatGuestProfileDidChange() {
        refreshAvatar()
    }
    
    @objc func leftTapped() {
        isEmojiVisible.toggle()

        if isEmojiVisible {
            chatTextField.becomeFirstResponder()
            chatTextField.inputView = emojiView
            chatTextField.reloadInputViews()
        } else {
            chatTextField.inputView = nil
            chatTextField.keyboardType = .default
            chatTextField.reloadInputViews()
        }
        
        chatTextField.reloadInputViews()
    }

    @objc func rightTapped() {
        print("Right button tapped")
        guard let text = chatTextField.text else { return }
        self.onSendTap?(text)
        chatTextField.text = ""

        sendButton.isEnabled = false
        sendButton.alpha = 0.5

        chatTextField.resignFirstResponder()
    }

    private func setupConstraints() {
        titleTopConstraint = titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16)
        inputTopToTitleConstraint = chatTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8)
        inputTopToSuperviewConstraint = chatTextField.topAnchor.constraint(equalTo: topAnchor, constant: 8)
        inputBottomConstraint = chatTextField.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)

        NSLayoutConstraint.activate([

            // Title
            titleTopConstraint!,
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),

            // Input container
            inputTopToTitleConstraint!,
            chatTextField.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 6),
            chatTextField.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            chatTextField.heightAnchor.constraint(equalToConstant: inputHeight),
            inputBottomConstraint!,

            // Avatar
            avatarImageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            avatarImageView.centerYAnchor.constraint(equalTo: chatTextField.centerYAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: avatarSize),
            avatarImageView.heightAnchor.constraint(equalToConstant: avatarSize),

            avatarInitialsLabel.leadingAnchor.constraint(equalTo: avatarImageView.leadingAnchor),
            avatarInitialsLabel.trailingAnchor.constraint(equalTo: avatarImageView.trailingAnchor),
            avatarInitialsLabel.topAnchor.constraint(equalTo: avatarImageView.topAnchor),
            avatarInitialsLabel.bottomAnchor.constraint(equalTo: avatarImageView.bottomAnchor),

        ])
    }

    private func configureAvatar() {
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = avatarSize / 2
        avatarImageView.clipsToBounds = true

        avatarInitialsLabel.textAlignment = .center
        avatarInitialsLabel.textColor = .white
        avatarInitialsLabel.font = .boldSystemFont(ofSize: 17   )
        avatarInitialsLabel.layer.cornerRadius = avatarSize / 2
        avatarInitialsLabel.clipsToBounds = true

        let profileImageURL = UDConstant.getStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = UDConstant.getStringFromDefaults(key: UDKey.CHAT_GUEST_NAME)

        if isValidProfileImageURL(profileImageURL) && UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "YES", let url = URL(string: profileImageURL) {
            avatarInitialsLabel.isHidden = true
            avatarImageView.isHidden = false
            avatarImageView.image = nil
            avatarImageView.backgroundColor = .clear
            avatarImageView.kf.setImage(with: url, placeholder: nil, options: nil, progressBlock: nil) { [weak self] (image, error, cacheType, imageURL) in
                if image == nil || error != nil {
                    self?.showInitialsAvatar(for: displayName)
                }
            }
        } else {
            if UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN).isEmpty {
                avatarInitialsLabel.isHidden = true
                avatarImageView.isHidden = false
                avatarImageView.image = nil
                avatarImageView.backgroundColor = UIColor.placeHolderColor()
                avatarImageView.image = UIImage(
                    systemName: "person",
                    withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .regular)
                )
                avatarImageView.tintColor = UIColor.textColor()
                avatarImageView.contentMode = .center
                avatarImageView.layer.cornerRadius = avatarSize / 2
                avatarImageView.clipsToBounds = true
            } else {
                showInitialsAvatar(for: displayName)
            }
        }
    }

    private func showInitialsAvatar(for name: String) {
        avatarImageView.isHidden = true
        avatarImageView.image = nil

        avatarInitialsLabel.isHidden = false
        avatarInitialsLabel.text = getInitials(from: name)
        avatarInitialsLabel.backgroundColor = getStaticColor(from: name)
    }

    private func isValidProfileImageURL(_ profileImageURL: String) -> Bool {
        let trimmedURL = profileImageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedURL.isEmpty && !trimmedURL.contains("/no-image.")
    }

    private func getInitials(from name: String) -> String {

        let components = name
            .split(separator: " ")
            .filter { !$0.isEmpty }

        if components.count >= 2 {

            let first = components[0].prefix(1)

            return "\(first)".uppercased()
        }

        return String(name.prefix(1)).uppercased()
    }

    private func getStaticColor(from name: String) -> UIColor {
        guard let firstChar = name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .first
        else {
            return .gray
        }

        switch firstChar {
        case "A"..."D":
            return UIColor(hex: "794D9A", alpha: 1)
        case "E"..."H":
            return UIColor(hex: "375FC0", alpha: 1)
        case "I"..."L":
            return UIColor(hex: "F18B81", alpha: 1)
        case "M"..."P":
            return UIColor(hex: "3E6545", alpha: 1)
        case "Q"..."T":
            return UIColor(hex: "C589FA", alpha: 1)
        case "U"..."X":
            return UIColor(hex: "A1956D", alpha: 1)
        case "Y"..."Z":
            return UIColor(hex: "B7569A", alpha: 1)
        default:
            return UIColor(hex: "693F27", alpha: 1)
        }
    }
    
    // callback when tap a emoji on keyboard
    func emojiViewDidSelectEmoji(_ emoji: String, emojiView: EmojiView) {
        chatTextField.insertText(emoji)
    }

    // callback when tap change keyboard button on keyboard
    func emojiViewDidPressChangeKeyboardButton(_ emojiView: EmojiView) {
        chatTextField.inputView = nil
        chatTextField.keyboardType = .default
        chatTextField.reloadInputViews()
    }
        
    // callback when tap delete button on keyboard
    func emojiViewDidPressDeleteBackwardButton(_ emojiView: EmojiView) {
        chatTextField.deleteBackward()
    }

    // callback when tap dismiss button on keyboard
    func emojiViewDidPressDismissKeyboardButton(_ emojiView: EmojiView) {
        chatTextField.resignFirstResponder()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

}
