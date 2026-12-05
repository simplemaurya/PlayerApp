//
//  ScreenRecordingMonitor.swift
//  Sapphire
//
//  Created by Soubhagya on 07/08/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation

public class ScreenRecordingMonitor {
    static let shared = ScreenRecordingMonitor()
    
    private var screenRecordingVC: ScreenRecordingViewController?
   
    private init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        NotificationCenter.default.addObserver(self, selector: #selector(screenRecordingStatusChanged), name: UIScreen.capturedDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        self.checkScreenRecordingStatus()
    }
    
    @objc private func appDidBecomeActive() {
        self.checkScreenRecordingStatus()
    }
    
    @objc private func screenRecordingStatusChanged() {
        self.checkScreenRecordingStatus()
    }
    
    private func checkScreenRecordingStatus() {
        if UIScreen.main.isCaptured {
            // Screen is being recorded
            if self.screenRecordingVC == nil {
                self.showScreenRecordingVC()
            }
        } else {
            // Screen is not being recorded
            if let vc = self.screenRecordingVC {
                vc.dismiss(animated: true, completion: {
                    self.screenRecordingVC = nil
                })
            }
        }
    }
    
    private func showScreenRecordingVC() {
        DispatchQueue.main.async {
            if let topVC = UIApplication.shared.keyWindow?.rootViewController?.topMostViewController() {
                let screenRecordingVC = ScreenRecordingViewController()
                let navC = UINavigationController(rootViewController: screenRecordingVC)
                navC.modalPresentationStyle = .fullScreen
                
                topVC.present(navC, animated: true, completion: nil)
                self.screenRecordingVC = screenRecordingVC
            }
        }
    }
   
    func terminateApp() {
        // Screen is not being recorded
        if let vc = self.screenRecordingVC {
            vc.dismiss(animated: true, completion: {
                self.screenRecordingVC = nil
                self.checkScreenRecordingStatus()
            })
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: UIScreen.capturedDidChangeNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIApplication.didBecomeActiveNotification, object: nil)
    }
}

extension UIViewController {
    func topMostViewController() -> UIViewController {
        if let presentedVC = self.presentedViewController {
            return presentedVC.topMostViewController()
        }
        
        if let navVC = self as? UINavigationController, let visibleVC = navVC.visibleViewController {
            return visibleVC.topMostViewController()
        }
        
        if let tabVC = self as? UITabBarController, let selectedVC = tabVC.selectedViewController {
            return selectedVC.topMostViewController()
        }
        
        return self
    }
}
