//
//  ButtonWithBadge.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 23/11/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation

class ButtonWithBadge: UIButton {
    
    var isBadgeExist = false
    
    required init() {
        super.init(frame: .zero)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    func addBadge(withBadgeTag tag: Int, textColor: UIColor, badgeNo: String, fontName: UIFont = UIFont.normalText(), badgeSize size: CGSize = CGSize(width: 10, height: 10), indentTop: CGFloat = 0, indentRight: CGFloat = 0) {
        let badge: UILabel = {
            let bdg = UILabel(frame: CGRect(x: 0, y: 0, width: size.width, height: size.height))
            bdg.tag = tag
            bdg.text = badgeNo
            bdg.textAlignment = .center
            bdg.font = fontName
            bdg.font.withSize(size.height-8)
            bdg.textColor = textColor
            bdg.translatesAutoresizingMaskIntoConstraints = false
            bdg.layer.cornerRadius = bdg.bounds.size.height / 2
            bdg.layer.masksToBounds = true
            bdg.backgroundColor = .systemRed
            return bdg
        }()
        self.addSubview(badge)
        NSLayoutConstraint.activate([
            badge.rightAnchor.constraint(equalTo: self.rightAnchor, constant:  -indentRight),
            badge.topAnchor.constraint(equalTo: self.topAnchor, constant: indentTop),
            badge.widthAnchor.constraint(equalToConstant: size.width),
            badge.heightAnchor.constraint(equalToConstant: size.height)
        ])
    }
    
    func removeBadge(withBadgeTag tag: Int) {
        if let badge = self.viewWithTag(tag) {
            badge.removeFromSuperview()
        }
    }
}
