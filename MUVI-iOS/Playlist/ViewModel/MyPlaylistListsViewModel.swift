//
//  MyPlaylistListsViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

public class MyPlaylistListsViewModel {
    
    //App Delegate
    var appD = UIApplication.shared.delegate as! AppDelegate
    
    //Pagination
    var page = 1
    let perPage = (UIDevice.current.userInterfaceIdiom == .pad) ? 30 : 18
    var contentsTotalCount = 0
    var playlistContentPage: Int = 1
    var playlistContentPerPage: Int = 15
    
    var videoPlaylistTotalCount: Int = 0
    var audioPlaylistTotalCount: Int = 0
    
    var playlistsResponseData: UserPlaylistListsOutputData?
    var allPlaylists: [PlaylistItem] = [PlaylistItem]()
    var audioPlaylistLists: [PlaylistItem] = [PlaylistItem]()
    var videoPlaylistLists: [PlaylistItem] = [PlaylistItem]()
    var playlistItems: [String] = [String]()
    
    
    var noInternetView: ((Bool) -> ())?
    var noInternet : ((Bool)-> ())?
    var showToastWithMessage: ((String,Bool) -> ())?
    var reloadTableview: ((Bool) -> ())?
    var showToastMessage: ((String)->())?
    var showAlert: ((UIAlertController) -> ())?
    var showProgressIndicator : ((Bool)-> ())?
    var createPlaylistSuccess: ((Bool) -> ())?
    var shakeView: ((TextFields) -> ())?
    var makeToast: ((String) -> ())?
    var deletePlaylist: ((Bool) -> ())?
    var deletePlaylistScuccess: ((Bool) -> ())?
    var playlistUpdatedSuccess: ((Bool) -> ())?
    var playlistMappedSuccess: ((Bool) -> ())?
    var finishInfiniteScroll: ((Bool) -> ())?
   
    
    /*
     account_type :    Integer
     Fetch playlist based on account type.Allowed values 1 means Admin Playlist , 2 Means Enduser playlist and 0 means both.
     */
    
    //To Get all the Audio Playlists
    func getAudioAllPlaylistLists(){
        if Reachability.isConnectedToNetwork() == true {
            
            if self.audioPlaylistTotalCount > 0 {
                if (self.page > Int(ceil((Double(self.audioPlaylistTotalCount)/Double(self.perPage))))) {
                    self.finishInfiniteScroll?(true)
                    return
                }
            }
            
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            if Reachability.isConnectedToNetwork() == true {
                self.noInternetView?(true)
                self.showProgressIndicator?(true)
                ApiGateway.shared.getPlaylistLists(accountType: 2, playlistContentPerPage: self.playlistContentPerPage, playlistContentPage: self.playlistContentPage, perPage: self.perPage, page: page, contentAssetType: "2") { (output, error) in
                    self.showProgressIndicator?(false)
                    if self.page == 1 {
                        self.audioPlaylistLists.removeAll()
                        self.page = 1
                    }
                    if let output = output {
                        self.audioPlaylistTotalCount = output.data?.playlist?.pageInfo?.totalCount ?? 0
                        
                        if self.audioPlaylistTotalCount > 0 {
                            self.page += 1
                            if let playlistData = output.data?.playlist?.playlist {
                                self.audioPlaylistLists.append(contentsOf: playlistData)
                            }
                        }
                        self.finishInfiniteScroll?(true)
                        self.reloadTableview?(true)
                    } else {
                        self.finishInfiniteScroll?(true)
                        self.reloadTableview?(true)
                    }
                }
            }
        } else {
            self.noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    //To Get all the Video Playlists
    func getVideoPlaylistLists(){
        if Reachability.isConnectedToNetwork() == true {
            
            if self.videoPlaylistTotalCount > 0 {
                if (self.page > Int(ceil((Double(self.videoPlaylistTotalCount)/Double(self.perPage))))) {
                    self.finishInfiniteScroll?(true)
                    return
                }
            }
            
            self.noInternetView?(true)
            self.showProgressIndicator?(true)
            ApiGateway.shared.getPlaylistLists(accountType: 2, playlistContentPerPage: self.playlistContentPerPage, playlistContentPage: self.playlistContentPage, perPage: self.perPage, page: page, contentAssetType: "1") { (output, error) in
                self.showProgressIndicator?(false)
                if self.page == 1 {
                    self.videoPlaylistLists.removeAll()
                }
                if let output = output {
                    self.videoPlaylistTotalCount = output.data?.playlist?.pageInfo?.totalCount ?? 0
                   
                    
                    if self.videoPlaylistTotalCount > 0 {
                        self.page += 1
                    }
                    
                    if let playlistData = output.data?.playlist?.playlist {
                        self.videoPlaylistLists.append(contentsOf: playlistData)
                    }
                    self.finishInfiniteScroll?(true)
                    self.reloadTableview?(true)
                } else {
                    self.finishInfiniteScroll?(true)
                    self.reloadTableview?(true)
                }
            }
        } else {
            self.noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    //Check Validation
    func createPlaylist(playlistName: String, playlistType: Int, playlistItems: [String]){
        // Check if the playlist name is empty or contains only spaces
        if playlistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            makeToast?((LanguageTranslation.shared.getLangString(key: LanguageKey.PLAYLIST_NAME_CANNOT_EMPTY)))
            return
        }
        
        // Check for maximum length of 20 characters
        if playlistName.count > 20 {
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAYLIST_NAME_VALIDATION))
            return
        }
        
        //For Emoji and Invalid 
        if playlistName.containsEmoji {
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAYLIST_NAME_INVALID_CHARACTERS))
            return
        }
        
        //Playlist Type
        if playlistType == 0 {
            makeToast?((LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_TYPE)))
            return
        }
        
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            ApiGateway.shared.createUserPlaylist(playlistName: playlistName, playlistType: playlistType, accountType: "2", playlistItems: playlistItems) { (output, error) in
                self.showProgressIndicator?(false)
                if let output = output {
                    print("Playlist Added::: \(output)")
                    self.createPlaylistSuccess?(true)
                    self.makeToast?(output.message ?? "")
                } else {
                    print("Playlist Error::: \(error)")
                    self.makeToast?(error?.localizedDescription ?? "")
                }
            }
        } else {
            self.noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    //Delete User Playlist
    func deleteUserPlaylist(playlistUuid: String){
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            
            ApiGateway.shared.deleteEndUserPlaylist(playlistUuid: playlistUuid){ (output, error) in
                self.showProgressIndicator?(false)
                if let output = output {
                    self.makeToast?(output.message ?? "")
                    self.deletePlaylistScuccess?(true)
                } else {
                    print("Playlist Error::: \(error)")
                    self.makeToast?(error?.localizedDescription ?? "")
                }
            }
        } else {
            self.noInternetView?(false)
            self.noInternet?(true)
        }
    }
    
    //Edit Playlist
    func editUserPlaylist(playlistUuid: String, playlistName: String, playlistType: Int){
        // Check if the playlist name is empty or contains only spaces
        if playlistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            makeToast?((LanguageTranslation.shared.getLangString(key: LanguageKey.PLAYLIST_NAME_CANNOT_EMPTY)))
            return
        }
        
        // Check for maximum length of 20 characters
        if playlistName.count > 20 {
            makeToast?(LanguageTranslation.shared.getLangString(key: LanguageKey.PLAYLIST_NAME_VALIDATION))
            return
        }
        
        //Playlist Type
        if playlistType == 0 {
            makeToast?((LanguageTranslation.shared.getLangString(key: LanguageKey.SELECT_TYPE)))
            return
        }
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            ApiGateway.shared.editEndUserPlaylist(playlistUuid: playlistUuid, playlistName: playlistName, playlistType: playlistType, accountType: "2"){ (output, error) in
                self.showProgressIndicator?(false)
                if let output = output {
                    self.makeToast?(output.message ?? "")
                    self.playlistUpdatedSuccess?(true)
                } else {
                    print("Playlist Error::: \(error)")
                    self.makeToast?(error?.localizedDescription ?? "")
                }
            }
        }
    }
    
    
    func mappedPlaylistContent(playlistUuid: String, contentUuid: String){
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            ApiGateway.shared.mappedPlaylistContent(playlistUuid: playlistUuid, contentUuid: contentUuid) { (output, error) in
                self.showProgressIndicator?(false)
                if let output = output {
                    self.makeToast?(output.message ?? "")
                    self.reloadTableview?(true)
                } else {
                    self.makeToast?(error?.localizedDescription ?? "")
                }
            }
        } else {
            self.showProgressIndicator?(false)
        }
    }
    
    func removedPlaylistContent(playlistUuid: String, playlistItems: [String]){
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            ApiGateway.shared.removedPlaylistContent(playlistUuid: playlistUuid, contentItems: playlistItems) { (output, error) in
                self.showProgressIndicator?(false)
                if let output = output {
                    self.makeToast?(output.message ?? "")
                    self.reloadTableview?(true)
                } else {
                    self.makeToast?(error?.localizedDescription ?? "")
                }
            }
        }
    }
    
    func mappedMultiplePlaylists(playlistArray: [String], contentUuid: String) {
        if Reachability.isConnectedToNetwork() == true {
            self.showProgressIndicator?(true)
            let playlistArrayUuid = playlistArray.joined(separator: ",")
            ApiGateway.shared.mappedMultiplePlaylistsContent(contentUuid: contentUuid, playlistUuid: playlistArrayUuid) { (output, error) in
                self.showProgressIndicator?(false)
                if let output = output {
                    self.makeToast?(output.message ?? "")
                    self.reloadTableview?(true)
                    self.playlistMappedSuccess?(true)
                } else {
                    self.makeToast?(error?.localizedDescription ?? "")
                }
            }
        }
    }
}


extension String {
    // Function to check if the string contains emoji
    var containsEmoji: Bool {
        for scalar in unicodeScalars {
            switch scalar.value {
            case 0x1F600...0x1F64F, // Emoticons
                0x1F300...0x1F5FF, // Miscellaneous Symbols and Pictographs
                0x1F680...0x1F6FF, // Transport and Map Symbols
                0x1F700...0x1F77F, // Alchemical Symbols
                0x1F780...0x1F7FF, // Geometric Shapes Extended
                0x1F800...0x1F8FF, // Supplemental Arrows-C
                0x1F900...0x1F9FF, // Supplemental Symbols and Pictographs
                0x1FA00...0x1FA6F, // Chess Symbols
                0x1FA70...0x1FAFF, // Symbols and Pictographs Extended-A
                0x2600...0x26FF,   // Miscellaneous Symbols
                0x2700...0x27BF,   // Dingbats
                0xFE00...0xFE0F,   // Variation Selectors
                0x1F900...0x1F9FF, // Supplemental Symbols and Pictographs
                0x1F1E6...0x1F1FF: // Flags
                return true
            default:
                continue
            }
        }
        return false
    }
}
