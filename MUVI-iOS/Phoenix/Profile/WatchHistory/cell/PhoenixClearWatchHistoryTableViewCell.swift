//
//  PhoenixClearWatchHistoryTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 25/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixClearWatchHistoryTableViewCell: UITableViewCell {

  @IBOutlet weak var clearWatchHistoryButton: UIButton!

  override func awakeFromNib() {
    super.awakeFromNib()
    // Initialization code
    self.clearWatchHistoryButton.backgroundColor = UIColor.placeHolderColor()
      self.clearWatchHistoryButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.CLEAR_HISTORY), for: .normal)
    self.clearWatchHistoryButton.setTitleColor(UIColor.descriptionTextColor(), for: .normal)
    self.clearWatchHistoryButton.titleLabel?.font = UIFont.lblNormal().withSize(14)
    self.clearWatchHistoryButton.layer.cornerRadius = 4
    self.clearWatchHistoryButton.layer.masksToBounds = true
    self.clearWatchHistoryButton.isHidden = true
  }
}
