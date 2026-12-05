//
//  SetBannerUIElements.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 12/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import UIKit

extension AACarousel {
    @objc func setBannerElements(_ imageView: UIImageView, _ index: Int) {
        let template = MuviTemplate.shared.activeTemplate
        switch template {
            
        case .Phoenix:
            self.setBannerForPhoenix(imageView, index)
            break
                
        case .Raiden:
            self.setBannerForRaiden(imageView, index)
            break
                
        default:
            break
        }
    }
    
    func setBannerForPhoenix(_ imageView:UIImageView, _ index: Int) {
        /// Set banner button
        let bannerbtnText = bannerDetails.map { data in data.btn_text }
        for view in imageView.subviews where view is UIButton { view.removeFromSuperview() }
        let bannerBtn = UIButton()
        bannerBtn.setButtonDefaultProperty(title: bannerbtnText[index],
                                           font: UIFont.lblBold().withSize(20),
                                           textColor: UIColor.textColor(),
                                           backgroundColor: UIColor.buttonColor(),
                                           cornerRadius: 5)
        bannerBtn.addTarget(self, action: #selector(self.bannerBtnTapped), for: .touchUpInside)
        bannerBtn.contentEdgeInsets = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        bannerBtn.titleLabel?.lineBreakMode = .byWordWrapping
        bannerBtn.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerBtn)
        NSLayoutConstraint.activate([
            bannerBtn.heightAnchor.constraint(equalToConstant: 30),
            bannerBtn.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
            bannerBtn.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -25)
        ])

        /// If banner button is empty, hide button
        if bannerbtnText[index].isEmpty {
            bannerBtn.isHidden = true
        }

        /// Set banner label
        let bannerText = bannerDetails.map { data in data.banner_text }
        for view in imageView.subviews where view is UILabel { view.removeFromSuperview() }
        let bannerLbl = UILabel()
        bannerLbl.numberOfLines = 2
        bannerLbl.setLabelDefaultProperty(text: bannerText[index],
                                          font: UIFont.lblBold().withSize(20),
                                          textColor: UIColor.textColor(),
                                          textAlignment: .left)
        bannerLbl.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerLbl)

        if bannerBtn.isHidden {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
                bannerLbl.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -25)
            ])
        }
        else {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
                bannerLbl.bottomAnchor.constraint(equalTo: bannerBtn.bottomAnchor, constant: -40)
            ])
        }

        /// If banner text is empty, hide label
        if bannerText[index].isEmpty {
            bannerLbl.isHidden = true
        }
                
    }
    
    func setBannerForRaiden(_ imageView:UIImageView, _ index: Int) {
        /// Set banner button
        let bannerbtnText = bannerDetails.map { data in data.btn_text }
        for view in imageView.subviews where view is UIButton { view.removeFromSuperview() }
        let bannerBtn = UIButton()
        bannerBtn.setButtonDefaultProperty(title: bannerbtnText[index],
                                           font: UIFont.lblBold().withSize(20),
                                           textColor: UIColor.textColor(),
                                           backgroundColor: UIColor.buttonColor(),
                                           cornerRadius: 5)
        bannerBtn.addTarget(self, action: #selector(self.bannerBtnTapped), for: .touchUpInside)
        bannerBtn.contentEdgeInsets = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        bannerBtn.titleLabel?.lineBreakMode = .byWordWrapping
        bannerBtn.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerBtn)
        NSLayoutConstraint.activate([
            bannerBtn.heightAnchor.constraint(equalToConstant: 30),
            bannerBtn.centerXAnchor.constraint(equalTo: imageView.centerXAnchor, constant: 0),
            bannerBtn.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -40)
        ])
        
        /// If banner button is empty, hide button
        if bannerbtnText[index].isEmpty {
            bannerBtn.isHidden = true
        }
        
        /// Set banner label
        let bannerText = bannerDetails.map { data in data.banner_text }
        for view in imageView.subviews where view is UILabel { view.removeFromSuperview() }
        let bannerLbl = UILabel()
        bannerLbl.numberOfLines = 2
        bannerLbl.setLabelDefaultProperty(text: bannerText[index],
                                          font: UIFont.lblBold().withSize(20),
                                          textColor: UIColor.textColor(),
                                          textAlignment: .center)
        bannerLbl.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerLbl)
        
        if bannerBtn.isHidden {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
                bannerLbl.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -40)
            ])
        }
        else {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
                bannerLbl.bottomAnchor.constraint(equalTo: bannerBtn.bottomAnchor, constant: -45)
            ])
        }
       
        /// If banner text is empty, hide label
        if bannerText[index].isEmpty {
            bannerLbl.isHidden = true
        }
    }
    
    @objc func bannerBtnTapped() {
        self.delegate?.bannerButtonAction(index: currentIndex)
    }
    
    @objc func bannerImgTapped() {
        
    }
}
