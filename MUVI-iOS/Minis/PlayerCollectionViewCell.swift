////
////  PlayerCollectionViewCell.swift
////  quiz
////
////  Created by Dheeraj Kumar Mani on 25/11/21.
////
//
//import UIKit
//import AVKit
//
//class MinisVideoContainerView: UIView {
//    
//    var playerLayer: CALayer?
//    
//    override func layoutSublayers(of layer: CALayer) {
//        super.layoutSublayers(of: layer)
//        playerLayer?.frame = self.bounds
//    }
//    
//    
//}
//
//class PlayerCollectionViewCell: UICollectionViewCell {
//    
//    // MARK :- IBOutlets
//    
//    // Will contain the player inside this as a subview
//    @IBOutlet weak var playerContainerView: MinisVideoContainerView!
//
//    // For setting the width of the player to device width
//    @IBOutlet weak var playerContainerViewWidthConstraint: NSLayoutConstraint!
//    
//    // to show loader until player is ready
//    @IBOutlet weak var actIndicator: UIActivityIndicatorView!
//
//    // Blur view which will contain the quiz view
//    @IBOutlet weak var quizContainerView: UIVisualEffectView!
//
//    // All minis details container view
//    // on set hidden, will hide all the contents expcept the player
//    @IBOutlet weak var detailsContainerView: UIView!
//
//    // Gradient view used below the white text at the bottom of the screen
//    @IBOutlet weak var gradientView: GradientView!
//
//    // This view contains the user profile image and name
//    @IBOutlet weak var userDetailsView: UIView!
//
//    // User's name
//    @IBOutlet weak var userNameLabel: UILabel!
//
//    @IBOutlet weak var profileImageContainerView: UIView!
//
//    // User's Profile Image
//    @IBOutlet weak var userProfileImageView: UIImageView!
//
//    // Name inital letter display label
//    @IBOutlet weak var profileImageNameInitialLabel: UILabel!
//
//    // Mini Title label
//    @IBOutlet weak var titleLabel: UILabel!
//    
//    // Mini Description Scrollable TextView
//    @IBOutlet weak var descriptionTextView: UITextView!
//
//    // Buttons view contains like, comment, share and add buttons
//    @IBOutlet weak var buttonsView: UIView!
//
//    // mini like button
//    // Will change the icon color and increase count
//    @IBOutlet weak var likeButton: UIButton!
//
//    // Display mini likes count
//    @IBOutlet weak var likesCountLabel: UILabel!
//
//    // will show comments and will display a textfield to add a comment
//    @IBOutlet weak var commentButton: UIButton!
//
//    // display counts count
//    @IBOutlet weak var commentsCountLabel: UILabel!
//
//    // will share the mini
//    @IBOutlet weak var shareButton: UIButton!
//
//    // Will navigate to create new mini screen
//    @IBOutlet weak var addNewMiniButton: UIButton!
//
//    
//    // description height constraint used to expand and minimize the scrollable textview
//    @IBOutlet weak var descriptionHeightConstraint: NSLayoutConstraint!
//
//    @IBOutlet weak var separatorView: UIView!
//
//    // Quiz view used to display the quiz at the end of the video
//    var quizVC: QuizViewController?
//
//    // current cell mini
//    // will contain all the details including user details, descriptions and quiz
//    var mini: Mini!
//        
//    // used to play the mini video
//    var player: AVPlayer?
//    
//    //Mute Button
//    @IBOutlet weak var muteButton: UIButton!
//    
//    //Mute containerView
//    @IBOutlet weak var muteContainerView: UIView!
//    
//    //Comment stackView
//    @IBOutlet var commentStackView: UIStackView!
//    
//    var playerLayer: AVPlayerLayer?
//
//    // To track the description state
//    var isDescriptionExpanded: Bool = false
//    
//    // view more text need to append for short description
//    // will be in different font/color.
//    var viewMoreText = " ..."
//
//    // view less text need to append for all description
//    // will be in different font/color.
//    var viewLessText = ""
//    
//    //tapGesture for mute Unmute the player
//    var tapGesture = UITapGestureRecognizer()
//
//    // Asign the description while collectionview setup
//    // TODO:- Remove this dummy string once api is ready
//    var miniDescription: String! =  """
//                                    😊😁 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                    
//                                    😊😁 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                    .
//                                    .
//                                    .
//                                    #minis #muvi #ios
//                                    """/*
//                                    🎅🏻🎂🍫 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                    
//                                    😊😁 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                                    
//                                    🎅🏻🎂🍫 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                    
//                                    😊😁 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                                    
//                                    🎅🏻🎂🍫 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                    
//                                    😊😁 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                                    
//                                    🎅🏻🎂🍫 #Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
//                                    """*/
//    
//    //--Anu
//    var filteredtags = [String]()
//    
//    override func awakeFromNib() {
//        super.awakeFromNib()
//        self.setupFonts()
//        
////        player = AVPlayer()
//        playerLayer = AVPlayerLayer(player: self.player)
//             
//        self.muteContainerView.layer.cornerRadius = 33.0
//        self.muteContainerView.layer.masksToBounds = true
//        
//        //
//         let tapTerm = UITapGestureRecognizer(target: self, action: #selector(textViewTapped))
//         self.descriptionTextView.addGestureRecognizer(tapTerm)
//        
//        // Tapped action on player screen
//        // Manage volume
//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(tapped))
//        self.playerContainerView.addGestureRecognizer(tapGestureRecognizer)
//            
//        // Long press and hold on player screen
//        // pause the player if playing
//        let longPressRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(longPressed))
//        longPressRecognizer.minimumPressDuration = 0.3
//        self.playerContainerView.addGestureRecognizer(longPressRecognizer)
//        
//        self.profileImageContainerView.layer.cornerRadius = self.profileImageContainerView.frame.height/2
//        self.profileImageContainerView.layer.masksToBounds = true
//        self.profileImageContainerView.layer.layoutIfNeeded()
//        
//        //--Anu
//        commentStackView.isHidden = true
//    }
//    
//    func setupFonts() {
//        self.userNameLabel.font = UIFont.lblNormal()
//        self.titleLabel.font = UIFont.headerlable()
//        self.likesCountLabel.font = UIFont.lblNormal()
//        self.commentsCountLabel.font = UIFont.lblNormal()
//    }
//    
//    @objc func textViewTapped() {
//
//        //--Anu
//        self.manageDescription(isDescriptionExpanded)
//    }
//    
//    func setAttributedText(_ textView: UITextView, isExpanded: Bool) {
//        
//        textView.layoutSubviews()
//        textView.layoutIfNeeded()
//
//        // Create a dummy textview to get the short description
//        let tempTextView = UITextView()
//        tempTextView.frame = CGRect(x: 0.0, y: 0.0, width: textView.frame.size.width, height: 32.0)
//        tempTextView.text = self.miniDescription
//        tempTextView.font = textView.font
//        
//        tempTextView.layoutSubviews()
//        tempTextView.layoutIfNeeded()
//
//        guard tempTextView.text.count > 0 else { return }
//
//        if isExpanded == false {
//                        
//            var visibleText = tempTextView.getVisibleText(for: 2)
//            
//            guard visibleText != textView.text else {
//                textView.sizeToFit()
//                self.descriptionHeightConstraint.constant = textView.frame.size.height
//                return
//            }
//            
//            visibleText.removeLast(viewMoreText.count)
//            visibleText.append(viewMoreText)
//            
//            textView.text = visibleText
//            textView.sizeToFit()
//            self.descriptionHeightConstraint.constant = textView.frame.size.height
//
//        } else {
//            
//            textView.text.append(viewLessText)
//            tempTextView.sizeToFit()
//
//            let distance = self.detailsContainerView.frame.origin.y - self.separatorView.frame.origin.y
//
//            let descriptionMaxHeight = distance + self.detailsContainerView.frame.size.height - 28.0 - self.titleLabel.frame.size.height
//            
//            if descriptionMaxHeight > tempTextView.frame.size.height {
//                
//                self.descriptionHeightConstraint.constant = tempTextView.frame.size.height
//                textView.isScrollEnabled = false
//
//            } else {
//                
//                self.descriptionHeightConstraint.constant = descriptionMaxHeight
//                textView.isScrollEnabled = true
//
//            }
//
//        }
//        
//        textView.resolveHashAndUserTags(isExpanded)
//        
//    }
//    
//    func manageDescription(_ isExpanded: Bool, isDuringSetup: Bool = false) {
//        self.descriptionTextView.text = self.miniDescription
//        self.descriptionTextView.scrollsToTop = isExpanded
//        self.descriptionTextView.isScrollEnabled = !isExpanded
//        isDescriptionExpanded = !isExpanded
//        setAttributedText(self.descriptionTextView, isExpanded: isDescriptionExpanded)
//
//    }
//
//    @objc func tapped(sender: UITapGestureRecognizer){
//        print("tapped")
//        self.muteContainerView.isHidden = false
//       if self.player?.isMuted == true {
//            self.player?.isMuted = false
//           self.muteButton.setImage(UIImage(named: "minis_unmute"), for: .normal)
//          
//        }else{
//            self.player?.isMuted = true
//            self.muteButton.setImage(UIImage(named: "minis_mute"), for: .normal)
//        }
//        let seconds = 2.0
//        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
//            self.muteContainerView.isHidden = true
//            // Put your code which should be executed with a delay here
//        }
//        
//        let visibleText = self.descriptionTextView.getVisibleText(for: 2)
//        guard visibleText != descriptionTextView.text else { return }
//
//        if isDescriptionExpanded {
//            self.manageDescription(isDescriptionExpanded)
//        }
//        
//    }
//
//    @objc func longPressed(sender: UILongPressGestureRecognizer) {
//        print("longpressed")
//        // guard sender.state != .ended && self.player?.isPlaying == true else { return }
//        if sender.state == .began {
//            self.player?.pause()
//            // hide other views
//            manageViews(hide: true)
//        }
//        else if sender.state == .ended {
//            self.player?.play()
//            // hide other views
//            manageViews(hide: false)
//        }
//    }
//    
//    func manageViews(hide: Bool) {
//        
//        UIView.transition(with: detailsContainerView, duration: 0.4,
//                          options: .transitionCrossDissolve, animations: {
//            self.detailsContainerView.isHidden = hide
//        })
//    }
//    
//    override func layoutSubviews() {
//        super.layoutSubviews()
//        self.playerContainerView.bounds = self.bounds
//        self.quizVC?.successView.bounds = self.bounds
//        self.layoutIfNeeded()
//        self.setAttributedText(self.descriptionTextView, isExpanded: isDescriptionExpanded)
//    }
//    
//    func setupUI(_ mini: Mini) {
//        
//        self.mini = mini
//        self.miniDescription = self.mini.description
//        self.titleLabel.text = self.mini.contentTitle
//        
//        //--Anu
//        let mini_description_text = self.miniDescription.components(separatedBy:.whitespacesAndNewlines).filter { $0.count > 0 }.joined(separator: " ")
//        //self.descriptionTextView.attributedText = getColoredText(text: mini_description_text)
//        self.descriptionTextView.delegate = self
//        self.setAttributedText(self.descriptionTextView, isExpanded: isDescriptionExpanded)
//        
//        if let likeCount = mini.likeCount {
//            self.likesCountLabel.text = "\(likeCount)"
//        } else {
//            self.likesCountLabel.text = "0"
//        }
//        
//        if let commentCount = mini.commentCount {
//            self.commentsCountLabel.text = "\(commentCount)"
//        } else {
//            self.commentsCountLabel.text = "0"
//        }
//        
//        self.userNameLabel.text = self.mini.userFullName?.capitalized ?? "Unknown"
//        
//        self.profileImageNameInitialLabel.text = String(self.mini.userFullName?.character(at: 0) ?? "U").capitalized
//        self.userProfileImageView.isHidden = true
//
//        if let userProfileImage = self.mini.userProfileImage {
//            
//            if !userProfileImage.contains("/no-image.") {
//                
//                self.userProfileImageView.kf.setImage(with: URL(string: userProfileImage),
//                                                      placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in })
//                self.userProfileImageView.isHidden = false
//            }
//            
//        }
//        
//    }
//    
//    
//    func showQuizView() {
//        self.quizContainerView?.isHidden = false
//        self.quizVC?.successView.layoutSubviews()
//        self.quizVC?.successView.layoutIfNeeded()
//        self.player?.pause()
//    }
//    
//    @objc func hideQuizView() {
//        self.quizContainerView?.isHidden = true
//        self.quizVC?.resetOptionsSelection()
//        self.player?.seek(to: .zero)
//        self.player?.play()
//    }
//    
//}
//
//extension PlayerCollectionViewCell: UITextViewDelegate {
//    
//    func textView(_ textView: UITextView,
//                  shouldInteractWith touchedURL: URL,
//                  in characterRange: NSRange,
//                  interaction: UITextItemInteraction) -> Bool {
//        
//        if touchedURL.absoluteString.contains("hash:") {
//            print("HASHTAG - \(touchedURL.absoluteString)")
//        } else if touchedURL.absoluteString.contains("user:") {
//            print("USER - \(touchedURL.absoluteString)")
//        } else {
//            self.textViewTapped()
//        }
//        return true
//    }
//    
//}
//
//extension String {
//    var lines: [String] { return self.components(separatedBy: NSCharacterSet.newlines) }
//}
//
//extension UITextView {
//    
//    // get visible 2 lines of descriptions
//    public func getVisibleText(for numberOfLines: Int) -> String {
//        
//        self.textContainer.maximumNumberOfLines = numberOfLines
//
//        guard self.text.count > 0 else { return self.text }
//
//        let range = self.visibleRange!
//        let visibleText: String = self.text.substring(with: Range(range, in: self.text)!)
//        print("visibleText == \(visibleText)")
//        
//        self.textContainer.maximumNumberOfLines = 0
//
//        return visibleText
//    }
//    
//    public var visibleRange: NSRange? {
//        guard let start = closestPosition(to: contentOffset),
//              let end = characterRange(at: CGPoint(x: contentOffset.x + bounds.maxX,
//                                                   y: contentOffset.y + bounds.maxY))?.end
//        else { return nil }
//        return NSMakeRange(offset(from: beginningOfDocument, to: start), offset(from: start, to: end))
//    }
//    
//    func resolveHashAndUserTags(_ isExpanded: Bool) {
//        
//        let nsText: NSString = self.text as NSString
//        let words: [String] = nsText.replacingOccurrences(of: "\n", with: " ").components(separatedBy: " ")
//        
//        let stringAttributes: [NSAttributedString.Key : Any] = [
//            NSAttributedString.Key.font : UIFont(name: "ROBOTO-REGULAR", size: UIDevice.current.userInterfaceIdiom == .pad ? 18.0 : 14.0)!,
//            NSAttributedString.Key.foregroundColor : UIColor.white
//        ]
//
//        let attrString = NSMutableAttributedString(string: self.text, attributes: stringAttributes)
//                
//        if self.getVisibleText(for: 2) != self.text, !isExpanded, words.count > 1 {
//            let matchRange: NSRange = nsText.range(of: words.last! as String)
//            attrString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.lightGray , range: matchRange)
//        }
//        for word in words {
//
//            if word.hasPrefix("#") {
//                
//                let matchRange:NSRange = nsText.range(of: word as String)
//                var stringifiedWord:String = word as String
//                stringifiedWord = String(stringifiedWord.dropFirst())
//
//                attrString.addAttribute(NSAttributedString.Key.link, value: "hash:\(stringifiedWord)", range: matchRange)
//                attrString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.green , range: matchRange)
//
//            } else if word.hasPrefix("@") {
//
//                let matchRange:NSRange = nsText.range(of: word as String)
//                var stringifiedWord:String = word as String
//                stringifiedWord = String(stringifiedWord.dropFirst())
//
//                attrString.addAttribute(NSAttributedString.Key.link, value: "user:\(stringifiedWord)", range: matchRange)
//                attrString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.green , range: matchRange)
//            }
//
//            self.attributedText = attrString
//        }
//    }
//    
//}
//
////--Anu
//extension PlayerCollectionViewCell {
//    
//    func getColoredText(text:String) -> NSMutableAttributedString{
//        /*
//        let string:NSMutableAttributedString = NSMutableAttributedString(string: text)
//        let words = text.components(separatedBy: " ")
//        
//        for i in 0...words.count-1 {
//
//            let word = words[i]
//
//            if (word.hasPrefix("#") || word.hasPrefix("@")) {
//                let range:NSRange = (string.string as NSString).range(of: word)
//                string.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.systemBlue, range: range)
//            }
//            else if !word.isEmpty {
//                let range:NSRange = (string.string as NSString).range(of: word)
//                string.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.white, range: range)
//            }
//        }
//        
//        return string
//        */
//        
//        let words = text.components(separatedBy: " ")
//
//        let string = NSMutableAttributedString()
//
//        for i in 0...words.count-1 {
//            if words[i].contains("#") {
//                string.append(NSAttributedString(string: words[i], attributes: [NSAttributedString.Key.foregroundColor: UIColor.red]));
//            }
//            else {
//                string.append(NSAttributedString(string: words[i], attributes: [NSAttributedString.Key.foregroundColor: UIColor.gray]))
//            }
//
//            string.append(NSAttributedString(string: " ", attributes: [NSAttributedString.Key.foregroundColor: UIColor.red]));
//        }
//
//        return string
//    }
//}
