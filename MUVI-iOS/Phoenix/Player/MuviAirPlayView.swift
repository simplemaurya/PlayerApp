//
//  MuviAirPlayView.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 23/01/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Foundation
import AVKit
import MuviPlayer

open class MuviAirPlayView: UIView {
    // MARK: - Properties
    
    private let airPlayImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "airPlayMuviIcon"))
        imageView.tintColor = UIColor.airplayTextColor()
        imageView.contentMode = .scaleAspectFill
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = LanguageTranslation.shared.getLangString(key: LanguageKey.AIR_PLAY)
        label.font = UIFont.lblBold().withSize(18)
        label.textColor = UIColor.airplayTextColor()
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_PLAYING_ON_THE_TV_USING_AIRPLAY)
        label.textColor = UIColor.airplayTextColor()
        label.font = UIFont.lblNormal().withSize(14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 5
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    // Assume you have a variable to store the AirPlay device name
    var airPlayDeviceName: String? {
        didSet {
            // Update the label text when the AirPlay device name changes
            updateDescriptionLabelText()
        }
    }
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        setupViews()
        setupConstraints()
    }
    
    // MARK: - Setup
    private func setupViews() {
        addSubview(airPlayImageView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(descriptionLabel)
        addSubview(stackView)
    }
    
    // Function to update the description label text
    private func updateDescriptionLabelText() {
        if let deviceName = airPlayDeviceName {
            descriptionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_PLAYING_ON_THE_TV_USING_AIRPLAY)
            //descriptionLabel.text = "\(LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_PLAYING_ON_THE) ) \(deviceName) \(LanguageTranslation.shared.getLangString(key: LanguageKey.USING_AIRPLAY))"
        } else {
            descriptionLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.THIS_VIDEO_IS_PLAYING_ON_THE_TV_USING_AIRPLAY)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Stack View Constraints
            stackView.centerXAnchor.constraint(equalTo: centerXAnchor), // Center horizontally
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: 20), // Center vertically
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            // AirPlay Image View Constraints
            airPlayImageView.centerXAnchor.constraint(equalTo: stackView.centerXAnchor),
            airPlayImageView.bottomAnchor.constraint(equalTo: stackView.topAnchor, constant: -5), // Adjust vertical space as needed
            airPlayImageView.widthAnchor.constraint(equalToConstant: 80),
            airPlayImageView.heightAnchor.constraint(equalToConstant: 80),
        ])
    }
}

/// Releases the native AirPlay sheet before a Phoenix or Raiden player finishes.
final class AirPlayRoutePickerCoordinator: NSObject, AVRoutePickerViewDelegate {
    private var isPresentingRoutes = false

    func routePickerViewWillBeginPresentingRoutes(_ routePickerView: AVRoutePickerView) {
        isPresentingRoutes = true
    }

    func routePickerViewDidEndPresentingRoutes(_ routePickerView: AVRoutePickerView) {
        isPresentingRoutes = false
    }

    private func replacement(for picker: AVRoutePickerView) -> AVRoutePickerView {
        let replacement = AVRoutePickerView(frame: picker.frame)
        replacement.delegate = self
        replacement.tintColor = picker.tintColor
        replacement.activeTintColor = picker.activeTintColor
        replacement.prioritizesVideoDevices = picker.prioritizesVideoDevices
        if #available(iOS 16.0, *) {
            replacement.customRoutingController = picker.customRoutingController
        }
        replacement.autoresizingMask = picker.autoresizingMask
        replacement.translatesAutoresizingMaskIntoConstraints = picker.translatesAutoresizingMaskIntoConstraints
        replacement.contentMode = picker.contentMode
        replacement.isHidden = picker.isHidden
        replacement.alpha = picker.alpha
        replacement.isUserInteractionEnabled = picker.isUserInteractionEnabled
        replacement.accessibilityIdentifier = picker.accessibilityIdentifier
        replacement.accessibilityLabel = picker.accessibilityLabel
        replacement.accessibilityHint = picker.accessibilityHint

        // Host controls can be anchored to the public AirPlay view. Rebind those
        // constraints so they do not retain the old picker or lose their layout.
        var constraints: [NSLayoutConstraint] = []
        var ancestor: UIView? = picker
        while let view = ancestor {
            constraints += view.constraints.filter {
                guard $0.isActive, type(of: $0) == NSLayoutConstraint.self,
                      $0.firstItem === picker || $0.secondItem === picker else { return false }
                // AVKit also installs private constraints on its own view and
                // children. A new picker creates those itself; copy only host
                // anchors and explicit dimensions, never AVKit's internals.
                if view === picker {
                    return $0.firstItem === picker && $0.secondItem == nil
                        && ($0.firstAttribute == .width || $0.firstAttribute == .height)
                }
                let otherItem = $0.firstItem === picker ? $0.secondItem : $0.firstItem
                let otherView = (otherItem as? UIView) ?? (otherItem as? UILayoutGuide)?.owningView
                if let otherView = otherView, otherView.isDescendant(of: picker) {
                    return false
                }
                return true
            }
            ancestor = view.superview
        }
        let replacements = constraints.map { constraint -> NSLayoutConstraint in
            let copy = NSLayoutConstraint(
                item: constraint.firstItem === picker ? replacement : constraint.firstItem!,
                attribute: constraint.firstAttribute,
                relatedBy: constraint.relation,
                toItem: constraint.secondItem === picker ? replacement : constraint.secondItem,
                attribute: constraint.secondAttribute,
                multiplier: constraint.multiplier,
                constant: constraint.constant
            )
            copy.priority = constraint.priority
            copy.identifier = constraint.identifier
            return copy
        }
        NSLayoutConstraint.deactivate(constraints)
        if let container = picker.superview,
           let index = container.subviews.firstIndex(of: picker) {
            container.insertSubview(replacement, at: index)
        }
        picker.removeFromSuperview()
        NSLayoutConstraint.activate(replacements.filter { constraint in
            guard let secondItem = constraint.secondItem else { return true }
            let firstView = (constraint.firstItem as? UIView)
                ?? (constraint.firstItem as? UILayoutGuide)?.owningView
            let secondView = (secondItem as? UIView) ?? (secondItem as? UILayoutGuide)?.owningView
            guard let firstView = firstView, let secondView = secondView else { return false }
            // AVKit may remove a companion view when the picker is detached.
            // Its constraints must not be attached to the replacement picker.
            var commonAncestor: UIView? = firstView
            while let view = commonAncestor {
                if secondView.isDescendant(of: view) { return true }
                commonAncestor = view.superview
            }
            return false
        })
        isPresentingRoutes = false
        return replacement
    }

    /// Release the system picker before the host closes or reuses its player.
    func dismissRoutes(in controls: MuviPlayerControls?, completion: @escaping () -> Void) {
        guard isPresentingRoutes else {
            completion()
            return
        }
        DispatchQueue.main.async { [weak self, weak controls] in
            if let self = self, let controls = controls, self.isPresentingRoutes {
                self.replacePicker(in: controls)
            }
            // All local references to the old picker are released before completion.
            DispatchQueue.main.async(execute: completion)
        }
    }

    private func replacePicker(in controls: MuviPlayerControls) {
        guard let picker = controls.airplayButton else { return }
        controls.airplayButton = replacement(for: picker)
    }
}
