//
//  MP3BitrateFetcher.swift
//  MUVI-iOS
//
//  Created by Anshuman Das on 14/05/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import Foundation

//MARK: - MP3BitrateFetcher
class MP3BitrateFetcher: NSObject, URLSessionDataDelegate {
    
    private var receivedData = Data()
    private var completion: ((Int?) -> Void)?
    
    func getMP3Bitrate(from urlString: String, completion: @escaping (Int?) -> Void) {
        self.completion = completion
        
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        let session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        let task = session.dataTask(with: url)
        task.resume()
    }
    
    // STREAMING CALLBACK
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        receivedData.append(data)
        
        let bytes = [UInt8](receivedData)
        
        let table = [
            0, 32, 40, 48, 56, 64, 80, 96,
            112, 128, 160, 192, 224, 256, 320, 0
        ]
        
        for i in 0..<(bytes.count - 4) {
            if bytes[i] == 0xFF,
               (bytes[i + 1] & 0xE0) == 0xE0 {
                
                let bitrateIndex = Int((bytes[i + 2] >> 4) & 0x0F)
                let bitrate = table[bitrateIndex]
                
                if bitrate > 0 {
                    DispatchQueue.main.async {
                        self.completion?(bitrate)
                    }
                    
                    dataTask.cancel()
                    session.invalidateAndCancel()
                    
                    return
                }
            }
        }
    }
}
