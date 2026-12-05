//
//  ScreenRecordingViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 07/08/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class ScreenRecordingViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        self.view.backgroundColor = UIColor.appbackgroundColor()
        
        let imageView = UIImageView()
        imageView.image = UIImage(named: "noCamera")?.withRenderingMode(.alwaysTemplate)
        imageView.tintColor = .textColor()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        let messageLabel = UILabel()
        messageLabel.text = LanguageKey.SCREEN_RECORD_TEXT_RESTRICT
        messageLabel.textColor = .textColor()
        messageLabel.font = .lblNormal().withSize(12)
        messageLabel.numberOfLines = 0
        messageLabel.setLineSpacing(3)
        messageLabel.textAlignment = .center
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView(arrangedSubviews: [imageView, messageLabel])
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        let okButton = UIButton(type: .system)
        okButton.setTitle(LanguageKey.OK, for: .normal)
        okButton.setTitleColor(.white, for: .normal)
        okButton.backgroundColor = .buttonColor()
        okButton.titleLabel?.font = .lblBold().withSize(14)
        okButton.layer.cornerRadius = 5
        okButton.translatesAutoresizingMaskIntoConstraints = false
        okButton.addTarget(self, action: #selector(okButtonTapped), for: .touchUpInside)
        
        self.view.addSubview(stackView)
        self.view.addSubview(okButton)
        
        NSLayoutConstraint.activate([
            okButton.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            okButton.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
            okButton.widthAnchor.constraint(equalToConstant: 100),
            okButton.heightAnchor.constraint(equalToConstant: 35),
            
            stackView.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            stackView.bottomAnchor.constraint(equalTo: okButton.topAnchor, constant: -25),
            stackView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -20)
        ])
    }
    
    @objc private func okButtonTapped() {
        ScreenRecordingMonitor.shared.terminateApp()
    }

}
