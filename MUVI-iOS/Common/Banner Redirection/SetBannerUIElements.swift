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
        let bannerbtnText = bannerDetails.map { data in data.btn_text }
        let bannerText = bannerDetails.map { data in data.banner_text }
        
        /// Set gradient image
        self.setGradientImage(imageView, bannerTxtEmpty: bannerText[index].isEmpty, template: .Phoenix)
        
        /// Set banner button
        for view in imageView.subviews where view is UIButton { view.removeFromSuperview() }
        let bannerBtn = UIButton()
        bannerBtn.setButtonDefaultProperty(title: bannerbtnText[index],
                                           font: UIFont.lblNormal().withSize(12),//20
                                           textColor: UIColor.textColor(),
                                           backgroundColor: UIColor.buttonColor(),
                                           cornerRadius: 8)
        bannerBtn.addTarget(self, action: #selector(self.bannerBtnTapped), for: .touchUpInside)
        bannerBtn.contentEdgeInsets = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        bannerBtn.titleLabel?.lineBreakMode = .byWordWrapping
        bannerBtn.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerBtn)
        NSLayoutConstraint.activate([
            bannerBtn.heightAnchor.constraint(equalToConstant: 30),
            bannerBtn.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 20),
            bannerBtn.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -35)//-25
        ])

        /// If banner button is empty, hide button
        if bannerbtnText[index].isEmpty {
            bannerBtn.isHidden = true
        }

        /// Set banner label
        for view in imageView.subviews where view is UILabel { view.removeFromSuperview() }
        let bannerLbl = UILabel()
        bannerLbl.numberOfLines = 2
        bannerLbl.setLabelDefaultProperty(text: bannerText[index],
                                          font: UIFont.lblNormal().withSize(15),//20
                                          textColor: UIColor.textColor(),
                                          textAlignment: .left,
                                          backgroundColor: .clear)
        bannerLbl.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerLbl)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.bannerLblTapped))
        bannerLbl.isUserInteractionEnabled = true
        bannerLbl.addGestureRecognizer(tap)

        if bannerBtn.isHidden {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 20),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -20),
                bannerLbl.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -25)
            ])
        }
        else {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 20),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -20),
                bannerLbl.bottomAnchor.constraint(equalTo: bannerBtn.bottomAnchor, constant: -40) //5dp in android
            ])
        }

        /// If banner text is empty, hide label
        if bannerText[index].isEmpty {
            bannerLbl.isHidden = true
        }
    }
    
    func setBannerForRaiden(_ imageView:UIImageView, _ index: Int) {
        let bannerbtnText = bannerDetails.map { data in data.btn_text }
        let bannerText = bannerDetails.map { data in data.banner_text }
        
        /// Set gradient image
        self.setGradientImage(imageView, bannerTxtEmpty: bannerText[index].isEmpty, template: .Raiden)
        
        /// Set banner button
        for view in imageView.subviews where view is UIButton { view.removeFromSuperview() }
        let bannerBtn = UIButton()
        bannerBtn.setButtonDefaultProperty(title: bannerbtnText[index],
                                           font: UIFont.lblNormal().withSize(12),
                                           textColor: UIColor.textColor(),
                                           backgroundColor: UIColor.buttonColor(),
                                           cornerRadius: 30/2)
        bannerBtn.addTarget(self, action: #selector(self.bannerBtnTapped), for: .touchUpInside)
        bannerBtn.contentEdgeInsets = UIEdgeInsets(top: 8, left: 15, bottom: 8, right: 15)
        bannerBtn.titleLabel?.lineBreakMode = .byWordWrapping
        bannerBtn.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerBtn)
        NSLayoutConstraint.activate([
            bannerBtn.heightAnchor.constraint(equalToConstant: 30),
            bannerBtn.centerXAnchor.constraint(equalTo: imageView.centerXAnchor, constant: 0),
            bannerBtn.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -50)//-40
        ])
        
        /// If banner button is empty, hide button
        if bannerbtnText[index].isEmpty {
            bannerBtn.isHidden = true
        }
        
        /// Set banner label
        for view in imageView.subviews where view is UILabel { view.removeFromSuperview() }
        let bannerLbl = UILabel()
        bannerLbl.numberOfLines = 2
        bannerLbl.setLabelDefaultProperty(text: bannerText[index],
                                          font: UIFont.lblNormal().withSize(15),
                                          textColor: UIColor.textColor(),
                                          textAlignment: .center,
                                          backgroundColor: .clear)
        bannerLbl.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(bannerLbl)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.bannerLblTapped))
        bannerLbl.isUserInteractionEnabled = true
        bannerLbl.addGestureRecognizer(tap)
        
        if bannerBtn.isHidden {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
                bannerLbl.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -50)//-40
            ])
        }
        else {
            NSLayoutConstraint.activate([
                bannerLbl.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),
                bannerLbl.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
                bannerLbl.bottomAnchor.constraint(equalTo: bannerBtn.bottomAnchor, constant: -45)//-45
            ])
        }
       
        /// If banner text is empty, hide label
        if bannerText[index].isEmpty {
            bannerLbl.isHidden = true
        }
    }
    
    func setGradientImage(_ imageView:UIImageView, bannerTxtEmpty: Bool = false, template: TemplateName) {
        for view in imageView.subviews where view is UIImageView {
            if view.restorationIdentifier == "gradient_overlay" {
                view.removeFromSuperview()
            }
        }
        let gradientImage = UIImageView()
        gradientImage.restorationIdentifier = "gradient_overlay"
        
        if bannerTxtEmpty {
            gradientImage.image = nil
        }
        else {
            if template == .Phoenix {
                gradientImage.image = UIImage(named: "banner_overlay_phoenix")
            }
            else if template == .Raiden {
                gradientImage.image = UIImage(named: "banner_overlay_raiden")
            }
            else {
                gradientImage.image = nil
            }
        }
        
        gradientImage.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(gradientImage)
        gradientImage.backgroundColor = .clear
        NSLayoutConstraint.activate([
            gradientImage.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 0),
            gradientImage.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 0),
            gradientImage.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 0),
            gradientImage.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 0)
        ])
    }
    
    @objc func bannerBtnTapped() {
        self.delegate?.bannerAction(index: currentIndex, bannerType: .BUTTON)
    }
    
    @objc func bannerImgTapped(_ gesture: UITapGestureRecognizer) {
        if gesture.view is UIImageView {
            self.delegate?.bannerAction(index: currentIndex, bannerType: .IMAGE)
        }
    }
    
    @objc func bannerLblTapped(_ gesture: UITapGestureRecognizer) {}
}
