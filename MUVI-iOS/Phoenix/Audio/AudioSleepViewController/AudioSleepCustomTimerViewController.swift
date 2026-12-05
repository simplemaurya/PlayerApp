//
//  AudioSleepCustomTimerViewController.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 01/09/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

protocol AudioSleepCustomTimerDelegate: AnyObject {
    func didSelectAudioBitrate(bitrate: Int)
}

class AudioSleepCustomTimerViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource {
    
    
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var timePickerView: UIView!
    @IBOutlet weak var startButton: UIButton!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var headerTitleLabel: UILabel!
    @IBOutlet weak var headerBackButton: UIButton!
    @IBOutlet weak var separaterView: UIView!
    @IBOutlet weak var removeTimerButton: UIButton!
    @IBOutlet weak var innerViewHeight: NSLayoutConstraint!
    
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    weak var delegate: AudioSleepCustomTimerDelegate?
    
    var showTurnOff = false
    var targetName:String = ""
    
    //Down Picker
    var toolBar = UIToolbar()
    var picker  = UIPickerView()
    
    var selectedHour = 0
    var selectedMinute = 0
    
    // Array for hours: 0 to 23 (capped at 23 hr)
    let hours = Array(0...23).map { "\($0) hr" }
    // Array for minutes: 0 to 59 (capped at 59 min)
    let minutes = Array(0...59).map { "\($0) min" }
    
    var closeMiniPlayer :(()->())?
    
    // Audio Bitrate
    var selectedType: Int = 0
    var audioBitrates: [Int] = []   // [131,195,323]
    var selectedBitrate: Int = -1    // 0 = Auto
    
    var scrollView = UIScrollView()
    let stackView = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.initialSetup()
        
        // Sleep Timer
        if selectedType == 1 {
            self.headerTitleLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.STOP_AUDIO_IN), font: .lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
            self.startButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.START), font: .lblNormal().withSize(16) ,textColor: .textColor(), backgroundColor: .buttonColor())
            self.startButton.layer.cornerRadius = 5
            self.startButton.addTarget(self, action: #selector(self.startButtonAction(sender:)), for: .touchUpInside)
            self.removeTimerButton.setButtonDefaultProperty(title: LanguageTranslation.shared.getLangString(key: LanguageKey.STOP_TIMER), font: .lblNormal().withSize(16) ,textColor: .textColor(), backgroundColor: UIColor(hex: "#EB5757", alpha: 1.0))
            self.removeTimerButton.layer.cornerRadius = 5
            self.removeTimerButton.addTarget(self, action: #selector(self.removeButtonAction), for: .touchUpInside)
            
            self.setUpDownPicker()
            self.checkTimerDetails()
        }
        // Audio Quality
        else if selectedType == 2 {
            // 🔥 Set highest bitrate as default
            if selectedBitrate == 0, let maxBitrate = audioBitrates.max() {
                self.selectedBitrate = maxBitrate
            }
            
            self.removeTimerButton.isHidden = true
            self.startButton.isHidden = true
            self.headerTitleLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.AUDIO_QUALITY), font: .lblBold().withSize(14), textColor: .textColor(), textAlignment: .left)
            setupAudioBitrateList()
            
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // Prevent multiple UI builds
        if selectedType == 2 && timePickerView.subviews.isEmpty {
            setupAudioBitrateList()
        }
    }
    
    private func initialSetup(){
        self.view.backgroundColor = UIColor.clear
        self.innerView.backgroundColor = UIColor.appbackgroundColor()
        self.separaterView.backgroundColor = .black
        self.timePickerView.backgroundColor = .clear
        self.headerView.backgroundColor = .clear
        self.headerBackButton.tintColor = .textColor()
        self.headerBackButton.backgroundColor = .clear
        self.headerBackButton.addTarget(self, action: #selector(closedSleeptimerSheet), for: .touchUpInside)
        self.headerBackButton.tintColor = .textColor()
        self.headerBackButton.backgroundColor = .clear
    }
    
    func checkTimerDetails(){
        // Check if the sleep timer is running
        if self.appD.sleepTimer?.isValid == true {
            let remainingTime = self.appD.selectedTotalTime
            // Calculate the selected hour and minute from remaining time
            selectedHour = remainingTime / 3600
            selectedMinute = (remainingTime % 3600) / 60
            
            // Set the picker view to show the current timer values
            picker.selectRow(selectedHour, inComponent: 0, animated: false)
            picker.selectRow(selectedMinute, inComponent: 1, animated: false)
            
            // Disable the picker view
            picker.isUserInteractionEnabled = false
            self.startButton.isHidden = true
            self.removeTimerButton.isHidden = false
        } else {
            // Timer is not running
            self.startButton.isHidden = false
            self.removeTimerButton.isHidden = true
            picker.isUserInteractionEnabled = true
        }
    }
    
    @objc func closedSleeptimerSheet(){
        self.dismiss(animated: true)
    }
    
    //MARK: - Start Button Action
    @objc func startButtonAction(sender: UIButton){
        //Time in seconds
        let totalSeconds = (selectedHour * 3600) + (selectedMinute * 60)

        print("Selected Time: \(selectedHour) hr \(selectedMinute) min")
        self.appD.sleepTimerTime = totalSeconds
        self.appD.selectedTotalTime = totalSeconds
        UserDefaults.standard.set(true, forKey: "SleepTimerActive")
        self.appD.sleepTimer?.invalidate()
        
        // Start the sleep timer
        self.appD.sleepTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.closeAudioPlayer), userInfo: nil, repeats: true)
        
        self.dismiss(animated: true, completion: nil)
    }
    
    //MARK: - Remove Timer Option
    @objc func removeButtonAction(sender: UIButton) {
        // Invalidate and stop the sleep timer
        self.appD.sleepTimer?.invalidate()
        self.appD.sleepTimer = nil
        self.appD.sleepTimerTime = 0
        self.appD.selectedTotalTime = 0
        // Reset picker to default values
        picker.selectRow(0, inComponent: 0, animated: true)
        picker.selectRow(0, inComponent: 1, animated: true)
        
        // Re-enable the picker view
        picker.isUserInteractionEnabled = true
        
        // Show Start button and hide Remove button
        startButton.isHidden = false
        removeTimerButton.isHidden = true
        UserDefaults.standard.set(false, forKey: "SleepTimerActive")
    }
    
    //MARK: - Setup DownPicker
    func setUpDownPicker(){
        picker = UIPickerView()
        picker.delegate = self
        picker.dataSource = self
        picker.backgroundColor = UIColor.placeHolderColor()
        picker.setValue(UIColor.textColor(), forKey: "textColor")
        picker.translatesAutoresizingMaskIntoConstraints = false
        
        timePickerView.addSubview(picker)
        
        NSLayoutConstraint.activate([
            picker.leadingAnchor.constraint(equalTo: timePickerView.leadingAnchor),
            picker.trailingAnchor.constraint(equalTo: timePickerView.trailingAnchor),
            picker.topAnchor.constraint(equalTo: timePickerView.topAnchor),
            picker.bottomAnchor.constraint(equalTo: timePickerView.bottomAnchor)
        ])
    }
    
    @objc func onDoneButtonTapped() {
        toolBar.removeFromSuperview()
        picker.removeFromSuperview()
    }
    
    //MARK: - UIPickerView DataSource and Delegate Methods
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 2
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if component == 0 {
            return hours.count
        } else {
            return minutes.count
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if component == 0 {
            return hours[row]
        } else {
            return minutes[row]
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if component == 0 {
            selectedHour = row
        } else {
            selectedMinute = row
        }
    }
    
    @objc func closeAudioPlayer (){
        if self.appD.sleepTimerTime == 0 && self.appD.sleepTimer?.isValid ?? false == true {
            self.appD.isAudioPlaying = false
            self.appD.currentAudioPlayingId = ""
            self.appD.sleepTimer?.invalidate()
            self.closeMiniPlayer?()
        }
        else{
            self.appD.sleepTimerTime -= 1
            print ("Sleep Timer Time Left :- \(self.appD.sleepTimerTime)")
        }
    }
}

extension AudioSleepCustomTimerViewController {
    
    func setupAudioBitrateList() {
        // 🔹 ScrollView
        //let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        
        self.timePickerView.addSubview(scrollView)
        
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: timePickerView.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: timePickerView.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: timePickerView.topAnchor),
            //scrollView.bottomAnchor.constraint(equalTo: timePickerView.bottomAnchor)
            scrollView.bottomAnchor.constraint(lessThanOrEqualTo: timePickerView.bottomAnchor)
        ])
        
        // 🔹 StackView inside ScrollView
        stackView.axis = .vertical
        stackView.spacing = 8//16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        scrollView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: self.headerTitleLabel.leadingAnchor),
            //stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            stackView.trailingAnchor.constraint(equalTo: self.timePickerView.trailingAnchor, constant: -5),
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 4),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            
            // 🔥 IMPORTANT: width equal to scrollView
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])
        
        // 🔹 Bitrates
        for bitrate in audioBitrates {
            let title = "\(bitrate) kbps"
            stackView.addArrangedSubview(createBitrateButton(title: title, bitrate: bitrate))
        }
        
        adjustSheetHeight()
        scrollView.layoutIfNeeded()
        scrollView.contentSize = stackView.systemLayoutSizeFitting(
            UIView.layoutFittingCompressedSize
        )
    }
    
    func createBitrateButton(title: String, bitrate: Int) -> UIView {
        let container = UIView()
        
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.textColor(), for: .normal)
        button.contentHorizontalAlignment = .left
        button.tag = bitrate
        button.addTarget(self, action: #selector(bitrateSelected(_:)), for: .touchUpInside)
        
        let checkmark = UIImageView(image: UIImage(systemName: "checkmark"))
        checkmark.tintColor = .buttonColor()
        checkmark.isHidden = (bitrate != selectedBitrate)
        
        container.addSubview(button)
        container.addSubview(checkmark)
        
        button.translatesAutoresizingMaskIntoConstraints = false
        checkmark.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            button.trailingAnchor.constraint(equalTo: checkmark.leadingAnchor, constant: -8),
            button.topAnchor.constraint(equalTo: container.topAnchor),
            button.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            button.heightAnchor.constraint(equalToConstant: 36),
            
            checkmark.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            checkmark.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            
            // 🔥 Add these
            checkmark.widthAnchor.constraint(equalToConstant: 18),
            checkmark.heightAnchor.constraint(equalToConstant: 18)
        ])
        
        return container
    }
    
    @objc func bitrateSelected(_ sender: UIButton) {
        //        let bitrate = sender.tag
        //        selectedBitrate = bitrate
        //
        //        if bitrate == 0 {
        //            // Auto
        //            AudioPlayerManager.shared.player?.currentItem?.preferredPeakBitRate = 0
        //        } else {
        //            let bps = Double(bitrate * 1000)
        //            AudioPlayerManager.shared.player?.currentItem?.preferredPeakBitRate = bps
        //        }
        //
        //        // Refresh stream selection
        //        if let player = AudioPlayerManager.shared.player {
        //            let currentTime = player.currentTime()
        //            player.seek(to: currentTime, toleranceBefore: .zero, toleranceAfter: .zero)
        //        }
        //
        //        AudioPlayerManager.shared.play()
        //
        //        self.delegate?.didSelectAudioBitrate(bitrate: bitrate)
        //
        //        // 🔥 Close sheet immediately
        //        self.dismiss(animated: true)
        
        let bitrate = sender.tag
        selectedBitrate = bitrate
        
        guard let player = AudioPlayerManager.shared.player,
              let currentItem = player.currentItem else {
            return
        }
        
        // Apply bitrate
        if bitrate == 0 {
            currentItem.preferredPeakBitRate = 0
        } else {
            currentItem.preferredPeakBitRate = Double(bitrate * 1000)
        }
        
        // Force AVPlayer to refresh stream selection
        currentItem.preferredForwardBufferDuration = 0
        
        let currentTime = player.currentTime()
        
        player.pause()
        
        player.seek(to: currentTime,
                    toleranceBefore: .zero,
                    toleranceAfter: .zero) { _ in
            
            player.play()
        }
        
        self.delegate?.didSelectAudioBitrate(bitrate: bitrate)
        
        self.dismiss(animated: true)
    }
    
//    func adjustSheetHeight() {
//
//        let rowHeight: CGFloat = 44
//        let stackSpacing: CGFloat = 8
//        let verticalPadding: CGFloat = 16
//
//        let maxVisibleRows = 3
//        let visibleRows = min(audioBitrates.count, maxVisibleRows)
//
//        let bitrateHeight =
//            (CGFloat(visibleRows) * rowHeight) +
//            (CGFloat(max(visibleRows - 1, 0)) * stackSpacing) +
//            verticalPadding
//
//        let headerHeight =
//            headerView.frame.height +
//            separaterView.frame.height +
//            20
//
//        innerViewHeight.constant =
//            headerHeight + bitrateHeight
//
//        scrollView.isScrollEnabled =
//            audioBitrates.count > maxVisibleRows
//
//        self.view.layoutIfNeeded()
//    }
    
    func adjustSheetHeight() {

        let rowHeight: CGFloat = 36
        let stackSpacing: CGFloat = 8
        let topPadding: CGFloat = 4
        let bottomPadding: CGFloat = 20

        let maxVisibleRows = 3
        let visibleRows = min(audioBitrates.count, maxVisibleRows)

        let bitrateHeight =
            (CGFloat(visibleRows) * rowHeight) +
            (CGFloat(max(visibleRows - 1, 0)) * stackSpacing) +
            topPadding +
            bottomPadding

        let headerHeight =
            headerView.frame.height +
            separaterView.frame.height +
            20

        innerViewHeight.constant =
            headerHeight + bitrateHeight

        scrollView.isScrollEnabled =
            audioBitrates.count > maxVisibleRows

        self.view.layoutIfNeeded()

        scrollView.layoutIfNeeded()

        scrollView.contentSize = stackView.systemLayoutSizeFitting(
            UIView.layoutFittingCompressedSize
        )
    }
    
}

