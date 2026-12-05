//
//  RaidenMultipartVideoShimmer.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 18/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Foundation

class RaidenMultipartVideoShimmer: UIView {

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
      Bundle.main.loadNibNamed("RaidenMultipartVideoShimmer", owner: self, options: nil)
      addSubview(mainDetails)
      mainDetails.frame = self.bounds
      mainDetails.autoresizingMask = [.flexibleHeight, .flexibleWidth]
      self.mainDetails.backgroundColor = UIColor.appbackgroundColor()


  }
}
