//
//  MuviPlayerView+EmbeddedSubtitles.swift
//  MUVI-iOS
//

import Foundation
import AVFoundation
import AVKit
import MuviPlayer

private struct EmbeddedSubtitleAssociatedKeys {
    static var legibleOutputKey: UInt8 = 0
}

public extension MuviPlayerView {

    fileprivate var legibleOutput: AVPlayerItemLegibleOutput? {
        get { objc_getAssociatedObject(self, &EmbeddedSubtitleAssociatedKeys.legibleOutputKey) as? AVPlayerItemLegibleOutput }
        set { objc_setAssociatedObject(self, &EmbeddedSubtitleAssociatedKeys.legibleOutputKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    func addSubtitles(fromEmbedded option: AVMediaSelectionOption, in group: AVMediaSelectionGroup, item: AVPlayerItem, _ isfullscreen: Bool = false) {
        self.removeSubtitles()    // if this exists
        self.subtitleLabel?.text = nil
        self.subtitleLabel?.attributedText = nil
        self.subtitleLabel?.removeFromSuperview()
        item.select(option, in: group)
        self.addSubtitleLabel(_isfullscreen: isfullscreen)
        self.subtitleLabel?.isHidden = false  
        self.attachLegibleOutput(to: item)
    }

    func removeEmbeddedSubtitles(item: AVPlayerItem, group: AVMediaSelectionGroup) {
        item.select(nil, in: group)
        detachLegibleOutput(from: item)
        self.subtitleLabel?.removeFromSuperview()
    }

    fileprivate func attachLegibleOutput(to item: AVPlayerItem) {
        self.subtitleLabel?.text = ""
        detachLegibleOutput(from: item)

        let output = AVPlayerItemLegibleOutput()
        if #available(iOS 14.0, *) {
            output.suppressesPlayerRendering = true
        }
        output.setDelegate(self, queue: .main)
        item.add(output)
        self.legibleOutput = output
    }

    fileprivate func detachLegibleOutput(from item: AVPlayerItem) {
        if let output = self.legibleOutput {
            item.remove(output)
        }
        self.legibleOutput = nil
    }
}

extension MuviPlayerView: AVPlayerItemLegibleOutputPushDelegate {
    public func legibleOutput(_ output: AVPlayerItemLegibleOutput,
                               didOutputAttributedStrings strings: [NSAttributedString],
                               nativeSampleBuffers nativeSamples: [Any],
                               forItemTime itemTime: CMTime) {

        guard let label = self.subtitleLabel else { return }
        guard let cue = strings.first,
              !cue.string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            label.attributedText = nil
            return
        }
        
        let styled = NSMutableAttributedString(attributedString: cue)
        styled.addAttribute(.backgroundColor,
                             value: self.subtitleBackgroundColor.withAlphaComponent(self.subtitleBackgroundOpacity),
                             range: NSRange(location: 0, length: styled.length))
        
        label.attributedText = styled

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            Thread.callStackSymbols.forEach {
                print($0)
            }
        }
    }
}
