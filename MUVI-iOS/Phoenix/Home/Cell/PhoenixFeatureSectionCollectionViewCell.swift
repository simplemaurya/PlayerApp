//
//  PhoenixFeatureSectionCollectionViewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 16/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixFeatureSectionCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var bannerAspectRatio: NSLayoutConstraint!
    @IBOutlet weak var imageBanner: UIImageView!
    @IBOutlet weak var appNameLabel: UILabel!
    @IBOutlet weak var gradient: UIImageView!
    @IBOutlet weak var playIcon: UIImageView!
    @IBOutlet weak var appNameLabelButtom: UILabel!
    @IBOutlet weak var maturityRatingLabel : UILabel!
    
    @IBOutlet weak var contentPartnerName: UILabel!
    
    @IBOutlet weak var contentPartnerImgview: UIImageView!
    
    @IBOutlet weak var noOfViews: UILabel!
    
    @IBOutlet weak var bannerView: UIView!
    
    @IBOutlet weak var contentPartnerView: UIView!
    
    //this view will be visible when contentpartnerwillbehidden to manage the cellsize
    @IBOutlet weak var alternativeContentPartnerView: UIView!
    @IBOutlet weak var freeTag: UIButton!
    
    @IBOutlet weak var recentWatchContentName: UILabel!
    @IBOutlet weak var recentWatchContentDuration: UILabel!
    
    @IBOutlet weak var playedProgress: UIProgressView!
    
    var recentlyWatchedSection = false
    private let rankLabel = PhoenixRankLabel()
    private var shouldShowRank = false
  
    var fromShorts = false
    
    let homePageViewModel = HomePageViewModel()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        imageBanner.layer.cornerRadius = 4.0
        imageBanner.layer.masksToBounds = true
        clipsToBounds = false
        contentView.clipsToBounds = false
        bannerView.clipsToBounds = false
        contentPartnerImgview.layer.cornerRadius = contentPartnerImgview.frame.size.height/2
        contentPartnerImgview.layer.masksToBounds = true
        contentPartnerImgview.backgroundColor = UIColor.placeHolderColor()
        contentPartnerImgview.layer.borderColor = UIColor.textColor().cgColor
        contentPartnerImgview.layer.borderWidth = 2
        imageBanner.clipsToBounds = true
        //playIcon.setFAIconWithName(icon: .FAPlayCircle, textColor: UIColor.buttonColor().withAlphaComponent(0.8))
        playIcon.backgroundColor = UIColor.appbackgroundColor()
        playIcon.image = UIImage(named: "play_button_icon")
        playIcon.tintColor = UIColor.buttonColor()
        playIcon.layer.cornerRadius = playIcon.frame.height/2
        
        appNameLabel.font = UIFont.normalText().withSize(13)
        appNameLabel.numberOfLines = 2
        
        contentPartnerName.font = UIFont.normalText().withSize(13)
        contentPartnerName.textColor = .textColor()
        noOfViews.font = UIFont.normalText().withSize(11)
        noOfViews.textColor = .placeHolderColor()
        
        recentWatchContentName.font = UIFont.lblBold().withSize(13)
        recentWatchContentName.textColor = .textColor()
        
        recentWatchContentDuration.font = UIFont.normalText().withSize(12)
        recentWatchContentDuration.textColor = .descriptionTextColor()
        
        playedProgress.progressTintColor = UIColor.buttonColor()
        playedProgress.tintColor = UIColor.descriptionTextColor()
        
        setupRankLabel()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()

        // bannerView is inside a stack view. Its arranged-subview frames may
        // still contain the storyboard size when the cell itself is laid out.
        // Resolve the nested Auto Layout pass before positioning the rank.
        contentView.layoutIfNeeded()
        bannerView.layoutIfNeeded()
        layoutRankLabel()
    }

    override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        super.apply(layoutAttributes)
        setNeedsLayout()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        configureRank(0, isVisible: false)
        rankLabel.frame = .zero
    }
    
    func configureRank(_ rank: Int, isVisible: Bool) {
        shouldShowRank = isVisible
        rankLabel.text = isVisible ? "\(rank)" : nil
        rankLabel.isHidden = true
        rankLabel.setNeedsDisplay()

        guard isVisible else {
            rankLabel.frame = .zero
            return
        }

        // The ranking UI is custom. Calculate its geometry only after this
        // reusable cell receives its final poster frame.
        setNeedsLayout()
    }
    
    private func setupRankLabel() {
        rankLabel.isHidden = true
        rankLabel.textColor = .white
        rankLabel.textAlignment = .center
        rankLabel.horizontalScale = 1.0
        rankLabel.verticalScale = 1.0
        rankLabel.adjustsFontSizeToFitWidth = false
        rankLabel.isAccessibilityElement = false
        rankLabel.layer.shadowColor = UIColor.black.cgColor
        rankLabel.layer.shadowOpacity = 0.7
        rankLabel.layer.shadowRadius = 4
        rankLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        rankLabel.layer.zPosition = 1000
        bannerView.insertSubview(rankLabel, aboveSubview: imageBanner)
    }
    
    private func layoutRankLabel() {
        let posterFrame = imageBanner.frame
        guard shouldShowRank, posterFrame.width > 0, posterFrame.height > 0 else {
            rankLabel.isHidden = true
            return
        }

        let fontSize = min(max(posterFrame.height * 0.68, 54), 75)
        let baseFont = UIFont(name: "RobotoCondensed-Bold", size: fontSize) ??
            UIFont.systemFont(ofSize: fontSize, weight: .bold)
        rankLabel.font = baseFont
        rankLabel.kerning = (rankLabel.text?.count ?? 0) > 1 ? -7.0 : 0

        let textWidth = ceil(((rankLabel.text ?? "") as NSString).size(withAttributes: [
            .font: rankLabel.font as Any,
            .kern: rankLabel.kerning
        ]).width * rankLabel.horizontalScale)
        let labelWidth = min(posterFrame.width + 12, textWidth + 12)

        // The rank's visual center sits exactly on the poster's leading edge.
        let x = posterFrame.minX - (labelWidth / 2)
        
        rankLabel.frame = CGRect(
            x: x,
            y: posterFrame.maxY - (fontSize * 0.92) - 15,
            width: labelWidth,
            height: fontSize
        )
        
        bannerView.bringSubviewToFront(rankLabel)
        applyRankGradient()
        rankLabel.isHidden = false
    }
    
    private func applyRankGradient() {
        guard rankLabel.bounds.width > 0, rankLabel.bounds.height > 0 else { return }
        
        let renderer = UIGraphicsImageRenderer(size: rankLabel.bounds.size)
        let image = renderer.image { rendererContext in
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let colors = [
                UIColor.white.cgColor,
                UIColor.white.cgColor,
                UIColor(white: 0.72, alpha: 1).cgColor
            ] as CFArray
            let locations: [CGFloat] = [0, 0.58, 1]
            guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) else { return }
            
            rendererContext.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: rankLabel.bounds.height),
                options: []
            )
        }
        rankLabel.textColor = UIColor(patternImage: image)
    }
    
    var contentList: ContentList! {
        didSet {
            
            if self.recentlyWatchedSection{
                self.recentWatchContentName.isHidden = false
                self.recentWatchContentDuration.isHidden = false
                self.playedProgress.isHidden = false
                self.playIcon.isHidden = false
                self.appNameLabel.isHidden = true
                
                let progress = Double(self.contentList.watchPercentage ?? 0)/100
                
                self.playedProgress.progress = Float(progress)
                self.recentWatchContentName.text = homePageViewModel.formatContentName(contentList: contentList)
                
                let (hours,min,sec) = homePageViewModel.calculateLeftDuration(contentList: contentList)
                if hours > 0 {
                    self.recentWatchContentDuration.text = "\(hours)h \(min)m left"
                } else if min > 0{
                    self.recentWatchContentDuration.text = "\(min)m left"
                }else if sec > 0{
                    self.recentWatchContentDuration.text = "1m left"
                }else{
                    self.recentWatchContentDuration.text = ""
                }
               if contentList.contentAssetType == 4 || contentList.contentAssetType == 8 || self.fromShorts
                {
                    self.playedProgress.isHidden = true
                    self.recentWatchContentDuration.text = ""
                    self.recentWatchContentDuration.isHidden = self.fromShorts ? true : false
                }
            }else{
                self.recentWatchContentName.isHidden = true
                self.recentWatchContentDuration.isHidden = true
                self.playedProgress.isHidden = true
                
            }
        }
    }
}


private final class PhoenixRankLabel: UILabel {
    var outlineColor: UIColor = .black
    var outlineWidth: CGFloat = 1.5
    var kerning: CGFloat = 0 {
        didSet { setNeedsDisplay() }
    }
    var horizontalScale: CGFloat = 1.0 {
        didSet { setNeedsDisplay() }
    }
    var verticalScale: CGFloat = 1.0 {
        didSet { setNeedsDisplay() }
    }
    
    override func drawText(in rect: CGRect) {
        guard let text = text, let font = font, outlineWidth > 0 else {
            super.drawText(in: rect)
            return
        }
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = textAlignment
        paragraphStyle.lineBreakMode = lineBreakMode
        
        let rankText = text as NSString
        let xScale = max(horizontalScale, 0.01)
        let yScale = max(verticalScale, 0.01)
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.saveGState()
        context.translateBy(x: rect.midX, y: rect.maxY)
        context.scaleBy(x: xScale, y: yScale)
        context.translateBy(x: -rect.midX, y: -rect.maxY)
        defer { context.restoreGState() }

        let commonAttributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .paragraphStyle: paragraphStyle,
            .kern: kerning
        ]
        let diagonalOffset = outlineWidth * 0.707
        let outlineOffsets = [
            CGPoint(x: -outlineWidth, y: 0),
            CGPoint(x: outlineWidth, y: 0),
            CGPoint(x: 0, y: -outlineWidth),
            CGPoint(x: 0, y: outlineWidth),
            CGPoint(x: -diagonalOffset, y: -diagonalOffset),
            CGPoint(x: diagonalOffset, y: -diagonalOffset),
            CGPoint(x: -diagonalOffset, y: diagonalOffset),
            CGPoint(x: diagonalOffset, y: diagonalOffset)
        ]
        
        var outlineAttributes = commonAttributes
        outlineAttributes[.foregroundColor] = outlineColor
        outlineOffsets.forEach { offset in
            rankText.draw(
                in: rect.offsetBy(dx: offset.x, dy: offset.y),
                withAttributes: outlineAttributes
            )
        }
        
        var fillAttributes = commonAttributes
        fillAttributes[.foregroundColor] = textColor ?? UIColor.white
        rankText.draw(in: rect, withAttributes: fillAttributes)
    }
}
