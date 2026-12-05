//
//  CastandCrewDetailsShimmer.swift
//  MUVI-iOS
//
//  Created by Muvi on 04/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import Foundation
class CastandCrewDetailsShimmer: UIView{
    @IBOutlet var maincastDetails: UIView!
    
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
        Bundle.main.loadNibNamed("CastandCrewDetailsShimmer", owner: self, options: nil)
        addSubview(maincastDetails)
        maincastDetails.frame = self.bounds
        maincastDetails.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.maincastDetails.backgroundColor = UIColor.appbackgroundColor()
       
     
    }
}
