//
//  ContentPartnerDetailView.swift
//  Sapphire
//
//  Created by Simple Maurya on 25/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation

class ContentPartnerDetailView: UIView{
    @IBOutlet var mainContentPartnerView: UIView!
   
    @IBOutlet weak var coverImageView: UIImageView!
    @IBOutlet weak var partnerProfileImageview: UIImageView!
    @IBOutlet weak var companyNameLabel: UILabel!
    
    @IBOutlet weak var followersVideoDetailsLbl: UILabel!
    
    @IBOutlet weak var followButton: UIButton!
    
    override init(frame: CGRect)
    {
        super.init(frame: frame)
        
        initialSetUp()
    }

    @IBAction func followAction(_ sender: UIButton) {
        
    }
    
    func initialSetUp(){
        setUpUI()
       
    }
    
    private func setUpUI(){
        Bundle.main.loadNibNamed("ContentPartnerDetailView", owner: self, options: nil)
        addSubview(mainContentPartnerView)
       
        mainContentPartnerView.frame = self.bounds
        mainContentPartnerView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.mainContentPartnerView.backgroundColor = UIColor.appbackgroundColor()
        self.partnerProfileImageview.layer.cornerRadius = self.partnerProfileImageview.frame.size.width / 2
        self.partnerProfileImageview.layer.masksToBounds = true
        self.partnerProfileImageview.layer.borderColor = UIColor.textColor().cgColor
        self.partnerProfileImageview.layer.borderWidth = 2
            self.partnerProfileImageview.backgroundColor = UIColor.placeHolderColor()
            self.partnerProfileImageview.image = UIImage(named: "partnerProfile")
            self.partnerProfileImageview.tintColor = UIColor.textColor()
        
        self.companyNameLabel.textColor = .textColor()
        self.companyNameLabel.font = UIFont.channelFont()
        self.followersVideoDetailsLbl.textColor = .descriptionTextColor()
        self.followersVideoDetailsLbl.font = .lblNormal()
        self.followButton.layer.cornerRadius = self.followButton.frame.size.height/2
        self.followButton.layer.masksToBounds = true
        self.followButton.backgroundColor = .textColor()
        self.followButton.tintColor = .appbackgroundColor()
        self.followButton.titleLabel?.font = .btnViewAll()
        self.followButton.isHidden = true
    }
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

