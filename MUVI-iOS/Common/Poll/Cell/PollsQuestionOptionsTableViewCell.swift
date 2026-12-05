//
//  PollsQuestionOptionsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 09/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class PollsQuestionOptionsTableViewCell: UITableViewCell {
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var progressView: UIView!
    
    //Questions Options Details
    @IBOutlet weak var optionsNameLabel: UILabel!
    @IBOutlet weak var optionStackView: UIStackView!
    @IBOutlet weak var optionVoteCountLabel: UILabel!
    @IBOutlet weak var optionPercentageLabel: UILabel!
    
    public lazy var progressBar = ALProgressBar()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.setupProgressBar()
    }
    
    private func setupProgressBar() {
        self.progressView.addSubview(progressBar)
        
        // Setup layout
        self.progressBar.translatesAutoresizingMaskIntoConstraints = false
        // Setup layout
        self.progressBar.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            self.progressBar.leadingAnchor.constraint(equalTo: self.progressView.leadingAnchor),
            self.progressBar.trailingAnchor.constraint(equalTo: self.progressView.trailingAnchor),
            self.progressBar.topAnchor.constraint(equalTo: self.progressView.topAnchor),
            self.progressBar.bottomAnchor.constraint(equalTo: self.progressView.bottomAnchor)
        ])
        
        self.progressView.backgroundColor = .placeHolderColor()
        self.progressView.layer.cornerRadius = 8
        self.progressView.clipsToBounds = true
        self.innerView.backgroundColor = .placeHolderColor()
        self.innerView.layer.cornerRadius = 8
        self.progressBar.backgroundColor = .placeHolderColor()
        self.progressBar.grooveColor = .clear

        self.optionsNameLabel.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.optionsNameLabel.numberOfLines = 0
        self.optionPercentageLabel.setLabelDefaultProperty(text: "", font: .lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
        self.optionVoteCountLabel.setLabelDefaultProperty(text: "", font: .lblNormal().withSize(12), textColor: .textColor(), textAlignment: .right)
        
    }
}
