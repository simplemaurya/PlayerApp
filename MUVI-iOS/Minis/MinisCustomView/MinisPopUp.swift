//
//  MinisPopUp.swift
//  Sapphire
//
//  Created by Anshuman Das on 10/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class MinisPopUp: UIView {
    
    @IBOutlet var contentView: UIView!
    @IBOutlet var closePopUpView: UIButton!
    @IBOutlet var popUpView: UIView!
    @IBOutlet var minisImg: UIImageView!
    @IBOutlet var minisLbl: UIButton!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    func commonInit() {
        Bundle.main.loadNibNamed("MinisPopUp", owner: self, options: nil)
        addSubview(contentView)
        contentView.frame = self.bounds
        contentView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        setUpUI()
    }
    
    func setUpUI() {
        contentView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        popUpView.clipsToBounds = true
        popUpView.layer.cornerRadius = 15
        popUpView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        popUpView.backgroundColor = UIColor.appbackgroundColor()

        minisImg.tintColor = UIColor.textColor()
        minisLbl.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.CREATE_MINI), font:UIFont.lblBold().withSize(15.0),textColor:UIColor.textColor(),backgroundColor:UIColor.clear)
    }

}
