//
//  AudioPlayerManager+URL.swift
//  AudioPlayerManager
//
//  Created by Hans Seiffert on 02.08.16.
//  Copyright © 2016 Hans Seiffert. All rights reserved.
//

import MediaPlayer
import Muvi6APISDK

extension AudioPlayerManager {

	// MARK: - Play

	public func play(urlString string: String) {
        self.play(url: URL(string: string))
	}

    public func playForChillingAmbience(urlString string: String) {
        self.play(url: URL(string: string))
        self.addTimeObserver()
    }
    
    public func addTimeObserver() {
        // Ensure player is available
        guard let player = player else { return }

        // Remove any existing time observer
        if let timeObserverToken = timeObserverToken {
            player.removeTimeObserver(timeObserverToken)
            self.timeObserverToken = nil
        }

        // Add a periodic time observer to the player
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 1, preferredTimescale: CMTimeScale(NSEC_PER_SEC)), queue: .main) { [weak self] time in
            self?.checkRemainingTime()
        }
    }

    public func checkRemainingTime() {
        guard let player = player, let currentItem = player.currentItem else { return }
        
        // Get the total duration of the track
        let duration = currentItem.duration.seconds
        // Get the current playback time
        let currentTime = player.currentTime().seconds

        // Ensure duration and currentTime are valid
        guard duration.isFinite, currentTime.isFinite else { return }

        // Check if 10 seconds or less remain
        if duration - currentTime <= 5 {
            
            // Repeat the track
            repeatTrack()
        }
    }
    
    public func repeatTrack() {
        player?.seek(to: .zero) // Move to the beginning of the track
        player?.play() // Start playback again
    }
    
    
	public func play(urlStrings strings: [String], at startIndex: Int) {
		self.play(urls: AudioURLTrack.convertToURLs(strings), at: startIndex)
	}

	public func play(url urlToPlay: URL?) {
		if let track = AudioURLTrack(url: urlToPlay) {
			self.play(track)
		}
	}

	public func play(urls urlsToPlay: [URL?], at startIndex: Int) {
		// Play the first track directly and add the other tracks to the queue in the background
		if let firstPlayableItem = AudioURLTrack.firstPlayableItem(urlsToPlay, at: startIndex) {
			// Play the first track directly
			self.play(firstPlayableItem.track)
			// Split the tracks into an array which contain the ones which have to be prepended and appended to queue
			var urlsToPrepend = Array(urlsToPlay)
			if (firstPlayableItem.index > 0) {
				// If the index of the first playable URL is greater than 0 there are URL to prepend
				urlsToPrepend.removeSubrange(firstPlayableItem.index..<urlsToPrepend.count)
			}
			var urlsToAppend = Array(urlsToPlay)
			urlsToAppend.removeSubrange(0..<(firstPlayableItem.index + 1))
			// Append the remaining URL to the queue in the background
			// As the creation of the tracks takes some time, we avoid a blocked UI
			self.addToQueueInBackground(prepend: urlsToPrepend, append: urlsToAppend, to: self.queueGeneration)
		}
	}

	fileprivate func addToQueueInBackground(prepend urlsToPrepend: [URL?], append urlsToAppend: [URL?], to queueGeneration: Int) {
		DispatchQueue.global().async {
			let itemsToPrepend = AudioURLTrack.makeTracks(of: urlsToPrepend, withStartIndex: 0)
			let itemsToAppend = AudioURLTrack.makeTracks(of: urlsToAppend, withStartIndex: 0)
			DispatchQueue.main.async {
				self.prepend(itemsToPrepend.tracks, toQueue: queueGeneration)
				self.append(itemsToAppend.tracks, toQueue: queueGeneration)
			}
		}
	}

	// MARK: - Helper

	public func isPlaying(urlString string: String) -> Bool {
		return self.isPlaying(url: URL(string: string))
	}

	public func isPlaying(url urlToCheck: URL?) -> Bool {
		return (self.isPlaying() == true && self.currentTrack?.identifier() == urlToCheck?.absoluteString)
	}
}

// MARK: - DRM AOD Playback
extension AudioPlayerManager {
    
    // Apple FairPlay
    public func appleFairPlay(urlString: String, licenseUrl: String?) {
        guard let licenseUrl = licenseUrl?.trimmingCharacters(in: .whitespacesAndNewlines), !licenseUrl.isEmpty else {
            /// Normal playback
            self.play(urlString: urlString)
            return
        }

        /// FairPlay playback
        AppleFairPlayAudioDRM.shared.play(audioURL: urlString,
                                     licenseURL: licenseUrl,
                                     manager: self)
    }

    // PallyCon FairPlay - PallyCon license token (sent as `pallycon-customdata-v2`).
    public func pallyconFairPlay(urlString: String, licenseUrl: String?, drmToken: String? = nil) {
        let license = licenseUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !license.isEmpty else {
            /// normal playback
            self.play(urlString: urlString)
            return
        }

        PallyConFairPlayDRM.shared.play(audioURL: urlString,
                                        licenseURL: license,
                                        drmToken: drmToken,
                                        manager: self)
    }
    
    func updateCurrentTrackForDRM(urlString: String) {
        guard let url = URL(string: urlString),
              let track = AudioURLTrack(url: url) else {
            return
        }
        
        // Update the manager's internal queue/currentTrack.
        // Do not call restartCurrentTrack() because this is DRM playback.
        self.replace(with: track)
    }
}
