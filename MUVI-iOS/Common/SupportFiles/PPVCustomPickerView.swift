//
//  PPVCustomPickerView.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 25/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

final class PPVCustomPickerView: UIView {
    
    static let headerHeight: CGFloat = 48
    static let wheelHeight: CGFloat = 120 
    
    static var totalHeight: CGFloat { headerHeight + wheelHeight }

    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let doneButton = UIButton(type: .custom)   // .custom: no OS-styled button
    private let wheel = WheelPickerView()

    var onSelect: ((Int) -> Void)?
    var onDone: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        let background = UIColor.placeHolderColor()
        backgroundColor = background

        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = UIColor.textColor().withAlphaComponent(0.10)

        doneButton.setTitleColor(UIColor.textColor(), for: .normal)
        doneButton.titleLabel?.font = UIFont.lblBold().withSize(16)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.setTitle(LanguageTranslation.shared.getLangString(key: LanguageKey.DONE), for: .normal)
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

        wheel.translatesAutoresizingMaskIntoConstraints = false
        wheel.textColor = UIColor.textColor()
        wheel.highlightColor = UIColor.textColor().withAlphaComponent(0.10)
        wheel.onChange = { [weak self] index in self?.onSelect?(index) }

        addSubview(headerView)
        headerView.addSubview(doneButton)
        addSubview(wheel)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: topAnchor),
            headerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: Self.headerHeight),

            doneButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            doneButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            wheel.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            wheel.leadingAnchor.constraint(equalTo: leadingAnchor),
            wheel.trailingAnchor.constraint(equalTo: trailingAnchor),
            wheel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    func configure(items: [String], selectedIndex: Int) {
        wheel.items = items
        wheel.select(index: selectedIndex, animated: false)
    }

    @objc private func doneTapped() {
        // Commit whatever is centered, even if the wheel is still decelerating
        onSelect?(wheel.selectedIndex)
        onDone?()
    }
}

// MARK: - Wheel

final class WheelPickerView: UIView, UITableViewDataSource, UITableViewDelegate {

    var items: [String] = [] { didSet { tableView.reloadData() } }
    var textColor: UIColor = .white
    var highlightColor: UIColor = UIColor(white: 1, alpha: 0.08) { didSet { highlight.backgroundColor = highlightColor } }
    private(set) var selectedIndex = 0
    var onChange: ((Int) -> Void)?

    private let rowHeight: CGFloat = 44
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let highlight = UIView()
    private let haptic = UISelectionFeedbackGenerator()
    private var lastInset: CGFloat = -1

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear

        highlight.backgroundColor = highlightColor
        highlight.layer.cornerRadius = 12
        highlight.layer.cornerCurve = .continuous
        highlight.isUserInteractionEnabled = false
        addSubview(highlight)

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.rowHeight = rowHeight
        tableView.dataSource = self
        tableView.delegate = self
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.register(WheelCell.self, forCellReuseIdentifier: "WheelCell")
        addSubview(tableView)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        tableView.frame = bounds
        highlight.frame = CGRect(x: 16, y: (bounds.height - rowHeight) / 2,
                                 width: bounds.width - 32, height: rowHeight)

        let inset = (bounds.height - rowHeight) / 2
        if inset != lastInset {
            lastInset = inset
            tableView.contentInset = UIEdgeInsets(top: inset, left: 0, bottom: inset, right: 0)
            select(index: selectedIndex, animated: false)
        }
    }

    func select(index: Int, animated: Bool) {
        guard !items.isEmpty else { return }
        selectedIndex = max(0, min(index, items.count - 1))
        let y = CGFloat(selectedIndex) * rowHeight - tableView.contentInset.top
        tableView.setContentOffset(CGPoint(x: 0, y: y), animated: animated)
        DispatchQueue.main.async { [weak self] in self?.updateCellStyles() }
    }

    private func updateCellStyles() {
        let centerY = tableView.contentOffset.y + tableView.contentInset.top + rowHeight / 2
        for case let cell as WheelCell in tableView.visibleCells {
            cell.apply(distance: abs(cell.center.y - centerY) / rowHeight)
        }
    }

    private func index(forOffset y: CGFloat) -> Int {
        let raw = (y + tableView.contentInset.top) / rowHeight
        return max(0, min(Int(raw.rounded()), items.count - 1))
    }

    // MARK: DataSource / Delegate
    func tableView(_ tv: UITableView, numberOfRowsInSection section: Int) -> Int { items.count }

    func tableView(_ tv: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let cell = tv.dequeueReusableCell(withIdentifier: "WheelCell", for: ip) as! WheelCell
        cell.label.text = items[ip.row]
        cell.label.textColor = textColor
        return cell
    }

    func tableView(_ tv: UITableView, didSelectRowAt ip: IndexPath) {
        select(index: ip.row, animated: true)
        onChange?(ip.row)
    }

    func scrollViewDidScroll(_ sv: UIScrollView) {
        updateCellStyles()
        guard sv.isDragging || sv.isDecelerating, !items.isEmpty else { return }
        let idx = index(forOffset: sv.contentOffset.y)
        if idx != selectedIndex {
            selectedIndex = idx
            haptic.selectionChanged()
        }
    }

    func scrollViewWillEndDragging(_ sv: UIScrollView, withVelocity v: CGPoint,
                                   targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        guard !items.isEmpty else { return }
        let idx = index(forOffset: targetContentOffset.pointee.y)
        targetContentOffset.pointee.y = CGFloat(idx) * rowHeight - sv.contentInset.top
    }

    func scrollViewDidEndDecelerating(_ sv: UIScrollView) { onChange?(selectedIndex) }

    func scrollViewDidEndDragging(_ sv: UIScrollView, willDecelerate d: Bool) {
        if !d { onChange?(selectedIndex) }
    }
}

private final class WheelCell: UITableViewCell {
    let label = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        label.textAlignment = .center
        label.font = UIFont.lblNormal().withSize(16)
        label.lineBreakMode = .byTruncatingTail
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func apply(distance: CGFloat) {
        let d = min(distance, 3)
        label.alpha = max(0.25, 1 - d * 0.35)
        let s = max(0.82, 1 - d * 0.06)
        label.transform = CGAffineTransform(scaleX: s, y: s)
    }
}
