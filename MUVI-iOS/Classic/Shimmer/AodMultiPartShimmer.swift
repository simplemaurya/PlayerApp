//
//  AodMultiPartShimmer.swift
//  MUVI-iOS
//
//  Created by Muvi on 03/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import Foundation
class AodMultiPartShimmer: UIView{
    @IBOutlet var mainAodMultiPart: UIView!
    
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
        Bundle.main.loadNibNamed("AodMultiPartShimmer", owner: self, options: nil)
        addSubview(mainAodMultiPart)
        mainAodMultiPart.frame = self.bounds
        mainAodMultiPart.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.mainAodMultiPart.backgroundColor = UIColor.appbackgroundColor()
       
     
    }
}
