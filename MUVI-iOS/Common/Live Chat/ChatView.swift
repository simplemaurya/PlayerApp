 //
//  ChatView.swift
//  Sapphire
//
//  Created by Abdul Jaafar on 21/04/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK


class ChatView: UIView {

    @IBOutlet var mainView: UIView!
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var separationView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var headingLabel: UILabel!

    @IBOutlet weak var actionBottomView: ChatOverlayView!
    @IBOutlet weak var bottomSheetHeightConstraints: NSLayoutConstraint!
    @IBOutlet weak var chatTableView: UITableView!

    @IBOutlet weak var actionBottomConstraint: NSLayoutConstraint!
    var onActionTap: ((_ message: LiveChatMessage) -> Void)?

    var currentContentUuid: String {
        get {
            return chatModel.currentContentUuid
        }
        set {
            chatModel.currentContentUuid = newValue
        }
    }

    public var delegate: ChatViewDelegate?

    var chatModel: ChatModel = ChatModel()

    var isMessageLinkClickable: Bool {
        get {
            return chatModel.isMessageLinkClickable
        }
        set {
            chatModel.isMessageLinkClickable = newValue
            chatTableView?.reloadData()
        }
    }

    var isFullScreen: Bool = false

    private let guestContainerView = UIView()
    private let guestIntroStackView = UIStackView()
    private let guestTitleLabel = UILabel()
    private let continueWithGoogleButton = UIButton(type: .system)
    private let continueWithFacebookButton = UIButton(type: .system)
    private let continueAsGuestButton = UIButton(type: .system)

    private let guestFormTitleLabel = UILabel()
    private let guestFormStackView = UIStackView()
    private let fullNameTextField = UITextField()
    private let emailTextField = UITextField()
    private let chatNowButton = UIButton(type: .system)
    private let backToLoginButton = UIButton(type: .system)

    private var didSetupGuestUI = false
    private let loginViewModel = LoginViewModel()
    private let scrollToBottomButton = UIButton(type: .custom)
    private let scrollButtonSize: CGFloat = 35
    private let scrollButtonBottomPadding: CGFloat = 12
    private let scrollBottomThreshold: CGFloat = 24
    private let actionBottomViewHeight: CGFloat = 64
    private let messageActionSeparatorView = UIView()
    private var keyboardBottomConstraint: NSLayoutConstraint?

    let contentContainer = UIView() // 👈 add this


    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        Bundle.main.loadNibNamed("ChatView", owner: self, options: nil)
        addSubview(mainView)
        mainView.frame = self.bounds
        mainView.autoresizingMask = [.flexibleHeight, .flexibleWidth]

        SocketManager.shared.delegate = self
        bindChatModel()

        setUpUI()
        setUpTableView()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateChatTableTopInset()
        updateScrollToBottomButtonVisibility(animated: false)
    }

    private func bindChatModel() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleKeyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleKeyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )

        chatModel.onChatContentReady = { [weak self] in
            self?.showChatContentUI()
        }

        chatModel.onStateChanged = { [weak self] in
            guard let self = self else { return }
            let shouldStayAtBottom = self.chatTableView.isHidden || self.isChatTableNearBottom()
            self.updateGuestUIVisibility()
            self.reloadMessages(shouldScrollToBottom: shouldStayAtBottom, animated: false)
        }
    }

    private func setUpUI(){
        self.mainView.backgroundColor = UIColor.appbackgroundColor()
        actionBottomView.setTitleVisible(false)
        actionBottomView.layer.cornerRadius = 0
        ProgressIndicator.shared.attach(to: self.mainView)
        self.bottomSheetHeightConstraints.constant = actionBottomViewHeight
        self.configureKeyboardAwareBottomBar()
        self.configureMessageActionSeparatorView()
        self.configureScrollToBottomButton()
        self.configureLoginViewModel()
        self.setupGuestUIIfNeeded()
        self.updateChatViewText()
    }

    private func configureLoginViewModel() {
        loginViewModel.showAlert = { alert in
            UIApplication.topViewController()?.present(alert, animated: true)
        }
        loginViewModel.makeToast = { [weak self] message in
            self?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
        loginViewModel.goToHomePage = { [weak self] _ in
            self?.chatModel.prepareInitialState()
        }
    }

    private func configureKeyboardAwareBottomBar() {

        if #available(iOS 15.0, *) {

            // Disable the XIB bottom constraint
            actionBottomConstraint.isActive = false

            keyboardBottomConstraint = actionBottomView.bottomAnchor.constraint(
                equalTo: keyboardLayoutGuide.topAnchor
            )

            keyboardBottomConstraint?.isActive = true
        }


        actionBottomView.onSendTap = { message in
            let roomId = UDConstant.getStringFromDefaults(key: UDKey.CHAT_ROOM_KEY)
            let authKey = UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN)
            let username = UDConstant.getStringFromDefaults(key: UDKey.CHAT_GUEST_NAME)
            let email = UDConstant.getStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS)
            let userUuid = (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1") ? UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) : UDConstant.getStringFromDefaults(key: "id")
            var profileImageUrl = UDConstant.getStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL)
            profileImageUrl = self.isValidProfileImageURL(profileImageUrl) && UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN) == "YES" ? profileImageUrl : ""
            
            SocketManager.shared.sendMessage(
                SendMessageInput(roomId: roomId,
                                 message: message,
                                 userId: UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN).isEmpty ? email : userUuid,
                                 authKey: authKey,
                                 serverInfo: Utility.shared.isStaging ? "staging" : "production",
                                 profileImageUrl: profileImageUrl,
                                 userFullName: username,
                                 uniqueKey: String(Int(Date().timeIntervalSince1970 * 1000))
                                )
            )
            self.scrollToBottomAfterLayout(animated: true)
        }
    }
    
    private func isValidProfileImageURL(_ profileImageURL: String) -> Bool {
        let trimmedURL = profileImageURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedURL.isEmpty && !trimmedURL.contains("/no-image.")
    }

    public func showGuestUI(){
        chatModel.showGuestUI()
    }

    private func showGuestFormUI() {
        chatModel.showGuestFormUI()
    }

    private func showChatContentUI() {
        DispatchQueue.main.async {
            self.actionBottomView.refreshAvatar()
            self.updateGuestUIVisibility()
            self.layoutIfNeeded()
            self.reloadMessages(shouldScrollToBottom: true, animated: false)
        }
    }

    private func setupGuestUIIfNeeded() {
        guard !didSetupGuestUI else { return }
        didSetupGuestUI = true

        guestContainerView.translatesAutoresizingMaskIntoConstraints = false
        guestContainerView.backgroundColor = .placeHolderColor()

        guestIntroStackView.translatesAutoresizingMaskIntoConstraints = false
        guestIntroStackView.axis = .vertical
        guestIntroStackView.spacing = 28
        guestIntroStackView.alignment = .fill

        guestTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        guestTitleLabel.setLabelDefaultProperty(
            text: "Please Login to continue",
            font: .lblBold().withSize(20),
            textColor: .textColor(),
            textAlignment: .center
        )

        configureSocialLoginButton(
            continueWithGoogleButton,
            title: "Continue with Google",
            imageName: "Google",
            titleColor: UIColor(red: 0.12, green: 0.13, blue: 0.15, alpha: 1),
            backgroundColor: .white
        )
        continueWithGoogleButton.addTarget(self, action: #selector(continueWithGoogleTapped), for: .touchUpInside)

        configureSocialLoginButton(
            continueWithFacebookButton,
            title: "Continue with Facebook",
            imageName: "Facebook",
            titleColor: .white,
            backgroundColor: UIColor(red: 0.09, green: 0.47, blue: 0.95, alpha: 1)
        )
        continueWithFacebookButton.addTarget(self, action: #selector(continueWithFacebookTapped), for: .touchUpInside)

        continueAsGuestButton.translatesAutoresizingMaskIntoConstraints = false
        continueAsGuestButton.setTitle("Continue as a Guest?", for: .normal)
        continueAsGuestButton.setTitleColor(UIColor.btnBackgroundColor(), for: .normal)
        continueAsGuestButton.titleLabel?.font = UIFont.btnTitleLabel().withSize(18)
        continueAsGuestButton.addTarget(self, action: #selector(continueAsGuestTapped), for: .touchUpInside)

        guestIntroStackView.addArrangedSubview(guestTitleLabel)
//        guestIntroStackView.addArrangedSubview(continueWithGoogleButton)
//        guestIntroStackView.addArrangedSubview(continueWithFacebookButton)
        guestIntroStackView.addArrangedSubview(continueAsGuestButton)
        guestIntroStackView.setCustomSpacing(32, after: guestTitleLabel)
//        guestIntroStackView.setCustomSpacing(24, after: continueWithGoogleButton)
//        guestIntroStackView.setCustomSpacing(30, after: continueWithFacebookButton)

        guestFormStackView.translatesAutoresizingMaskIntoConstraints = false
        guestFormStackView.axis = .vertical
        guestFormStackView.spacing = 22
        guestFormStackView.alignment = .fill

        configureGuestTextField(fullNameTextField, placeholder: LanguageTranslation.shared.getLangString(key: LanguageKey.FULL_NAME))
        configureGuestTextField(emailTextField, placeholder: LanguageTranslation.shared.getLangString(key: LanguageKey.EMAIL_ADDRESS))
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
        fullNameTextField.addTarget(self, action: #selector(guestTextFieldsChanged), for: .editingChanged)
        emailTextField.addTarget(self, action: #selector(guestTextFieldsChanged), for: .editingChanged)
        fullNameTextField.backgroundColor = UIColor.descriptionTextColor()
        emailTextField.backgroundColor = UIColor.descriptionTextColor()
        
        guestFormTitleLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.GUEST_Login)
        guestFormTitleLabel.textColor = UIColor.textColor()
        guestFormTitleLabel.font = UIFont.lblHeader().withSize(16)


        chatNowButton.translatesAutoresizingMaskIntoConstraints = false
        chatNowButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CHAT_NOW), for: .normal)
        chatNowButton.setTitleColor(.textColor(), for: .normal)
        chatNowButton.titleLabel?.font = UIFont.btnTitleLabel().withSize(18)
        chatNowButton.backgroundColor = UIColor.btnBackgroundColor()
        chatNowButton.layer.cornerRadius = 4
        chatNowButton.layer.masksToBounds = true
        chatNowButton.addTarget(self, action: #selector(chatNowTapped), for: .touchUpInside)
        chatNowButton.isEnabled = false
        chatNowButton.alpha = 0.5
        NSLayoutConstraint.activate([
            chatNowButton.heightAnchor.constraint(equalToConstant: 56)
        ])

       /* backToLoginButton.translatesAutoresizingMaskIntoConstraints = false
        backToLoginButton.setTitle("Back to Login", for: .normal)
        backToLoginButton.setTitleColor(UIColor.btnBackgroundColor(), for: .normal)
        backToLoginButton.titleLabel?.font = UIFont.btnTitleLabel().withSize(16)
        backToLoginButton.addTarget(self, action: #selector(backToLoginTapped), for: .touchUpInside)*/

        guestFormStackView.addArrangedSubview(guestFormTitleLabel)
        guestFormStackView.addArrangedSubview(fullNameTextField)
        guestFormStackView.addArrangedSubview(emailTextField)
        guestFormStackView.addArrangedSubview(chatNowButton)
//        guestFormStackView.addArrangedSubview(backToLoginButton)

        innerView.addSubview(guestContainerView)
        guestContainerView.addSubview(guestIntroStackView)
        guestContainerView.addSubview(guestFormStackView)

        NSLayoutConstraint.activate([
            guestContainerView.topAnchor.constraint(equalTo: separationView.bottomAnchor),
            guestContainerView.leadingAnchor.constraint(equalTo: innerView.leadingAnchor),
            guestContainerView.trailingAnchor.constraint(equalTo: innerView.trailingAnchor),
            guestContainerView.bottomAnchor.constraint(equalTo: innerView.bottomAnchor),

            guestIntroStackView.leadingAnchor.constraint(equalTo: guestContainerView.leadingAnchor, constant: 20),
            guestIntroStackView.trailingAnchor.constraint(equalTo: guestContainerView.trailingAnchor, constant: -20),
            guestIntroStackView.centerYAnchor.constraint(equalTo: guestContainerView.centerYAnchor, constant: -10),

            guestFormStackView.leadingAnchor.constraint(equalTo: guestContainerView.leadingAnchor, constant: 20),
            guestFormStackView.trailingAnchor.constraint(equalTo: guestContainerView.trailingAnchor, constant: -20),
            guestFormStackView.centerYAnchor.constraint(equalTo: guestContainerView.centerYAnchor, constant: -8)
        ])

        updateSocialLoginButtonVisibility()
    }

    private func configureSocialLoginButton(_ button: UIButton, title: String, imageName: String, titleColor: UIColor, backgroundColor: UIColor) {
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.setTitleColor(titleColor, for: .normal)
        button.titleLabel?.font = UIFont.btnTitleLabel().withSize(18)
        button.titleLabel?.adjustsFontSizeToFitWidth = true
        button.titleLabel?.minimumScaleFactor = 0.8
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 12
        button.layer.masksToBounds = true
        button.contentHorizontalAlignment = .center
        button.semanticContentAttribute = .forceLeftToRight
        button.tintColor = titleColor

        if let image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal) {
            button.setImage(image, for: .normal)
            button.imageView?.contentMode = .scaleAspectFit
            button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -12, bottom: 0, right: 12)
            button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: -12)
        }

        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: 62)
        ])
    }

    private func updateSocialLoginButtonVisibility() {
        let isMobileEnabled = UDConstant.getStringFromDefaults(key: UDKey.MUVI_AUTH_MOBILE) == "1"
        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        let shouldShowSocialLogin = !isMobileEnabled && (appDelegate?.isGoogleLoginEnabled ?? false)

        continueWithGoogleButton.isHidden = !shouldShowSocialLogin
        continueWithFacebookButton.isHidden = !shouldShowSocialLogin

        if appDelegate?.targetName == Target.Chilling || appDelegate?.targetName == Target.ThanthiOne {
            continueWithFacebookButton.isHidden = true
        }
    }

    private func configureGuestTextField(_ textField: UITextField, placeholder: String) {
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.setTextFieldDefaultProperty(
            font: UIFont.normalText().withSize(18),
            attributedPlaceholder: NSAttributedString(
                string: placeholder,
                attributes: [.foregroundColor: UIColor.textColor().withAlphaComponent(0.4)]
            )
        )
        textField.layer.cornerRadius = 8
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 18, height: 1))
        textField.leftViewMode = .always

        NSLayoutConstraint.activate([
            textField.heightAnchor.constraint(equalToConstant: 54)
        ])
    }

    private func updateGuestUIVisibility() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.updateGuestUIVisibility()
            }
            return
        }

        guestContainerView.isHidden = !chatModel.shouldShowGuestUI
        guestIntroStackView.isHidden = !chatModel.shouldShowGuestUI || chatModel.isGuestFormVisible
        guestFormStackView.isHidden = !chatModel.shouldShowGuestUI || !chatModel.isGuestFormVisible
        updateSocialLoginButtonVisibility()

        chatTableView.isHidden = chatModel.shouldShowGuestUI
        actionBottomView.isHidden = chatModel.shouldShowGuestUI
        messageActionSeparatorView.isHidden = chatModel.shouldShowGuestUI
        updateScrollToBottomButtonVisibility(animated: false)
    }

    @objc private func continueAsGuestTapped() {
        showGuestFormUI()
    }

    @objc private func continueWithGoogleTapped() {
        guard let viewController = UIApplication.topViewController() else { return }
        loginViewModel.signInUsingGoogle(viewController, isGuest: true)
    }

    @objc private func continueWithFacebookTapped() {
        guard let viewController = UIApplication.topViewController() else { return }
        if #available(iOS 13, *) {
            loginViewModel.signInWithFacebook(vc: viewController)
        }
    }

    @objc private func backToLoginTapped() {
        fullNameTextField.text = ""
        emailTextField.text = ""
        updateChatNowButtonState()
        chatModel.clearGuestForm()
    }

    @objc private func guestTextFieldsChanged() {
        updateChatNowButtonState()
    }

    private func updateChatNowButtonState() {
        let fullName = fullNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let isFilled = !fullName.isEmpty && !email.isEmpty

        chatNowButton.isEnabled = isFilled
        chatNowButton.alpha = isFilled ? 1.0 : 0.5
    }

    @objc private func chatNowTapped() {
        let fullName = fullNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        chatModel.submitGuest(fullName: fullName, email: email) { [weak self] validationMessage in
            guard let validationMessage = validationMessage else { return }
            self?.makeToast(message: validationMessage, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }

    public func updateChatViewText(){
        self.innerView.backgroundColor = .appbackgroundColor()
        self.headerView.backgroundColor = .placeHolderColor()
        self.separationView.backgroundColor = .descriptionTextColor()
        self.closeButton.tintColor = .textColor()

        self.headingLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.LIVECHAT), font: .lblBold().withSize(16), textColor: .textColor(), textAlignment: .left)

        //Action Buttons
        self.actionBottomView.backgroundColor = .appbackgroundColor()
        self.messageActionSeparatorView.backgroundColor = .descriptionTextColor()
        configureScrollToBottomButtonAppearance()
    }

    private func setUpTableView(){
        self.chatTableView.backgroundColor = .placeHolderColor()
        self.chatTableView.delegate = self
        self.chatTableView.dataSource = self
        self.chatTableView.separatorStyle = .none
        self.chatTableView.rowHeight = UITableView.automaticDimension
        self.chatTableView.estimatedRowHeight = 60
        self.chatTableView.allowsSelection = false
        chatTableView.estimatedSectionHeaderHeight = 60
        chatTableView.sectionHeaderHeight = UITableView.automaticDimension

        if #available(iOS 15.0, *) {
            self.chatTableView.sectionHeaderTopPadding = 0
        }
        self.chatTableView.showsVerticalScrollIndicator = false
        self.chatTableView.showsHorizontalScrollIndicator = false
        self.chatTableView.cellLayoutMarginsFollowReadableWidth = false
        if #available(iOS 11.0, *) {
            self.chatTableView.insetsContentViewsToSafeArea = false
        }

        //Question Cell
        chatTableView.register(ChatMessageCell.self, forCellReuseIdentifier: "ChatMessageCell")

    }

    private func configureMessageActionSeparatorView() {
        guard messageActionSeparatorView.superview == nil else { return }

        messageActionSeparatorView.translatesAutoresizingMaskIntoConstraints = false
        messageActionSeparatorView.isUserInteractionEnabled = false
        messageActionSeparatorView.isHidden = chatModel.shouldShowGuestUI
        messageActionSeparatorView.backgroundColor = .descriptionTextColor()

        innerView.addSubview(messageActionSeparatorView)
        NSLayoutConstraint.activate([
            messageActionSeparatorView.leadingAnchor.constraint(equalTo: innerView.leadingAnchor),
            messageActionSeparatorView.trailingAnchor.constraint(equalTo: innerView.trailingAnchor),
            messageActionSeparatorView.bottomAnchor.constraint(equalTo: actionBottomView.topAnchor),
            messageActionSeparatorView.heightAnchor.constraint(equalToConstant: 1),
        ])
    }

    private func configureScrollToBottomButton() {
        guard scrollToBottomButton.superview == nil else { return }

        scrollToBottomButton.translatesAutoresizingMaskIntoConstraints = false
        scrollToBottomButton.isHidden = true
        scrollToBottomButton.alpha = 0
        scrollToBottomButton.accessibilityLabel = "Scroll to latest message"
        scrollToBottomButton.accessibilityIdentifier = "chatScrollToBottomButton"
        scrollToBottomButton.addTarget(self, action: #selector(scrollToBottomButtonTapped), for: .touchUpInside)

        configureScrollToBottomButtonAppearance()

        innerView.addSubview(scrollToBottomButton)
        NSLayoutConstraint.activate([
            scrollToBottomButton.widthAnchor.constraint(equalToConstant: scrollButtonSize),
            scrollToBottomButton.heightAnchor.constraint(equalToConstant: scrollButtonSize),
            scrollToBottomButton.centerXAnchor.constraint(equalTo: innerView.centerXAnchor),
            scrollToBottomButton.bottomAnchor.constraint(equalTo: actionBottomView.topAnchor, constant: -scrollButtonBottomPadding)
        ])
    }

    private func configureScrollToBottomButtonAppearance() {
        scrollToBottomButton.backgroundColor = UIColor.textColor()
        scrollToBottomButton.tintColor = UIColor.appbackgroundColor()
        scrollToBottomButton.setImage(UIImage(systemName: "chevron.down"), for: .normal)
        scrollToBottomButton.frame = CGRect(x: 0, y: 0, width: 10, height: 10)
        scrollToBottomButton.imageEdgeInsets = UIEdgeInsets(top: 6, left: 5.5, bottom: 6, right: 6)
        scrollToBottomButton.layer.cornerRadius = scrollButtonSize / 2
        scrollToBottomButton.layer.shadowColor = UIColor.black.cgColor
        scrollToBottomButton.layer.shadowOpacity = 0.18
        scrollToBottomButton.layer.shadowRadius = 8
        scrollToBottomButton.layer.shadowOffset = CGSize(width: 0, height: 3)
    }

    public func prepareForDisplay() {
        updateChatViewText()
        reloadMessages(shouldScrollToBottom: true, animated: false)
    }

    private func reloadMessages(shouldScrollToBottom: Bool, animated: Bool) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.reloadMessages(shouldScrollToBottom: shouldScrollToBottom, animated: animated)
            }
            return
        }

        chatTableView.reloadData()
        chatTableView.layoutIfNeeded()
        updateChatTableTopInset()

        if shouldScrollToBottom {
            setScrollToBottomButtonVisible(false, animated: false)
            scrollToBottomAfterLayout(animated: animated)
        } else {
            updateScrollToBottomButtonVisibility(animated: animated)
        }
    }

    private func scrollToBottomAfterLayout(animated: Bool) {
        guard chatModel.messages.count > 0 else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.chatTableView.layoutIfNeeded()
            self.updateChatTableTopInset()
            self.scrollToBottom(animated: animated)
        }
    }

    private func updateChatTableTopInset() {

        if chatModel.pinnedMessage != nil {
            chatTableView.contentInset.top = 0
            chatTableView.scrollIndicatorInsets.top = 0
            return
        }

        let availableHeight = chatTableView.bounds.height
        guard availableHeight > 0 else { return }

        let bottomInset = chatTableView.contentInset.bottom
        let topInset = max(0, availableHeight - chatTableView.contentSize.height - bottomInset)

        chatTableView.contentInset.top = topInset
        chatTableView.scrollIndicatorInsets.top = topInset
    }

    private func scrollToBottom(animated: Bool) {
        guard !chatTableView.isHidden,
              chatModel.messages.count > 0 else {
            updateScrollToBottomButtonVisibility(animated: animated)
            return
        }

        let lastRow = chatModel.messages.count - 1
        guard chatTableView.numberOfRows(inSection: 0) > lastRow else {
            updateScrollToBottomButtonVisibility(animated: animated)
            return
        }

        let lastIndexPath = IndexPath(row: lastRow, section: 0)
        chatTableView.scrollToRow(at: lastIndexPath, at: .bottom, animated: animated)
        updateScrollToBottomButtonVisibility(animated: animated)
    }

    private func updateScrollToBottomButtonVisibility(animated: Bool) {
        guard scrollToBottomButton.superview != nil else { return }
        let shouldShow = !chatModel.shouldShowGuestUI && !chatTableView.isHidden && !isChatTableNearBottom()
        setScrollToBottomButtonVisible(shouldShow, animated: animated)
    }

    private func setScrollToBottomButtonVisible(_ visible: Bool, animated: Bool) {
        let targetAlpha: CGFloat = visible ? 1 : 0
        if scrollToBottomButton.isHidden == (!visible) &&
            abs(scrollToBottomButton.alpha - targetAlpha) < 0.01 {
            return
        }

        if visible {
            scrollToBottomButton.isHidden = false
        }
        scrollToBottomButton.layer.removeAllAnimations()

        let animations = {
            self.scrollToBottomButton.alpha = targetAlpha
        }

        let completion: (Bool) -> Void = { _ in
            if !visible && self.scrollToBottomButton.alpha <= 0.01 {
                self.scrollToBottomButton.isHidden = true
            }
        }

        if animated {
            UIView.animate(withDuration: 0.2, animations: animations, completion: completion)
        } else {
            animations()
            completion(true)
        }
    }

    private func isChatTableNearBottom() -> Bool {
        let contentHeight = chatTableView.contentSize.height
        let boundsHeight = chatTableView.bounds.height
        guard contentHeight > 0, boundsHeight > 0 else { return true }

        let adjustedInset = chatTableView.adjustedContentInset
        let visibleHeight = boundsHeight - adjustedInset.top - adjustedInset.bottom
        guard contentHeight > visibleHeight + scrollBottomThreshold else { return true }

        let maxOffsetY = max(-adjustedInset.top, contentHeight - boundsHeight + adjustedInset.bottom)
        return chatTableView.contentOffset.y >= maxOffsetY - scrollBottomThreshold
    }

    @objc private func scrollToBottomButtonTapped() {
        scrollToBottomAfterLayout(animated: true)
    }

    func updateConstraintsBottomSheet(isFullScreen:  Bool){
        self.bottomSheetHeightConstraints.constant = actionBottomViewHeight
    }

    func deleteChat(){
        let username = UDConstant.getStringFromDefaults(key: UDKey.CHAT_GUEST_NAME)
        let email = UDConstant.getStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS)
        let userUuid = UDConstant.getStringFromDefaults(key: "id")
        let authKey = UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN)

        if let deleteMessage = chatModel.selectedDeleteMsg {
            SocketManager.shared.deleteMessage(messageId: deleteMessage.id,
                                               userName: username,
                                               userId: UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN).isEmpty ? email : userUuid,
                                               authKey: authKey,
                                               serverInfo: Utility.shared.isStaging ? "staging" : "production")
        }
    }


    @IBAction func closeButtonAction(_ sender: UIButton) {
        self.delegate?.closeChatView()
    }

    @objc private func handleKeyboardWillShow(_ notification: Notification) {
        scrollToBottomAfterLayout(animated: true)
    }

    @objc private func handleKeyboardWillHide(_ notification: Notification) {
        scrollToBottomAfterLayout(animated: true)
    }
}


//MARK: - TableView Delegate
extension ChatView: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return chatModel.messages.count
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {

        let header = UIView()
        header.backgroundColor = UIColor.descriptionTextColor()

        // Create a dummy cell (not for table usage, just UI reuse)
        let cell = ChatMessageCell(style: .default, reuseIdentifier: nil)

        // Configure with your pinned message
        cell.isPinnedMessage = chatModel.pinnedMessage != nil
        cell.configure(chat: chatModel.pinnedMessage ?? LiveChatMessage(),
                       isMessageLinkClickable: isMessageLinkClickable,
                       showActionButton: chatModel.pinMessageData?.data?.allowUsersToPiNMsg != 1)

        cell.onActionTap = { [weak self] in
            if cell.isPinnedMessage {
                guard self?.chatModel.pinMessageData?.data?.allowUsersToPiNMsg == 1 else { return }
                    cell.isPinnedMessage = false
                    self?.chatModel.removePinnedMessage()
            }

        }
        // IMPORTANT: disable interaction (header shouldn’t behave like cell)
        cell.isUserInteractionEnabled = false

        // Add cell content into header
        header.addSubview(cell.contentView)
        cell.contentView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            cell.contentView.topAnchor.constraint(equalTo: header.topAnchor),
            cell.contentView.bottomAnchor.constraint(equalTo: header.bottomAnchor),
            cell.contentView.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            cell.contentView.trailingAnchor.constraint(equalTo: header.trailingAnchor)
        ])

        return header
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return chatModel.pinnedMessage == nil ? 0 : UITableView.automaticDimension
    }


    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ChatMessageCell", for: indexPath) as? ChatMessageCell else {
            return UITableViewCell()
        }
        let message = chatModel.messages[safe: indexPath.row] ?? LiveChatMessage()
        cell.configure(chat: message,
                       isMessageLinkClickable: isMessageLinkClickable,
                       showActionButton: chatModel.pinMessageData?.data?.allowUsersToPiNMsg != 1)
        cell.onActionTap = { [weak self] in
            if !cell.isPinnedMessage {
                self?.showDeleteMessageConfirmation(for: message)
            }
        }

        return cell
    }

    private func showDeleteMessageConfirmation(for message: LiveChatMessage) {
        let alert = UIAlertController(
            title: "Delete Message",
            message: "Are you sure you want to delete this message?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(
            title: LanguageTranslation.shared.getLangString(key: LanguageKey.YES),
            style: .destructive,
            handler: { [weak self] _ in
                self?.chatModel.selectedDeleteMsg = message
                self?.deleteChat()
            }
        ))

        alert.addAction(UIAlertAction(
            title: LanguageTranslation.shared.getLangString(key: LanguageKey.NO),
            style: .cancel
        ))

        UIApplication.topViewController()?.present(alert, animated: true)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView === chatTableView else { return }
        updateScrollToBottomButtonVisibility(animated: true)
    }

}

//MARK: - Socket Delegate
extension ChatView: SocketManagerDelegate {

    func socketDidConnect() {
        print("✅ Socket Connected")
        SocketManager.shared.joinRoom()
    }

    func socketDidDisconnect(reason: String?, code: UInt16?) {
        print("❌ Socket Disconnected", reason ?? "", code ?? 0)
    }

    func socketDidReceiveMessage(_ message: String) {

        print("📩", message)

        guard let data = message.data(using: .utf8) else {
            print("Invalid Data")
            return
        }

        do {

            let socketMessage = try JSONDecoder().decode(SocketReceiveMessage.self, from: data)

            // MARK: - New Chat Message

            if socketMessage.message != nil &&
                socketMessage.id != "EndUser" &&
                socketMessage.messageId == nil {

                print("✅ New Message")
                print(socketMessage.message ?? "")

                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    let shouldStayAtBottom = self.isChatTableNearBottom()
                    if let message = LiveChatMessage(socketChat: socketMessage) {
                        self.chatModel.mergeMessages([message])
                    }
                    self.reloadMessages(shouldScrollToBottom: shouldStayAtBottom, animated: shouldStayAtBottom)
                }
            }

            // MARK: - Delete Message

            else if socketMessage.messageId != nil {

                print("🗑 Delete Message")
                print(socketMessage.messageId ?? "")
                let deleteId = socketMessage.messageId ?? ""

                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    let shouldStayAtBottom = self.isChatTableNearBottom()
                    self.chatModel.removeMessage(withId: deleteId)
                    self.reloadMessages(shouldScrollToBottom: shouldStayAtBottom, animated: false)
                }

            }

            // MARK: - Report / Block Message

            else if socketMessage.id == "EndUser" ||
                        socketMessage.realTimeDataChange == "save_chat" {

                print("🚫 Report Message")
                print(socketMessage.blockedId ?? "")
                let blockedId = socketMessage.blockedId ?? ""

                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    let shouldStayAtBottom = self.isChatTableNearBottom()
                    self.chatModel.removeMessage(withId: blockedId)
                    self.reloadMessages(shouldScrollToBottom: shouldStayAtBottom, animated: false)
                }

            }

        } catch {

            print("Decode Error =====> \(error.localizedDescription)")
        }
    }
    func socketDidError(_ error: Error?) {
        print("⚠️ Socket Error:", error?.localizedDescription ?? "")
    }
}


protocol ChatViewDelegate: AnyObject {
    func closeChatView()
}

//MARK: - ChatMessageCell
class ChatMessageCell: UITableViewCell {

    private enum Metrics {
        static let avatarSize: CGFloat = 30
        static let usernameFontSize: CGFloat = 12
        static let messageFontSize: CGFloat = 15
        static let deleteButtonSize: CGFloat = 16
    }

    private let avatar = UILabel()
    private let pinIconImageView = UIImageView(image: UIImage(named: "pinIcon"))
    private let nameLabel = UILabel()
    private let timeLabel = UILabel()
    private let bubbleView = UIView()
    private let messageLabel = UITextView()
    var actionButton = UIButton()
    var isPinnedMessage: Bool = false
    var onActionTap: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        backgroundColor = isPinnedMessage ? UIColor.descriptionTextColor().withAlphaComponent(0.15) : .clear
        contentView.backgroundColor = .clear
        preservesSuperviewLayoutMargins = false
        contentView.preservesSuperviewLayoutMargins = false
        contentView.insetsLayoutMarginsFromSafeArea = false
        contentView.layoutMargins = .zero

        // Avatar
        avatar.backgroundColor = .systemGreen
        avatar.textAlignment = .center
        avatar.textColor = .white
        avatar.font = .boldSystemFont(ofSize: 14)
        avatar.layer.cornerRadius = Metrics.avatarSize / 2
        avatar.clipsToBounds = true

        pinIconImageView.contentMode = .scaleAspectFit
        pinIconImageView.isHidden = true

        // Name
        nameLabel.textColor = UIColor.descriptionTextColor()
        nameLabel.font = .systemFont(ofSize: Metrics.usernameFontSize, weight: .medium)

        // Time
        timeLabel.textColor = .gray
        timeLabel.font = .systemFont(ofSize: 12)
        timeLabel.isHidden = true
        
        // Bubble
        bubbleView.backgroundColor = .clear
        bubbleView.layer.cornerRadius = 14

        // Message
        messageLabel.textColor = UIColor.textColor()
        messageLabel.font = .systemFont(ofSize: Metrics.messageFontSize)
        messageLabel.backgroundColor = .clear
        messageLabel.isEditable = false
        messageLabel.isScrollEnabled = false
        messageLabel.isSelectable = false
        messageLabel.dataDetectorTypes = []
        messageLabel.textContainerInset = .zero
        messageLabel.textContainer.lineFragmentPadding = 0
        messageLabel.delegate = self
        messageLabel.linkTextAttributes = [
            .foregroundColor: UIColor.systemBlue,
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ]

        // Message
        actionButton.setImage(
            isPinnedMessage
                ? UIImage(systemName: "xmark")
                : UIImage(named: "deleteIcon")?.withRenderingMode(.alwaysTemplate),
            for: .normal
        ) //ellipsis
        actionButton.tintColor = isPinnedMessage ? UIColor.textColor() : UIColor.red
//        actionButton.transform = CGAffineTransform(rotationAngle: .pi / 2)
        actionButton.imageView?.contentMode = .scaleAspectFit
        actionButton.addTarget(self, action: #selector(actionButtonClicked), for: .touchUpInside)


        contentView.addSubview(avatar)
        contentView.addSubview(pinIconImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(bubbleView)
        contentView.addSubview(actionButton)
        bubbleView.addSubview(messageLabel)

        avatar.translatesAutoresizingMaskIntoConstraints = false
        pinIconImageView.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        actionButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([

            // Avatar
            avatar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            avatar.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor, constant: 8),
            avatar.widthAnchor.constraint(equalToConstant: Metrics.avatarSize),
            avatar.heightAnchor.constraint(equalToConstant: Metrics.avatarSize),

            pinIconImageView.leadingAnchor.constraint(equalTo: avatar.leadingAnchor),
            pinIconImageView.centerYAnchor.constraint(equalTo: avatar.centerYAnchor),
            pinIconImageView.widthAnchor.constraint(equalTo: avatar.widthAnchor),
            pinIconImageView.heightAnchor.constraint(equalTo: avatar.heightAnchor),

            // Name
            nameLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 10),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            nameLabel.bottomAnchor.constraint(equalTo: messageLabel.topAnchor, constant: -5),

            // Time
            timeLabel.leadingAnchor.constraint(equalTo: nameLabel.trailingAnchor, constant: 6),
            timeLabel.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor),

            // Action Button
            actionButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            actionButton.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor, constant: 8),
            actionButton.widthAnchor.constraint(equalToConstant: Metrics.deleteButtonSize),
            actionButton.heightAnchor.constraint(equalToConstant: Metrics.deleteButtonSize),

            // Bubble
            bubbleView.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 8),
            bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            bubbleView.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),

            // Message
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 10),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -10),
            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 8),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -8)
        ])
    }

    @objc func actionButtonClicked() {
        onActionTap?()
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    func configure(chat: LiveChatMessage, isMessageLinkClickable: Bool = false, showActionButton: Bool) {

        backgroundColor = isPinnedMessage ? UIColor.descriptionTextColor().withAlphaComponent(0.15) : .clear

        actionButton.setImage(
            isPinnedMessage
                ? UIImage(systemName: "xmark")
                : UIImage(named: "deleteIcon")?.withRenderingMode(.alwaysTemplate),
            for: .normal
        ) //ellipsis

        avatar.text = getInitials(from: chat.name)
        avatar.backgroundColor = getStaticColor(from: chat.name)
        if isPinnedMessage {
            avatar.isHidden = true
            pinIconImageView.isHidden = false
        } else {
            pinIconImageView.isHidden = true
            avatar.isHidden = false
            if !chat.imageURL.isEmpty {
                pinIconImageView.isHidden = false
                avatar.isHidden = true
                pinIconImageView.kf.setImage(with: URL(string: chat.imageURL), placeholder: nil, options: nil, progressBlock: nil) { (image, error, cacheType, imageURL) in}
                pinIconImageView.layer.cornerRadius = Metrics.avatarSize / 2
                pinIconImageView.clipsToBounds = true
                pinIconImageView.contentMode = .scaleAspectFill

            }
        }

        nameLabel.text = isPinnedMessage
        ? "Pinned by \(UDConstant.getStringFromDefaults(key: UDKey.ADMIN_NAME))"
        : chat.name.capitalizeFirstLetterOnly
        nameLabel.textColor = isPinnedMessage ? UIColor.textColor().withAlphaComponent(0.5) : UIColor.descriptionTextColor()

        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "dd-MM-yyyy HH:mm:ss"

        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "hh:mm a"

        if let date = inputFormatter.date(from: chat.time) {
            timeLabel.text = "• \(outputFormatter.string(from: date))"
        }
        timeLabel.isHidden = true
        configureMessageText(chat.message, isMessageLinkClickable: isMessageLinkClickable)

        actionButton.tintColor = isPinnedMessage ? UIColor.textColor() : UIColor.red

        let isGuestUser = UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN).isEmpty

        let currentUserId: String = {
            if isGuestUser {
                return UDConstant.getStringFromDefaults(key: UDKey.CHAT_GUEST_EMAILADDRESS)
            } else if UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1" {
                return UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID)
            } else {
                return UDConstant.getStringFromDefaults(key: "id")
            }
        }()

        let shouldHideActionButton = isPinnedMessage
            ? showActionButton
            : currentUserId != chat.userId

        actionButton.isHidden = shouldHideActionButton
    }

    private func configureMessageText(_ message: String, isMessageLinkClickable: Bool) {
        let hasLink = isMessageLinkClickable && containsURL(in: message)
        messageLabel.dataDetectorTypes = hasLink ? [.link] : []
        messageLabel.isSelectable = hasLink
        messageLabel.isUserInteractionEnabled = hasLink
        messageLabel.text = message
    }

    private func containsURL(in message: String) -> Bool {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return false
        }

        let range = NSRange(location: 0, length: (message as NSString).length)
        return detector.firstMatch(in: message, options: [], range: range) != nil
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

}

extension ChatMessageCell: UITextViewDelegate {
    func textView(_ textView: UITextView,
                  shouldInteractWith URL: URL,
                  in characterRange: NSRange,
                  interaction: UITextItemInteraction) -> Bool {
        UIApplication.shared.open(URL, options: [:], completionHandler: nil)
        return false
    }
}


struct LiveChatMessage {

    var id: String = ""
    var userId: String = ""
    var messageId: String = ""
    var name: String = ""
    var time: String = ""
    var message: String = ""
    var imageURL: String = ""

    init() { }

    init(id: String, userId: String, messageId: String, name: String, time: String, message: String, imageURL: String) {
        self.id = id
        self.userId = userId
        self.messageId = messageId
        self.name = name
        self.time = time
        self.message = message
        self.imageURL = imageURL
    }


    init?(chat: ChatInfo?) {

        guard let chat = chat else {
            return nil
        }

        self.id = chat.id ?? ""
        self.userId = chat.fromUser ?? ""
        self.messageId = chat.id ?? ""
        self.name = chat.userFullName ?? ""
        self.time = chat.createdDate ?? ""
        self.message = chat.message ?? ""
        self.imageURL = chat.profileImageURL ?? ""
    }

    init?(socketChat: SocketReceiveMessage?) {

        guard let socketChat = socketChat else {
            return nil
        }

        self.id = socketChat.id ?? ""
        self.userId = socketChat.fromUser ?? ""
        self.messageId = socketChat.messageId ?? ""
        self.name = socketChat.userFullName ?? ""
        self.time = socketChat.createdDate ?? ""
        self.message = socketChat.message ?? ""
        self.imageURL = socketChat.profileImageURL ?? ""
    }
}
