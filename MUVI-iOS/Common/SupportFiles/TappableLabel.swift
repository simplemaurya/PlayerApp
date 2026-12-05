//
//  TappableLabel.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 24/08/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit
import Foundation

class TappableLabel: UILabel {

    var tappableRange: NSRange?
    var onTapRange: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        isUserInteractionEnabled = true

        let gesture = UITapGestureRecognizer(
            target: self,
            action: #selector(handleTap(_:))
        )

        addGestureRecognizer(gesture)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard let attributedText = attributedText,
              let tappableRange = tappableRange else {
            return
        }

        layoutIfNeeded()

        let textStorage = NSTextStorage(attributedString: attributedText)
        let layoutManager = NSLayoutManager()

        let textContainer = NSTextContainer(
            size: CGSize(
                width: bounds.width,
                height: .greatestFiniteMagnitude
            )
        )

        textContainer.lineFragmentPadding = 0
        textContainer.maximumNumberOfLines = 0
        textContainer.lineBreakMode = .byWordWrapping

        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        let location = gesture.location(in: self)

        let textRect = layoutManager.usedRect(for: textContainer)

        // UILabel text alignment
        var xOffset: CGFloat = 0

        switch textAlignment {
        case .center:
            xOffset = (bounds.width - textRect.width) / 2
        case .right:
            xOffset = bounds.width - textRect.width
        default:
            xOffset = 0
        }

        let yOffset = (bounds.height - textRect.height) / 2

        let point = CGPoint(
            x: location.x - xOffset,
            y: location.y - yOffset
        )

        guard textRect.contains(point) else {
            return
        }

        let characterIndex = layoutManager.characterIndex(
            for: point,
            in: textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )

        if NSLocationInRange(characterIndex, tappableRange) {
            onTapRange?()
        }
    }
}
