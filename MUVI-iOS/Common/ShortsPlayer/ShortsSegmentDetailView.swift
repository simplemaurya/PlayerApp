//
//  ShortsSegmentDetailView.swift
//  MUVI-iOS
//
//  Created by Muvi on 27/09/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

enum DetailSegment {
    case overview
    case episodes
}

final class DetailSegmentView: UIView {
  
  private var segmentCount: CGFloat = 2
  
  private let underlineView = UIView()
  
  private var underlineLeadingConstraint: NSLayoutConstraint!
  
  private(set) lazy var segmentedControl: UISegmentedControl = {
    
    let items = [
      LanguageTranslation.shared.getLangString(key: LanguageKey.OVERVIEW),
      LanguageTranslation.shared.getLangString(key: LanguageKey.EPISODES)
    ]
    
    let sc = UISegmentedControl(items: items)
    
    sc.selectedSegmentIndex = 0
    sc.backgroundColor = .clear
    sc.selectedSegmentTintColor = .clear
    sc.removeBorder()
    
    sc.setBackgroundImage(
        UIImage(),
        for: .normal,
        barMetrics: .default
    )

    sc.setBackgroundImage(
        UIImage(),
        for: .selected,
        barMetrics: .default
    )

    sc.setBackgroundImage(
        UIImage(),
        for: .highlighted,
        barMetrics: .default
    )
    
    sc.setDividerImage(
        UIImage(),
        forLeftSegmentState: .normal,
        rightSegmentState: .normal,
        barMetrics: .default
    )
    
    sc.setDividerImage(
        UIImage(),
        forLeftSegmentState: .selected,
        rightSegmentState: .normal,
        barMetrics: .default
    )
    
    sc.setTitleTextAttributes(
      [.font: UIFont.lblBold().withSize(14),.foregroundColor: UIColor.descriptionTextColor()],
          for: .normal
      )
    
    sc.setTitleTextAttributes(
      [.font: UIFont.lblBold().withSize(14),.foregroundColor: UIColor.textColor()],
          for: .selected
      )
    
    sc.translatesAutoresizingMaskIntoConstraints = false
    
    sc.addTarget(
      self,
      action: #selector(segmentValueChanged(_:)),
      for: .valueChanged
    )
    
    return sc
  }()
  
  var onSegmentChanged: ((DetailSegment) -> Void)?
  
  // MARK: - Init
  
  override init(frame: CGRect) {
      super.init(frame: frame)
      setupUI()
  }

  required init?(coder: NSCoder) {
      super.init(coder: coder)
      setupUI()
  }
  
  // MARK: - UI Setup
  
  private func setupUI() {
    
    backgroundColor = .clear
    
    // MARK: Underline
    
    underlineView.backgroundColor = .textColor()
    underlineView.translatesAutoresizingMaskIntoConstraints = false
    
    addSubview(segmentedControl)
    addSubview(underlineView)
    
    // MARK: Constraints
    
    NSLayoutConstraint.activate([
      
      segmentedControl.topAnchor.constraint(
        equalTo: topAnchor,
        constant: 8
      ),
      
      segmentedControl.leadingAnchor.constraint(
        equalTo: leadingAnchor,
        constant: 0
      ),
      
      underlineView.topAnchor.constraint(
        equalTo: segmentedControl.bottomAnchor,
        constant: 4
      ),
      
      underlineView.heightAnchor.constraint(
        equalToConstant: 2
      ),
      
      underlineView.widthAnchor.constraint(
        equalTo: segmentedControl.widthAnchor,
        multiplier: 1 / segmentCount
      ),
      
      underlineView.bottomAnchor.constraint(
        equalTo: bottomAnchor,
        constant: -4
      )
    ])
    
    // Important:
    // Keep this constraint and only change its constant.
    underlineLeadingConstraint = underlineView.leadingAnchor.constraint(
      equalTo: segmentedControl.leadingAnchor
    )
    
    underlineLeadingConstraint.isActive = true
  }
  
  // MARK: - Layout
  
  override func layoutSubviews() {
    super.layoutSubviews()
    
    updateUnderlinePosition(animated: false)
  }
  
  
  func configure(hasOverview: Bool) {

      segmentedControl.removeAllSegments()

      if hasOverview {

          segmentCount = 2

          segmentedControl.insertSegment(
              withTitle: LanguageTranslation.shared.getLangString(
                  key: LanguageKey.OVERVIEW
              ),
              at: 0,
              animated: false
          )

          segmentedControl.insertSegment(
              withTitle: LanguageTranslation.shared.getLangString(
                  key: LanguageKey.EPISODES
              ),
              at: 1,
              animated: false
          )

      } else {

          segmentCount = 1

          segmentedControl.insertSegment(
              withTitle: LanguageTranslation.shared.getLangString(
                  key: LanguageKey.EPISODES
              ),
              at: 0,
              animated: false
          )
      }

      segmentedControl.selectedSegmentIndex = 0

      updateUnderlineWidth()
      updateUnderlinePosition(animated: false)
  }
  
  private func updateUnderlineWidth() {

      for constraint in constraints {

          if constraint.firstItem === underlineView &&
              constraint.firstAttribute == .width {

              constraint.isActive = false
          }
      }

      underlineView.widthAnchor.constraint(
          equalTo: segmentedControl.widthAnchor,
          multiplier: 1 / segmentCount
      ).isActive = true
    }
  
  // MARK: - Segment Handling
  
  @objc
  private func segmentValueChanged(_ sender: UISegmentedControl) {
    
    updateUnderlinePosition(animated: true)
    
    let segment: DetailSegment

      if sender.titleForSegment(at: sender.selectedSegmentIndex)
          == LanguageTranslation.shared.getLangString(
              key: LanguageKey.OVERVIEW
          ) {
          segment = .overview
      } else {
          segment = .episodes
      }
    
    onSegmentChanged?(segment)
  }
  
  // MARK: - Underline
  
  private func updateUnderlinePosition(animated: Bool) {
    
    guard segmentCount > 0 else {
      return
    }
    
    let segmentWidth =
    segmentedControl.bounds.width / segmentCount
    
    underlineLeadingConstraint.constant =
    segmentWidth * CGFloat(segmentedControl.selectedSegmentIndex)
    
    if animated {
        UIView.animate(
            withDuration: 0.25,
            delay: 0,
            options: [.curveEaseInOut, .beginFromCurrentState]
        ) {
            self.layoutIfNeeded()
        }
      } else {
          layoutIfNeeded()
      }
  }
  
}
