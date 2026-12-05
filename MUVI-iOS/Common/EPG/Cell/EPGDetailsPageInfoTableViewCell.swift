//
//  EPGDetailsPageInfoTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 03/12/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class EPGDetailsPageInfoTableViewCell: UITableViewCell {
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var contentTitleLabel: UILabel!
    @IBOutlet weak var innerStackView: UIStackView!
    @IBOutlet weak var timeDescLabel: UILabel!
    @IBOutlet weak var descriptionLabel: ExpandableLabel!
    @IBOutlet weak var liveIcon: UIButton!

    private weak var descriptionTopConstraint: NSLayoutConstraint?
    private weak var descriptionBottomConstraint: NSLayoutConstraint?
    private var descriptionCollapsedHeightConstraint: NSLayoutConstraint?
    private var descriptionTopSpacing: CGFloat = 10
    private var descriptionBottomSpacing: CGFloat = 25
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.innerView.backgroundColor = .clear
        self.contentView.backgroundColor = .appbackgroundColor()
        self.contentTitleLabel.setLabelDefaultProperty(text: "First Move With Julia Chatterley First Move With Julia Chatterley First Move With Julia Chatterley", font: .lblBold().withSize(20), textColor: .textColor(), textAlignment: .left )
        self.descriptionLabel.setLabelDefaultProperty(text: "",font: UIFont.normalText().withSize(13),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
        self.timeDescLabel.setLabelDefaultProperty(text: "Tue 12 Nov   |   07:00 AM   |   30 Mins",font: UIFont.normalText().withSize(12),textColor: UIColor.descriptionTextColor(),textAlignment: .left)

        liveIcon.setButtonDefaultProperty(title:"Live", font: UIFont.lblNormal(),textColor:UIColor.white,backgroundColor: UIColor.gray,cornerRadius: 5)
      
        resolveDescriptionConstraints()
        setDescription(nil)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        setDescription(nil)
    }

    func setDescription(_ description: String?) {
        let trimmedDescription = description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let hasDescription = !trimmedDescription.isEmpty

        descriptionLabel.text = hasDescription ? trimmedDescription : ""
        descriptionLabel.isHidden = !hasDescription
        descriptionCollapsedHeightConstraint?.isActive = !hasDescription
        descriptionTopConstraint?.constant = hasDescription ? descriptionTopSpacing : 0
        descriptionBottomConstraint?.constant = hasDescription ? descriptionBottomSpacing : 0
    }

    private func resolveDescriptionConstraints() {
        descriptionTopConstraint = innerView.constraints.first { constraint in
            let firstView = constraint.firstItem as? UIView
            let secondView = constraint.secondItem as? UIView

            return firstView === descriptionLabel &&
                constraint.firstAttribute == .top &&
                secondView === innerStackView &&
                constraint.secondAttribute == .bottom
        }

        descriptionBottomConstraint = innerView.constraints.first { constraint in
            let firstView = constraint.firstItem as? UIView
            let secondView = constraint.secondItem as? UIView

            return (firstView === innerView &&
                    constraint.firstAttribute == .bottom &&
                    secondView === descriptionLabel &&
                    constraint.secondAttribute == .bottom) ||
                (firstView === descriptionLabel &&
                 constraint.firstAttribute == .bottom &&
                 secondView === innerView &&
                 constraint.secondAttribute == .bottom)
        }

        descriptionTopSpacing = descriptionTopConstraint?.constant ?? descriptionTopSpacing
        descriptionBottomSpacing = descriptionBottomConstraint?.constant ?? descriptionBottomSpacing
        descriptionCollapsedHeightConstraint = descriptionLabel.heightAnchor.constraint(equalToConstant: 0)
    }
}
