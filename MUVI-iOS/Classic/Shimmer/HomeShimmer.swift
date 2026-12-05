//
//  HomeShimmer.swift
//  MUVI-iOS
//
//  Created by Muvi on 12/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit

class HomeShimmer: UIView {

    @IBOutlet var mainView: UIView!

    override init(frame: CGRect) {
        super.init(frame: frame)
        initialSetUp()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func initialSetUp() { setUpUI() }

    private func setUpUI() {
        Bundle.main.loadNibNamed("HomeShimmer", owner: self, options: nil)
        addSubview(mainView)
        mainView.backgroundColor = UIColor.appbackgroundColor()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        mainView.frame = bounds      // always match, so frame can change after init
    }
}

