//
//  Subtitles.swift
//  Subtitles
//
//  Created by mhergon on 23/12/15.
//  Copyright © 2015 mhergon. All rights reserved.
//

import ObjectiveC
import MediaPlayer
import AVKit
import CoreMedia

private struct AssociatedKeys {
    static var FontKey = "FontKey"
    static var ColorKey = "FontKey"
    static var SubtitleKey = "SubtitleKey"
    static var SubtitleHeightKey = "SubtitleHeightKey"
    static var PayloadKey = "PayloadKey"
}

@objc public class MuviOfflineDRMSubtitles : NSObject {
    
    // MARK: - Properties
    fileprivate var parsedPayload: NSDictionary?
    
    // MARK: - Public methods
    public init(file filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        
        // Get string
        let string = try! String(contentsOf: filePath, encoding: encoding)
        
        // Parse string
        parsedPayload = MuviOfflineDRMSubtitles.parseSubRip(string)
        
    }
    
    @objc public init(subtitles string: String) {
        
        // Parse string
        parsedPayload = MuviOfflineDRMSubtitles.parseSubRip(string)
        
    }
    
    /// Search subtitles at time
    ///
    /// - Parameter time: Time
    /// - Returns: String if exists
    @objc public func searchSubtitles(at time: TimeInterval) -> String? {
        
        return MuviOfflineDRMSubtitles.searchSubtitles(parsedPayload, time)
        
    }
    
    // MARK: - Private methods
    
    /// Subtitle parser
    ///
    /// - Parameter payload: Input string
    /// - Returns: NSDictionary
    fileprivate static func parseSubRip(_ payload: String) -> NSDictionary? {
        
        do {
            
            // Prepare payload
            var payload = payload.replacingOccurrences(of: "\n\r\n", with: "\n\n")
            payload = payload.replacingOccurrences(of: "\n\n\n", with: "\n\n")
            payload = payload.replacingOccurrences(of: "\r\n", with: "\n")
            
            // Parsed dict
            let parsed = NSMutableDictionary()
            
            // Get groups
            let regexStr = "([\\d:,.]+)\\s+-{2}\\>\\s+([\\d:,.]+)\\n([\\s\\S]*?(?=\\n{2,}|$))"
            let regex = try NSRegularExpression(pattern: regexStr, options: .caseInsensitive)
            let matches = regex.matches(in: payload, options: [], range: NSRange(location: 0, length: payload.count))
            //regex.matches(in: payload, options: NSRegularExpression.MatchingOptions(rawValue: 0), range: NSMakeRange(0, payload.count))
           
            var indx = 0
            
            for m in matches {
                print("\n")
                let group = (payload as NSString).substring(with: m.range)
                
                // Get index
                var regex = try NSRegularExpression(pattern: "[0-9]", options: .caseInsensitive)
                var match = regex.matches(in: group, options: [], range: NSRange(location: 0, length: group.count))
                //regex.matches(in: group, options: NSRegularExpression.MatchingOptions(rawValue: 0), range: NSMakeRange(0, group.count))
                
                guard let i = match.first else {
                    continue
                }
                
                let index = indx//(group as NSString).substring(with: i.range)
                
                // Get "from" & "to" time
                regex = try NSRegularExpression(pattern: "\\d{1,2}:\\d{1,2}:\\d{1,2}[,.]\\d{1,3}", options: .caseInsensitive)
                match = regex.matches(in: group, options: NSRegularExpression.MatchingOptions(rawValue: 0), range: NSMakeRange(0, group.count))
                
                guard match.count == 2 else {
                    continue
                }
                guard let from = match.first, let to = match.last else {
                    continue
                }
                
                var h: TimeInterval = 0.0, m: TimeInterval = 0.0, s: TimeInterval = 0.0, c: TimeInterval = 0.0
                
                let fromStr = (group as NSString).substring(with: from.range)
                var scanner = Scanner(string: fromStr)
                scanner.scanDouble(&h)
                scanner.scanString(":", into: nil)
                scanner.scanDouble(&m)
                scanner.scanString(":", into: nil)
                scanner.scanDouble(&s)
                scanner.scanString(",", into: nil)
                scanner.scanDouble(&c)
                let fromTime = (h * 3600.0) + (m * 60.0) + s + (c / 1000.0)
                
                let toStr = (group as NSString).substring(with: to.range)
                scanner = Scanner(string: toStr)
                scanner.scanDouble(&h)
                scanner.scanString(":", into: nil)
                scanner.scanDouble(&m)
                scanner.scanString(":", into: nil)
                scanner.scanDouble(&s)
                scanner.scanString(",", into: nil)
                scanner.scanDouble(&c)
                let toTime = (h * 3600.0) + (m * 60.0) + s + (c / 1000.0)
                
                // Get text & check if empty
                let range = NSMakeRange(0, to.range.location + to.range.length + 1)
                guard (group as NSString).length - range.length > 0 else {
                    continue
                }
                let text = (group as NSString).replacingCharacters(in: range, with: "")
                
                // Create final object
                let final = NSMutableDictionary()
                final["from"] = fromTime
                final["to"] = toTime
                final["text"] = text
                parsed[index] = final
                
                indx = indx + 1
            }
            
            print("@@@@@@@@@@@@@ parsed", parsed)
            return parsed
            
        } catch {
            return nil
        }
    }
    
    /// Search subtitle on time
    ///
    /// - Parameters:
    ///   - payload: Inout payload
    ///   - time: Time
    /// - Returns: String
    fileprivate static func searchSubtitles(_ payload: NSDictionary?, _ time: TimeInterval) -> String? {
        
        let predicate = NSPredicate(format: "(%f >= %K) AND (%f <= %K)", time, "from", time, "to")
        
        guard let values = payload?.allValues, let result = (values as NSArray).filtered(using: predicate).first as? NSDictionary else {
            return nil
        }
        
        guard let text = result.value(forKey: "text") as? String else {
            return nil
        }
        
        return text.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        
    }
    
}

extension OfflineExpressPlayViewController {
    
    // MARK: - Public properties
    var subtitleLabel: SubtitleLabel? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.SubtitleKey) as? SubtitleLabel }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.SubtitleKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    // MARK: - Private properties
    fileprivate var subtitleLabelHeightConstraint: NSLayoutConstraint? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.SubtitleHeightKey) as? NSLayoutConstraint }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.SubtitleHeightKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    fileprivate var parsedPayload: NSDictionary? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.PayloadKey) as? NSDictionary }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.PayloadKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    // MARK: - Public methods
    
    
    /// To add subtitle from remote file path
    /// - Parameters:
    ///   - filePath: Remote file path
    ///   - encoding: Encoding type
    func addSubtitles(fileFromRemote filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        self.subtitleLabel?.removeFromSuperview()
        open(fileFromRemote: filePath, encoding: encoding)
        // Create label
        
//        return self
    }
    
    /// To add subtitle from local file path
    /// - Parameters:
    ///   - filePath: Local file path
    ///   - encoding: Encoding type
    func addSubtitles(fileFromLocal filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        self.subtitleLabel?.removeFromSuperview()
        open(fileFromLocal: filePath, encoding: encoding)
        // Create label
        addSubtitleLabel()
        
        //        return self
        
    }
    
    internal func open(fileFromLocal filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        
        let contents = try! String(contentsOf: filePath, encoding: encoding)
        show(subtitles: contents)
    }
    
    internal func open(fileFromRemote filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        
        subtitleLabel?.text = ""
        URLSession.shared.dataTask(with: filePath, completionHandler: { (data, response, error) -> Void in
            
            if let httpResponse = response as? HTTPURLResponse {
                let statusCode = httpResponse.statusCode
                
                //Check status code
                if statusCode != 200 {
                    NSLog("Subtitle Error: \(httpResponse.statusCode) - \(error?.localizedDescription ?? "")")
                    return
                }
            }
            // Update UI elements on main thread
            DispatchQueue.main.async(execute: {
                self.subtitleLabel?.text = ""
                
                if let checkData = data as Data? {
                    if let contents = String(data: checkData, encoding: encoding) {
                        self.addSubtitleLabel()
                        self.show(subtitles: contents)
                    }
                }
                
            })
        }).resume()
    }
    
    internal func show(subtitles string: String) {
        // Parse
        parsedPayload = MuviOfflineDRMSubtitles.parseSubRip(string)
        addPeriodicNotification(parsedPayload: parsedPayload!)
    }
    
    internal func showByDictionary(dictionaryContent: NSMutableDictionary) {
        
        // Add Dictionary content direct to Payload
        parsedPayload = dictionaryContent
        addPeriodicNotification(parsedPayload: parsedPayload!)
    }
    
    internal func addPeriodicNotification(parsedPayload: NSDictionary) {
        // Add periodic notifications
        self.avPlayer?.addPeriodicTimeObserver (
            forInterval: CMTimeMake(value: 1, timescale: 60),
            queue: DispatchQueue.main,
            using: { [weak self] (time) -> Void in
                
                
                guard let strongSelf = self else { return }
                guard let label = strongSelf.subtitleLabel else { return }
                
                // Search && show subtitles
                var subtitleText = MuviOfflineDRMSubtitles.searchSubtitles(strongSelf.parsedPayload, time.seconds)
                
                // Making multiline subtitle as per the text
                subtitleText = subtitleText?.replacingOccurrences(of: "<br>", with: "")
                subtitleText = subtitleText?.replacingOccurrences(of: "</br>", with: "\n")
                subtitleText = subtitleText?.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
                
                let subtitleTexts = subtitleText?.components(separatedBy: "\n")
                let finalAttribString = NSMutableAttributedString()
                
                for index in 0 ..< (subtitleTexts?.count ?? 0){
                    let attribString = NSMutableAttributedString(string: subtitleTexts?[index] ?? "")
                    attribString.addAttribute(.backgroundColor, value: UIColor.clear, range: NSRange(location: 0, length: attribString.length))
                    
                    finalAttribString.append(attribString)
                    finalAttribString.append(NSAttributedString(string: "\n"))
                }
                
                label.attributedText = finalAttribString
                // Adjust size
                let baseSize = CGSize(width: label.bounds.width, height: CGFloat.greatestFiniteMagnitude)
                let rect = label.sizeThatFits(baseSize)
                if label.text != nil {
                    strongSelf.subtitleLabelHeightConstraint?.constant = rect.height + 5.0
                } else {
                    strongSelf.subtitleLabelHeightConstraint?.constant = rect.height
                }
                
        })
        
    }
    
    
    fileprivate func addSubtitleLabel() {
        
//        subtitleLabel = self.dummySubTitleLabel
        subtitleLabel = SubtitleLabel()
        subtitleLabel?.subtitleFontColor = UIColor(hexString: UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_FCOLOR) ?? "") ?? .white
        
        let opacityString = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_OPACITY) ?? "100"
        let opacity = (Double(opacityString) ?? 100) / 100.0
        
        let backgroundColor = UIColor(hexString: UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_BCOLOR) ?? "") ?? .black
        subtitleLabel?.backgroundColor = backgroundColor.withAlphaComponent(CGFloat(opacity))
     
        let fontSize = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_SIZE) ?? ""
        
        let sizeMapping: [String: CGFloat] = [
            "40": 24, // XXLarge
            "36": 20, // XLarge
            "32": 18, // Large
            "28": 16, // Normal
            "24": 14, // Small
            "22": 12, // XSmall
            "16": 10  // XXSmall
        ]
        
        let subtitleFontSize = sizeMapping[fontSize] ?? 16
        let fontFamily = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_FONT) ?? ""
        
        switch fontFamily {
        case "monospace":
            subtitleLabel?.subtitleFont = UIFont.monospacedSystemFont(
                ofSize: subtitleFontSize,
                weight: .regular
            )

        case "sans-serif", "sansserif":
            subtitleLabel?.subtitleFont =
                UIFont(name: "SansSerif", size: subtitleFontSize)
                ?? UIFont.systemFont(ofSize: subtitleFontSize)

        case "initial": //Default font
            subtitleLabel?.subtitleFont =
                UIFont(name: "Roboto-Regular", size: subtitleFontSize)
                ?? UIFont.systemFont(ofSize: subtitleFontSize)

        default:
            subtitleLabel?.subtitleFont =
            UIFont.systemFont(ofSize: subtitleFontSize)
        }
        
        self.playerView.addSubview(subtitleLabel!)
        
        NSLayoutConstraint.activate([
            subtitleLabel!.centerXAnchor.constraint(equalTo: playerView.centerXAnchor),
            subtitleLabel!.bottomAnchor.constraint(equalTo: playerView.bottomAnchor, constant: -40),
            
            // Maximum width = 90% of player width
            subtitleLabel!.widthAnchor.constraint(lessThanOrEqualTo: playerView.widthAnchor, multiplier: 0.9)
        ])
    }
    
    
    /// To remove subtitle
    func removeSubtitles(){
        self.subtitleLabel?.removeFromSuperview()
    }
    
}

extension PhoenixOfflineExpressPlayViewController {
    
    // MARK: - Public properties
    var subtitleLabel: SubtitleLabel? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.SubtitleKey) as? SubtitleLabel }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.SubtitleKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    // MARK: - Private properties
    fileprivate var subtitleLabelHeightConstraint: NSLayoutConstraint? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.SubtitleHeightKey) as? NSLayoutConstraint }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.SubtitleHeightKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    fileprivate var parsedPayload: NSDictionary? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.PayloadKey) as? NSDictionary }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.PayloadKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    // MARK: - Public methods
    
    
    /// To add subtitle from remote file path
    /// - Parameters:
    ///   - filePath: Remote file path
    ///   - encoding: Encoding type
    func addSubtitles(fileFromRemote filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        self.subtitleLabel?.removeFromSuperview()
        open(fileFromRemote: filePath, encoding: encoding)
        // Create label
        
//        return self
    }
    
    /// To add subtitle from local file path
    /// - Parameters:
    ///   - filePath: Local file path
    ///   - encoding: Encoding type
    func addSubtitles(fileFromLocal filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        self.subtitleLabel?.removeFromSuperview()
        open(fileFromLocal: filePath, encoding: encoding)
        // Create label
        addSubtitleLabel()
        
        //        return self
        
    }
    
    internal func open(fileFromLocal filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        
        let contents = try! String(contentsOf: filePath, encoding: encoding)
        show(subtitles: contents)
    }
    
    internal func open(fileFromRemote filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        
        subtitleLabel?.text = ""
        URLSession.shared.dataTask(with: filePath, completionHandler: { (data, response, error) -> Void in
            
            if let httpResponse = response as? HTTPURLResponse {
                let statusCode = httpResponse.statusCode
                
                //Check status code
                if statusCode != 200 {
                    NSLog("Subtitle Error: \(httpResponse.statusCode) - \(error?.localizedDescription ?? "")")
                    return
                }
            }
            // Update UI elements on main thread
            DispatchQueue.main.async(execute: {
                self.subtitleLabel?.text = ""
                
                if let checkData = data as Data? {
                    if let contents = String(data: checkData, encoding: encoding) {
                        self.addSubtitleLabel()
                        self.show(subtitles: contents)
                    }
                }
                
            })
        }).resume()
    }
    
    internal func show(subtitles string: String) {
        // Parse
        parsedPayload = MuviOfflineDRMSubtitles.parseSubRip(string)
        addPeriodicNotification(parsedPayload: parsedPayload!)
    }
    
    internal func showByDictionary(dictionaryContent: NSMutableDictionary) {
        
        // Add Dictionary content direct to Payload
        parsedPayload = dictionaryContent
        addPeriodicNotification(parsedPayload: parsedPayload!)
    }
    
    internal func addPeriodicNotification(parsedPayload: NSDictionary) {
        // Add periodic notifications
        self.avPlayer?.addPeriodicTimeObserver (
            forInterval: CMTimeMake(value: 1, timescale: 60),
            queue: DispatchQueue.main,
            using: { [weak self] (time) -> Void in
                
                
                guard let strongSelf = self else { return }
                guard let label = strongSelf.subtitleLabel else { return }
                
                // Search && show subtitles
                var subtitleText = MuviOfflineDRMSubtitles.searchSubtitles(strongSelf.parsedPayload, time.seconds)
                
                // Making multiline subtitle as per the text
                subtitleText = subtitleText?.replacingOccurrences(of: "<br>", with: "")
                subtitleText = subtitleText?.replacingOccurrences(of: "</br>", with: "\n")
                subtitleText = subtitleText?.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
                
                let subtitleTexts = subtitleText?.components(separatedBy: "\n")
                let finalAttribString = NSMutableAttributedString()
                
                for index in 0 ..< (subtitleTexts?.count ?? 0){
                    let attribString = NSMutableAttributedString(string: subtitleTexts?[index] ?? "")
                    attribString.addAttribute(.backgroundColor, value: UIColor.clear, range: NSRange(location: 0, length: attribString.length))
                    
                    finalAttribString.append(attribString)
                    finalAttribString.append(NSAttributedString(string: "\n"))
                }
                
                label.attributedText = finalAttribString
                // Adjust size
                let baseSize = CGSize(width: label.bounds.width, height: CGFloat.greatestFiniteMagnitude)
                let rect = label.sizeThatFits(baseSize)
                if label.text != nil {
                    strongSelf.subtitleLabelHeightConstraint?.constant = rect.height + 5.0
                } else {
                    strongSelf.subtitleLabelHeightConstraint?.constant = rect.height
                }
                
        })
        
    }
    
    
    fileprivate func addSubtitleLabel() {
        subtitleLabel = SubtitleLabel()
        subtitleLabel?.subtitleFontColor = UIColor(hexString: UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_FCOLOR) ?? "") ?? .white
        
        let opacityString = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_OPACITY) ?? "100"
        let opacity = (Double(opacityString) ?? 100) / 100.0
        
        let backgroundColor = UIColor(hexString: UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_BCOLOR) ?? "") ?? .black
        subtitleLabel?.backgroundColor = backgroundColor.withAlphaComponent(CGFloat(opacity))
        
        let fontSize = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_SIZE) ?? ""
        
        let sizeMapping: [String: CGFloat] = [
            "40": 24, // XXLarge
            "36": 20, // XLarge
            "32": 18, // Large
            "28": 16, // Normal
            "24": 14, // Small
            "22": 12, // XSmall
            "16": 10  // XXSmall
        ]
        
        let subtitleFontSize = sizeMapping[fontSize] ?? 16
        let fontFamily = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_FONT) ?? ""
        
        switch fontFamily {
        case "monospace":
            subtitleLabel?.subtitleFont = UIFont.monospacedSystemFont(
                ofSize: subtitleFontSize,
                weight: .regular
            )

        case "sans-serif", "sansserif":
            subtitleLabel?.subtitleFont =
                UIFont(name: "SansSerif", size: subtitleFontSize)
                ?? UIFont.systemFont(ofSize: subtitleFontSize)

        case "initial": //Default font
            subtitleLabel?.subtitleFont =
                UIFont(name: "Roboto-Regular", size: subtitleFontSize)
                ?? UIFont.systemFont(ofSize: subtitleFontSize)

        default:
            subtitleLabel?.subtitleFont =
            UIFont.systemFont(ofSize: subtitleFontSize)
        }
        
        self.playerView.addSubview(subtitleLabel!)
        
        NSLayoutConstraint.activate([
            subtitleLabel!.centerXAnchor.constraint(equalTo: playerView.centerXAnchor),
            subtitleLabel!.bottomAnchor.constraint(equalTo: playerView.bottomAnchor, constant: -40),
            
            // Maximum width = 90% of player width
            subtitleLabel!.widthAnchor.constraint(lessThanOrEqualTo: playerView.widthAnchor, multiplier: 0.9)
        ])
    }
    
    
    /// To remove subtitle
    func removeSubtitles(){
        self.subtitleLabel?.removeFromSuperview()
    }
    
}

extension RaidenOfflineExpressPlayViewController {
    
    // MARK: - Public properties
    var subtitleLabel: SubtitleLabel? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.SubtitleKey) as? SubtitleLabel }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.SubtitleKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    // MARK: - Private properties
    fileprivate var subtitleLabelHeightConstraint: NSLayoutConstraint? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.SubtitleHeightKey) as? NSLayoutConstraint }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.SubtitleHeightKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    fileprivate var parsedPayload: NSDictionary? {
        get { return objc_getAssociatedObject(self, &AssociatedKeys.PayloadKey) as? NSDictionary }
        set (value) { objc_setAssociatedObject(self, &AssociatedKeys.PayloadKey, value, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
    
    // MARK: - Public methods
    
    
    /// To add subtitle from remote file path
    /// - Parameters:
    ///   - filePath: Remote file path
    ///   - encoding: Encoding type
    func addSubtitles(fileFromRemote filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        self.subtitleLabel?.removeFromSuperview()
        open(fileFromRemote: filePath, encoding: encoding)
        // Create label
        
//        return self
    }
    
    /// To add subtitle from local file path
    /// - Parameters:
    ///   - filePath: Local file path
    ///   - encoding: Encoding type
    func addSubtitles(fileFromLocal filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        self.subtitleLabel?.removeFromSuperview()
        open(fileFromLocal: filePath, encoding: encoding)
        // Create label
        addSubtitleLabel()
        
        //        return self
        
    }
    
    internal func open(fileFromLocal filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        
        let contents = try! String(contentsOf: filePath, encoding: encoding)
        show(subtitles: contents)
    }
    
    internal func open(fileFromRemote filePath: URL, encoding: String.Encoding = String.Encoding.utf8) {
        
        subtitleLabel?.text = ""
        URLSession.shared.dataTask(with: filePath, completionHandler: { (data, response, error) -> Void in
            
            if let httpResponse = response as? HTTPURLResponse {
                let statusCode = httpResponse.statusCode
                
                //Check status code
                if statusCode != 200 {
                    NSLog("Subtitle Error: \(httpResponse.statusCode) - \(error?.localizedDescription ?? "")")
                    return
                }
            }
            // Update UI elements on main thread
            DispatchQueue.main.async(execute: {
                self.subtitleLabel?.text = ""
                
                if let checkData = data as Data? {
                    if let contents = String(data: checkData, encoding: encoding) {
                        self.addSubtitleLabel()
                        self.show(subtitles: contents)
                    }
                }
                
            })
        }).resume()
    }
    
    internal func show(subtitles string: String) {
        // Parse
        parsedPayload = MuviOfflineDRMSubtitles.parseSubRip(string)
        addPeriodicNotification(parsedPayload: parsedPayload!)
    }
    
    internal func showByDictionary(dictionaryContent: NSMutableDictionary) {
        
        // Add Dictionary content direct to Payload
        parsedPayload = dictionaryContent
        addPeriodicNotification(parsedPayload: parsedPayload!)
    }
    
    internal func addPeriodicNotification(parsedPayload: NSDictionary) {
        // Add periodic notifications
        self.avPlayer?.addPeriodicTimeObserver (
            forInterval: CMTimeMake(value: 1, timescale: 60),
            queue: DispatchQueue.main,
            using: { [weak self] (time) -> Void in
                
                
                guard let strongSelf = self else { return }
                guard let label = strongSelf.subtitleLabel else { return }
                
                // Search && show subtitles
                var subtitleText = MuviOfflineDRMSubtitles.searchSubtitles(strongSelf.parsedPayload, time.seconds)
                
                // Making multiline subtitle as per the text
                subtitleText = subtitleText?.replacingOccurrences(of: "<br>", with: "")
                subtitleText = subtitleText?.replacingOccurrences(of: "</br>", with: "\n")
                subtitleText = subtitleText?.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
                
                let subtitleTexts = subtitleText?.components(separatedBy: "\n")
                let finalAttribString = NSMutableAttributedString()
                
                for index in 0 ..< (subtitleTexts?.count ?? 0){
                    let attribString = NSMutableAttributedString(string: subtitleTexts?[index] ?? "")
                    attribString.addAttribute(.backgroundColor, value: UIColor.clear, range: NSRange(location: 0, length: attribString.length))
                    
                    finalAttribString.append(attribString)
                    finalAttribString.append(NSAttributedString(string: "\n"))
                }
                
                label.attributedText = finalAttribString
                // Adjust size
                let baseSize = CGSize(width: label.bounds.width, height: CGFloat.greatestFiniteMagnitude)
                let rect = label.sizeThatFits(baseSize)
                if label.text != nil {
                    strongSelf.subtitleLabelHeightConstraint?.constant = rect.height + 5.0
                } else {
                    strongSelf.subtitleLabelHeightConstraint?.constant = rect.height
                }
                
        })
        
    }
    
    
    fileprivate func addSubtitleLabel() {
        subtitleLabel = SubtitleLabel()
        subtitleLabel?.subtitleFontColor = UIColor(hexString: UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_FCOLOR) ?? "") ?? .white
        
        let opacityString = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_OPACITY) ?? "100"
        let opacity = (Double(opacityString) ?? 100) / 100.0
        
        let backgroundColor = UIColor(hexString: UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_BCOLOR) ?? "") ?? .black
        subtitleLabel?.backgroundColor = backgroundColor.withAlphaComponent(CGFloat(opacity))
        
        let fontSize = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_SIZE) ?? ""
        
        let sizeMapping: [String: CGFloat] = [
            "40": 24, // XXLarge
            "36": 20, // XLarge
            "32": 18, // Large
            "28": 16, // Normal
            "24": 14, // Small
            "22": 12, // XSmall
            "16": 10  // XXSmall
        ]
        
        let subtitleFontSize = sizeMapping[fontSize] ?? 16
        let fontFamily = UserDefaults.standard.string(forKey: UDKey.SUBTITLE_SETTING_FONT) ?? ""
        
        switch fontFamily {
        case "monospace":
            subtitleLabel?.subtitleFont = UIFont.monospacedSystemFont(
                ofSize: subtitleFontSize,
                weight: .regular
            )

        case "sans-serif", "sansserif":
            subtitleLabel?.subtitleFont =
                UIFont(name: "SansSerif", size: subtitleFontSize)
                ?? UIFont.systemFont(ofSize: subtitleFontSize)

        case "initial": //Default font
            subtitleLabel?.subtitleFont =
                UIFont(name: "Roboto-Regular", size: subtitleFontSize)
                ?? UIFont.systemFont(ofSize: subtitleFontSize)

        default:
            subtitleLabel?.subtitleFont =
            UIFont.systemFont(ofSize: subtitleFontSize)
        }
        
        self.playerView.addSubview(subtitleLabel!)
        
        NSLayoutConstraint.activate([
            subtitleLabel!.centerXAnchor.constraint(equalTo: playerView.centerXAnchor),
            subtitleLabel!.bottomAnchor.constraint(equalTo: playerView.bottomAnchor, constant: -40),
            
            // Maximum width = 90% of player width
            subtitleLabel!.widthAnchor.constraint(lessThanOrEqualTo: playerView.widthAnchor, multiplier: 0.9)
        ])
    }
    
    
    /// To remove subtitle
    func removeSubtitles(){
        self.subtitleLabel?.removeFromSuperview()
    }
    
}


class SubtitleLabel: UILabel{
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        self.translatesAutoresizingMaskIntoConstraints = false
        self.textAlignment = .center
        self.numberOfLines = 0
        self.layer.shadowOffset = CGSize(width: 1.0, height: 1.0);
        self.layer.shadowOpacity = 0.9;
        self.layer.shadowRadius = 1.0;
        self.layer.shouldRasterize = true;
        self.layer.rasterizationScale = UIScreen.main.scale
        self.lineBreakMode = .byWordWrapping
    }
    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    /// Set the subtitle shadow color
    public var subtitleShadowColor: UIColor = UIColor.black{
        didSet{
            self.layer.shadowColor = subtitleFontColor.cgColor
        }
    }
    
    /// Set the subtitle font color
    public var subtitleFontColor: UIColor = UIColor.white{
        didSet{
            self.textColor = subtitleFontColor
        }
    }
    
    
    /// Set the subtitle Font
    public var subtitleFont: UIFont = (UIFont.boldSystemFont(ofSize: UI_USER_INTERFACE_IDIOM() == .pad ? 40.0 : 22.0)){
        didSet{
            self.font = subtitleFont
        }
    }
    
    override func drawText(in rect: CGRect) {
        let textRect = self.textRect(forBounds: rect, limitedToNumberOfLines: numberOfLines)
        super.drawText(in: textRect)
    }
    
    override func textRect(forBounds bounds: CGRect,
                           limitedToNumberOfLines numberOfLines: Int) -> CGRect {

        var textRect = super.textRect(forBounds: bounds,
                                      limitedToNumberOfLines: numberOfLines)

        // Remove the extra bottom padding
        textRect.size.height -= 4

        return textRect
    }
}
