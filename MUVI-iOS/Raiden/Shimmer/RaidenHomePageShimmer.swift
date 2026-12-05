//
//  RaidenHomePageShimmer.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 13/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenHomePageShimmer: UIView {
  
  @IBOutlet var mainView: UIView!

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
      Bundle.main.loadNibNamed("RaidenHomePageShimmer", owner: self, options: nil)
      addSubview(mainView)
      mainView.frame = self.bounds
      mainView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
      self.mainView.backgroundColor = UIColor.appbackgroundColor()

  }
}
