//
//  ReferralHistoryHeaderView.swift
//  MUVI-iOS
//
//  Created by Muvi on 08/01/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

enum ReferralStatus : String{
  case AVAILABLE = "Available"
  case USED = "Used"
  case PENDING = "Pending"
}

protocol SegmentHeaderDelegate : AnyObject{
  func segmentChanged(index:Int)
}

final class ReferralHistoryHeaderView: UITableViewHeaderFooterView {

    static let identifier = "ReferralSegmentHeaderView"

    weak var delegate: SegmentHeaderDelegate?

    private let segmentCount: CGFloat = 4

    private let titleLabel = UILabel()
    private let underlineView = UIView()
    private var underlineLeadingConstraint: NSLayoutConstraint!

    private(set) lazy var segmentedControl: UISegmentedControl = {
        let items = [
          LanguageTranslation.shared.getLangString(key: LanguageKey.ALL),
          LanguageTranslation.shared.getLangString(key: LanguageKey.AVAILABLE),
          LanguageTranslation.shared.getLangString(key: LanguageKey.USED),
          LanguageTranslation.shared.getLangString(key: LanguageKey.PENDING)
        ]

        let sc = UISegmentedControl(items: items)
        sc.selectedSegmentIndex = 0
        sc.backgroundColor = .clear
        sc.selectedSegmentTintColor = .clear
        sc.removeBorder()
        sc.translatesAutoresizingMaskIntoConstraints = false
        sc.addTarget(self,
                     action: #selector(segmentValueChanged(_:)),
                     for: .valueChanged)
        return sc
    }()

    // MARK: - Init

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI Setup

    private func setupUI() {
        contentView.backgroundColor = .appbackgroundColor()

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.textColor = UIColor.textColor()
        titleLabel.font = UIDevice.current.userInterfaceIdiom == .pad
            ? UIFont.lblHeader().withSize(20)
            : UIFont.lblHeader().withSize(14)
        titleLabel.text = LanguageTranslation.shared
        .getLangString(key: LanguageKey.REFERRAL_HISTORY)

        underlineView.backgroundColor = .buttonColor()
        underlineView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(titleLabel)
        contentView.addSubview(segmentedControl)
        contentView.addSubview(underlineView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),

            segmentedControl.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            segmentedControl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            segmentedControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            underlineView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 4),
            underlineView.heightAnchor.constraint(equalToConstant: 2),
            underlineView.widthAnchor.constraint(
                equalTo: segmentedControl.widthAnchor,
                multiplier: 1 / segmentCount
            ),
            underlineView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4)
        ])

        underlineLeadingConstraint = underlineView.leadingAnchor.constraint(
            equalTo: segmentedControl.leadingAnchor
        )
        underlineLeadingConstraint.isActive = true
    }

    // MARK: - Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        updateUnderlinePosition()
    }

    // MARK: - Segment Handling

    @objc private func segmentValueChanged(_ sender: UISegmentedControl) {
        updateUnderlinePosition()
        delegate?.segmentChanged(index: sender.selectedSegmentIndex)
    }

    private func updateUnderlinePosition() {
        let segmentWidth = segmentedControl.frame.width / segmentCount
        underlineLeadingConstraint.constant =
            segmentWidth * CGFloat(segmentedControl.selectedSegmentIndex)
          UIView.animate(withDuration: 0.25) {
              self.layoutIfNeeded()
          }        
    }

    // MARK: - Public API

    func setSelectedIndex(_ index: Int) {
        segmentedControl.selectedSegmentIndex = index
        updateUnderlinePosition()
    }
}
