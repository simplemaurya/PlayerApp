//
//  MiniPlayCollectionViewCell.swift
//  Sapphire
//
//  Created by Anshuman Das on 20/05/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import AVKit
import Foundation

protocol MiniPlayCollecitonViewDelegate: AnyObject{
    func likeDislikeTapped(like_status:Int)
}

class MinisVideoContainerView: UIView {
    var playerLayer: CALayer?
    
    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: layer)
        playerLayer?.frame = self.bounds
    }
}

class MiniPlayCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var playerContainerView: MinisVideoContainerView!
    @IBOutlet weak var playerContainerViewWidthConstraint: NSLayoutConstraint!
    @IBOutlet weak var actIndicator: UIActivityIndicatorView!
    @IBOutlet weak var detailsContainerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var descriptionHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var separatorView: UIView!
    @IBOutlet weak var muteButton: UIButton!
    @IBOutlet weak var muteContainerView: UIView!
    @IBOutlet var profileLbl: UILabel!
    @IBOutlet var profileNameLbl: UILabel!
    @IBOutlet var profileImage: UIImageView!
    
    
    @IBOutlet var likeDislikeStackView: UIStackView!
    @IBOutlet weak var likeButton: UIButton!
    @IBOutlet weak var likeText: UILabel!
    @IBOutlet weak var dislikeText: UILabel!
    @IBOutlet weak var dislikeButton: UIButton!
    
    weak var delegate: MiniPlayCollecitonViewDelegate?
    var totalLikesCount = 0
    var mini: MiniPlayerStruct!
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    var isDescriptionExpanded: Bool = false
    var viewMoreText = " ..."
    var viewLessText = ""
    var tapGesture = UITapGestureRecognizer()
    var goToLogin:(()->())?
    var miniDescription: String! =  """
                                    Lorem_Ipsum is simply dummy text of the printing and #typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the #1500s, when an unknown printer took a galley of type and scrambled it to make a #type_specimen_book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially #unchanged. It was popularised in the #1960s with the release of #Letraset_sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like #Aldus_PageMaker including versions of Lorem Ipsum.
                                    """
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        self.setupUI()
        self.playerLayer = AVPlayerLayer(player: self.player)
        
        let tapTerm = UITapGestureRecognizer(target: self, action: #selector(textViewTapped))
        self.descriptionTextView.addGestureRecognizer(tapTerm)
        
//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(tapped))
//        self.playerContainerView.addGestureRecognizer(tapGestureRecognizer)
            
        let longPressRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(longPressed))
        longPressRecognizer.minimumPressDuration = 0.3
        self.playerContainerView.addGestureRecognizer(longPressRecognizer)
        
        
       
    }
    
    func setupUI() {
        self.profileNameLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.USER_NAME),font: UIFont.lblBold().withSize(14),textColor: UIColor.white,textAlignment: .left)
        
        self.titleLabel.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.TITLE),font: UIFont.lblBold().withSize(14),textColor: UIColor.white,textAlignment: .left)
        
        self.profileLbl.setLabelDefaultProperty(text:"U",font: UIFont.lblBold().withSize(14),textColor: UIColor.white,textAlignment: .center, backgroundColor:  UIColor(hex: "#A94D4D", alpha: 1.0))
        self.profileLbl.layer.cornerRadius = self.profileLbl.frame.height/2
        self.profileLbl.layer.masksToBounds = true
        self.profileLbl.layer.borderColor = UIColor.textColor().cgColor
        self.profileLbl.layer.borderWidth = 1
                                                    
        self.descriptionTextView.setTextViewDefaultProperty(font:  UIFont.normalText().withSize(12), textColor: UIColor.white, textAlignment: .left, backgroundColor: .clear)
        self.descriptionTextView.textContainerInset = UIEdgeInsets.zero;
        self.descriptionTextView.textContainer.lineFragmentPadding = 0;
        
        self.profileImage.isHidden = true
        self.titleLabel.isHidden = true
        
        self.profileImage.layer.cornerRadius = self.profileImage.frame.height / 2
        self.profileImage.layer.masksToBounds = true
        self.profileImage.layer.borderColor = UIColor.textColor().cgColor
        self.profileImage.layer.borderWidth = 1
    }
    
    @objc func textViewTapped() {
        self.manageDescription(isDescriptionExpanded)
    }
    
    func setAttributedText(_ textView: UITextView, isExpanded: Bool) {
        textView.layoutSubviews()
        textView.layoutIfNeeded()
        
        let tempTextView = UITextView()
        tempTextView.frame = CGRect(x: 0.0, y: 0.0, width: textView.frame.size.width, height: 32.0)
        tempTextView.text = self.miniDescription
        tempTextView.font = textView.font
        
        tempTextView.layoutSubviews()
        tempTextView.layoutIfNeeded()

        ///guard tempTextView.text.count > 0 else { return }
        
        if isExpanded == false {
            var visibleText = tempTextView.getVisibleText(for: 2)
            
            guard visibleText != textView.text else {
                textView.sizeToFit()
                self.descriptionHeightConstraint.constant = textView.frame.size.height + 10
                return
            }
            
            if visibleText != mini.contentDesc {
                visibleText.append(viewMoreText)
            }
            
            textView.text = visibleText
            textView.sizeToFit()
            self.descriptionHeightConstraint.constant = textView.frame.size.height + 10
        }
        else {
            var visibleText = tempTextView.getVisibleText(for: 2)
            if visibleText == mini.contentDesc {
               return
            }
            
            textView.text.append(viewLessText)
            tempTextView.sizeToFit()

            let distance = self.detailsContainerView.frame.origin.y - self.separatorView.frame.origin.y
            let descriptionMaxHeight = distance + self.detailsContainerView.frame.size.height - 28.0 - self.titleLabel.frame.size.height
            
            if descriptionMaxHeight > tempTextView.frame.size.height {
                self.descriptionHeightConstraint.constant = tempTextView.frame.size.height
                textView.isScrollEnabled = false

            }
            else {
                self.descriptionHeightConstraint.constant = descriptionMaxHeight
                textView.isScrollEnabled = true
            }
        }
        
        //textView.resolveHashAndUserTags(isExpanded)
    }
    
    func manageDescription(_ isExpanded: Bool, isDuringSetup: Bool = false) {
        self.descriptionTextView.text = self.miniDescription
        self.descriptionTextView.scrollsToTop = isExpanded
        self.descriptionTextView.isScrollEnabled = !isExpanded
        isDescriptionExpanded = !isExpanded
        setAttributedText(self.descriptionTextView, isExpanded: isDescriptionExpanded)
    }

//    @objc func tapped(sender: UITapGestureRecognizer){
//        self.muteContainerView.isHidden = false
//
//        if self.player?.isMuted == true {
//            self.player?.isMuted = false
//            self.muteButton.setImage(UIImage(named: "minis_unmute"), for: .normal)
//        }
//        else{
//            self.player?.isMuted = true
//            self.muteButton.setImage(UIImage(named: "minis_mute"), for: .normal)
//        }
//
//        let seconds = 2.0
//        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
//            self.muteContainerView.isHidden = true
//        }
//
//        let visibleText = self.descriptionTextView.getVisibleText(for: 2)
//        guard visibleText != descriptionTextView.text else { return }
//
//        if isDescriptionExpanded {
//            self.manageDescription(isDescriptionExpanded)
//        }
//    }

    @objc func longPressed(sender: UILongPressGestureRecognizer) {
        print("longpressed")
        
        if sender.state == .began {
            self.player?.pause()
            manageViews(hide: true)
        }
        else if sender.state == .ended {
            self.player?.play()
            manageViews(hide: false)
        }
    }
    
    func manageViews(hide: Bool) {
        UIView.transition(with: detailsContainerView, duration: 0.4, options: .transitionCrossDissolve, animations: {
            self.detailsContainerView.isHidden = hide
        })
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.playerContainerView.bounds = self.bounds
        self.layoutIfNeeded()
        self.setAttributedText(self.descriptionTextView, isExpanded: isDescriptionExpanded)
    }
    
    func setupUI(_ mini: MiniPlayerStruct) {
        self.mini = mini
        
        if mini.endUserDetails?.name != "" || mini.endUserDetails?.name != nil {
            self.profileNameLbl.text = mini.endUserDetails?.name
            self.profileLbl.text = mini.endUserDetails?.name?.prefix(1).uppercased()
        }
        
        if mini.endUserDetails?.profileImageurl?.contains("/no_image_available.") == true || mini.endUserDetails?.profileImageurl == "" || mini.endUserDetails?.profileImageurl == nil {
            self.profileLbl.isHidden = false
            self.profileImage.isHidden = true
        }
        else {
            self.profileLbl.isHidden = true
            self.profileImage.isHidden = false
            self.profileImage.kf.setImage(with: URL(string: mini.endUserDetails?.profileImageurl ?? ""))
        }
        
        self.miniDescription = self.mini.contentDesc
        self.titleLabel.text = self.mini.contentName
        self.totalLikesCount = self.mini.totalLikesCount ?? 0
        if self.totalLikesCount == 0{
            self.likeText.text = LanguageTranslation.shared.getLangString(key: LanguageKey.LIKE)
        }else{
            self.likeText.text = "\(self.totalLikesCount.roundedWithAbbreviations)"
        }
        self.likeText.font = UIFont.btnViewAll().withSize(12)
        self.likeText.textColor = .white
        likeButton.tag = 1
        self.dislikeText.text = LanguageTranslation.shared.getLangString(key: LanguageKey.DISLIKE)
        self.dislikeText.font = UIFont.btnViewAll().withSize(12)
        self.dislikeText.textColor = .white
        dislikeButton.tag = 2
        if self.mini.likeStatus == 1{
            self.likeButton.isSelected = true
            self.likeButton.tintColor = .buttonColor()
            self.dislikeButton.isSelected = false
        }else if self.mini.likeStatus == 2{
            self.likeButton.isSelected = false
            self.dislikeButton.isSelected = true
            self.dislikeButton.tintColor = .buttonColor()
        }
        else{
            self.likeButton.isSelected = false
            self.dislikeButton.isSelected = false
        }
        
        let mini_description_text = self.miniDescription.components(separatedBy:.whitespacesAndNewlines).filter { $0.count > 0 }.joined(separator: " ")
        self.descriptionTextView.delegate = self
        self.setAttributedText(self.descriptionTextView, isExpanded: isDescriptionExpanded)
    }
    
    @IBAction func likeDislikeTapped(_ sender: UIButton) {
        guard UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
        else{
            self.goToLogin?()
            return
        }
            if sender.tag == 1{
            self.dislikeButton.isSelected = false
            if sender.isSelected{
                self.totalLikesCount = self.totalLikesCount - 1
                if self.totalLikesCount == 0{
                    self.likeText.text = LanguageTranslation.shared.getLangString(key: LanguageKey.LIKE)
                }else{
                    self.likeText.text = "\(self.totalLikesCount.roundedWithAbbreviations)"
                }
                self.mini.likeStatus = 0
                self.delegate?.likeDislikeTapped(like_status: 0)
            }else{
                self.totalLikesCount = self.totalLikesCount + 1
                self.likeButton.tintColor = .buttonColor()
                self.likeText.text = "\(self.totalLikesCount.roundedWithAbbreviations)"
                self.mini.likeStatus = 1
                self.delegate?.likeDislikeTapped(like_status: 1)
            }
            
        }else if sender.tag == 2{
            self.likeButton.isSelected = false
            if sender.isSelected{
                self.mini.likeStatus = 0
                self.delegate?.likeDislikeTapped(like_status: 0)
            }else{
                if self.mini.likeStatus == 1{
                    self.totalLikesCount = self.totalLikesCount - 1
                    if totalLikesCount == 0{
                        self.likeText.text = LanguageTranslation.shared.getLangString(key: LanguageKey.LIKE)
                    }else{
                        self.likeText.text = "\(self.totalLikesCount.roundedWithAbbreviations)"
                    }
                    self.mini.likeStatus = 2
                }
                self.dislikeButton.tintColor = .buttonColor()
                self.delegate?.likeDislikeTapped(like_status: 2)
            }
        }
        sender.isSelected = !sender.isSelected
    }
    
}

extension Int {
    var roundedWithAbbreviations: String {
        let number = Double(self)
        let thousand = number / 1000
        let million = number / 1000000
        if million >= 1.0 {
            return "\(round(million*10)/10)M"
        }
        else if thousand >= 1.0 {
            return "\(round(thousand*10)/10)K"
        }
        else {
            return "\(self)"
        }
    }
}

extension MiniPlayCollectionViewCell: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldInteractWith touchedURL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        if touchedURL.absoluteString.contains("hash:") {
            print("HASHTAG - \(touchedURL.absoluteString)")
        }
        else if touchedURL.absoluteString.contains("user:") {
            print("USER - \(touchedURL.absoluteString)")
        }
        else {
            self.textViewTapped()
        }
        
        return true
    }
}

extension String {
    var lines: [String] { return self.components(separatedBy: NSCharacterSet.newlines) }
}

extension UITextView {
    // get visible 2 lines of descriptions
    public func getVisibleText(for numberOfLines: Int) -> String {
        self.textContainer.maximumNumberOfLines = numberOfLines
        guard self.text.count > 0 else { return self.text }

        let range = self.visibleRange!
        let visibleText: String = self.text.substring(with: Range(range, in: self.text)!)
        self.textContainer.maximumNumberOfLines = 0

        return visibleText
    }
    
    public var visibleRange: NSRange? {
        guard let start = closestPosition(to: contentOffset),
              let end = characterRange(at: CGPoint(x: contentOffset.x + bounds.maxX,
                                                   y: contentOffset.y + bounds.maxY))?.end
        else { return nil }
        return NSMakeRange(offset(from: beginningOfDocument, to: start), offset(from: start, to: end))
    }
    
    func resolveHashAndUserTags(_ isExpanded: Bool) {
        let nsText: NSString = self.text as NSString
        let words: [String] = nsText.replacingOccurrences(of: "\n", with: " ").components(separatedBy: " ")
        
        let stringAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.font : UIFont(name: "ROBOTO-REGULAR", size: UIDevice.current.userInterfaceIdiom == .pad ? 18.0 : 14.0)!,
            NSAttributedString.Key.foregroundColor : UIColor.white
        ]

        let attrString = NSMutableAttributedString(string: self.text, attributes: stringAttributes)
                
        if self.getVisibleText(for: 2) != self.text, !isExpanded, words.count > 1 {
            let matchRange: NSRange = nsText.range(of: words.last! as String)
            attrString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.lightGray , range: matchRange)
        }
        for word in words {

            if word.hasPrefix("#") {
                
                let matchRange:NSRange = nsText.range(of: word as String)
                var stringifiedWord:String = word as String
                stringifiedWord = String(stringifiedWord.dropFirst())

                attrString.addAttribute(NSAttributedString.Key.link, value: "hash:\(stringifiedWord)", range: matchRange)
                attrString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.green , range: matchRange)

            } else if word.hasPrefix("@") {

                let matchRange:NSRange = nsText.range(of: word as String)
                var stringifiedWord:String = word as String
                stringifiedWord = String(stringifiedWord.dropFirst())

                attrString.addAttribute(NSAttributedString.Key.link, value: "user:\(stringifiedWord)", range: matchRange)
                attrString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.green , range: matchRange)
            }

            self.attributedText = attrString
        }
    }
    
}
