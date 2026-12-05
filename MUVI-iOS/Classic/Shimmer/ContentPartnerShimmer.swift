//
//  DtailsShimmer.swift
//  MUVI-iOS
//
//  Created by Muvi on 03/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import Foundation
class ContentPartnerShimmer: UIView{
    
    @IBOutlet var mainDetails: UIView!
    
    override init(frame: CGRect)
    {
        super.init(frame: frame)
        
        initialSetUp()
    }
    
    func initialSetUp(){
        setUpUI()
       
    }
    

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setUpUI(){
        Bundle.main.loadNibNamed("ContentPartnerShimmer", owner: self, options: nil)
        addSubview(mainDetails)
        mainDetails.frame = self.bounds
        mainDetails.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.mainDetails.backgroundColor = UIColor.appbackgroundColor()
       
     
    }
}
