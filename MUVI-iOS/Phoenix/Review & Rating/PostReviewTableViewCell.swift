//
//  PostReviewTableViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 28/08/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

protocol PostReviewDelegate:AnyObject{
    func postReviewTapped(rating:Int,review:String)
    func maxCharacter(limitCrossed:Bool)
}

class PostReviewTableViewCell: UITableViewCell,UITextViewDelegate {
    @IBOutlet weak var ratingLbl: UILabel!
    
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var postReviewBtn: UIButton!
    @IBOutlet weak var writeReviewLbl: UILabel!
    @IBOutlet weak var reviewTextview: UITextView!
    weak var delegate : PostReviewDelegate?
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
        // Initialization code
    }

    func setupUI(){
        postReviewBtn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.POST), font:UIFont.lblBold().withSize(17), isEnabled: false)
        postReviewBtn.alpha = 0.3
        self.postReviewBtn.backgroundColor = UIColor.buttonColor()
        self.postReviewBtn.tintColor = .textColor()
        self.ratingLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.RATING).uppercased(),font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        self.writeReviewLbl.setLabelDefaultProperty(text:LanguageTranslation.shared.getLangString(key: LanguageKey.WRITE_YOUR_REVIEW).uppercased(),font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
        self.ratingView.rating = 0
        ratingView.settings.starSize = 30
        ratingView.filledColor = .starColor()
        ratingView.filledBorderColor = .starColor()
        ratingView.emptyColor = .white.withAlphaComponent(0.1)
        ratingView.emptyBorderColor = .white.withAlphaComponent(0.1)
        ratingView.didFinishTouchingCosmos = didFinishTouchingCosmos
        self.reviewTextview.backgroundColor = .white.withAlphaComponent(0.1)
        self.reviewTextview.layer.cornerRadius = 10
        self.reviewTextview.text = "Message"
        reviewTextview.textColor = UIColor.descriptionTextColor()
        reviewTextview.delegate = self
        self.ratingLbl.isHidden = !self.appD.isRatingEnabled
        self.ratingView.isHidden = !self.appD.isRatingEnabled
        self.writeReviewLbl.isHidden = !self.appD.isReviewEnabled
        self.reviewTextview.isHidden = !self.appD.isReviewEnabled
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    @IBAction func postReviewAction(_ sender: UIButton) {
        self.postReviewBtn.isEnabled = false
        self.delegate?.postReviewTapped(rating: Int(ratingView.rating), review: reviewTextview.text ?? "")
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == UIColor.descriptionTextColor() {
            textView.text = nil
            textView.textColor = UIColor.textColor()
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        let blankText = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        if textView.text.isEmpty || blankText == "" {
            textView.text = "Message"
            textView.textColor = UIColor.descriptionTextColor()
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        let blankText = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
//        if !appD.isRatingEnabled{
            if blankText != ""{
                postReviewBtn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.POST), font:UIFont.lblBold().withSize(17), isEnabled: true)
                postReviewBtn.alpha = 1.0
            }
            else if self.ratingView.rating == 0{
                postReviewBtn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.POST), font:UIFont.lblBold().withSize(17), isEnabled: false)
                postReviewBtn.alpha = 0.3
            }
//        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        var newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        let numberOfChars = newText.count
        print("normal typing")
        if numberOfChars > 3000{
            newText = newText.ns.substring(with: NSRange(location: 0, length:3000))
            textView.text = newText
            postReviewBtn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.POST), font:UIFont.lblBold().withSize(17), isEnabled: true)
            postReviewBtn.alpha = 1.0
            self.delegate?.maxCharacter(limitCrossed: true)
            return false
        }else{
            return true
        }
        
    }
    
    private func didFinishTouchingCosmos(_ rating: Double) {
        if rating > 0{
            postReviewBtn.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.POST), font:UIFont.lblBold().withSize(17), isEnabled: true)
            postReviewBtn.alpha = 1.0
        }
      }
}
