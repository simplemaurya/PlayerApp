//
//  SpeechViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 12/18/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import UIKit
import Speech

class SpeechViewController: UIViewController, SFSpeechRecognizerDelegate {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var microphoneButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale.init(identifier: "en-IN"))!
    
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        microphoneButton.isEnabled = false
        
        speechRecognizer.delegate = self
        
        
        
        SFSpeechRecognizer.requestAuthorization { (authStatus) in
            
            var isButtonEnabled = false
            
            switch authStatus {
            case .authorized:
                isButtonEnabled = true
                
            case .denied:
                isButtonEnabled = false
                print("User denied access to speech recognition")
                
            case .restricted:
                isButtonEnabled = false
                print("Speech recognition restricted on this device")
                
            case .notDetermined:
                isButtonEnabled = false
                print("Speech recognition not yet authorized")
            @unknown default:
                fatalError()
            }
            
            OperationQueue.main.addOperation() {
              //  self.microphoneButton.isEnabled = isButtonEnabled
                
                if isButtonEnabled{
                    self.startRecording()
                }
            }
        }
        self.view.backgroundColor = .appbackgroundColor()
        self.textView.backgroundColor = .appbackgroundColor()
        self.textView.textColor = .textColor()
        self.headingLabel.textColor = .textColor()
//        self.cancelButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
//        self.cancelButton.tintColor = UIColor.textColor().withAlphaComponent(0.60)
//        self.cancelButton.addTarget(self, action: #selector(self.dissmiss(_:)), for: .touchUpInside)
    }
    @objc func dissmiss(_ sender: Any)
    {
        DispatchQueue.main.async(execute: { () -> Void in
            
//            if let c = self.objectC.task{
//                if self.objectC.task.state == .completed || self.objectC.task.state == .running
//                {
//                    print("Satys its running")
//                    self.objectC.task.cancel()
//                }
//            }
            self.dismiss(animated: false, completion: nil)
            
        })
        
    }
    @IBAction func microphoneTapped(_ sender: AnyObject) {
        if audioEngine.isRunning {
            audioEngine.stop()
            recognitionRequest?.endAudio()
            microphoneButton.isEnabled = false
            microphoneButton.setTitle("Start Recording", for: .normal)
        } else {
            startRecording()
            microphoneButton.setTitle("Stop Recording", for: .normal)
        }
    }
    
    func startRecording() {
        
        if recognitionTask != nil {  //1
            recognitionTask?.cancel()
            recognitionTask = nil
        }
        
        let audioSession = AVAudioSession.sharedInstance()  //2
        
        var timer =  Timer()//Timer.scheduledTimer(timeInterval: 2, target: self, selector: #selector(self.dismiss), userInfo: nil, repeats: false)
        
        do {
            
            try audioSession.setCategory(.record, mode: .measurement, options: .defaultToSpeaker)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("audioSession properties weren't set because of an error.")
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()  //3
        
        let inputNode = audioEngine.inputNode
        
        guard let recognitionRequest = recognitionRequest else {
            fatalError("Unable to create an SFSpeechAudioBufferRecognitionRequest object")
        } //5
        
        recognitionRequest.shouldReportPartialResults = true  //6
        
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest, resultHandler: { (result, error) in  //7
            
            var isFinal = false  //8
            
//            timer.invalidate()
//            timer =  Timer.scheduledTimer(timeInterval: 3, target: self, selector: #selector(self.dismiss), userInfo: nil, repeats: false)
            
            
            if result != nil {
                
                self.textView.text = result?.bestTranscription.formattedString  //9
                isFinal = (result?.isFinal)!
                
                timer.invalidate()
                timer =  Timer.scheduledTimer(timeInterval: 3, target: self, selector: #selector(self.dismiss), userInfo: nil, repeats: false)
            }
            
            if error != nil || isFinal {  //10
                self.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                
                self.recognitionRequest = nil
                self.recognitionTask = nil
                
                self.microphoneButton.isEnabled = true
                
                
                
            }
        })
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)  //11
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { (buffer, when) in
            self.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()  //12
        
        do {
            try audioEngine.start()
        } catch {
            print("audioEngine couldn't start because of an error.")
        }
        
        textView.text = ""
        
    }
    
    @IBAction func backBtn(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @objc func dismiss(_ timer:Timer){
        
        if self.textView.text == ""{
            
        }
        else{
            timer.invalidate()
            let imageDataDict:[String: String] = ["data": self.textView.text]
            
            let notificationName = Notification.Name("VoiceSearch")
            self.dismiss(animated: true, completion:{ NotificationCenter.default.post(name: notificationName, object: nil,userInfo: imageDataDict)})
        }
        
        
    }
    
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        if available {
            microphoneButton.isEnabled = true
        } else {
            microphoneButton.isEnabled = false
        }
    }
}
