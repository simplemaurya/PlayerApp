//
//  MinisStoryBoard.swift
//  Sapphire
//
//  Created by Anshuman Das on 12/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import Foundation

struct MinisStoryBoard{
    
    //MARK: Storyboard Name
    public static let MINIS                                          = "Minis"
    
    //MARK: ViewController Identifier
    public static let MINIS_VIEW_CONTROLLER                          = "MinisViewController"
    public static let MINIS_ADD_INFO_VIEW_CONTROLLER                 = "MinisAddInfoViewController"
    public static let MINIS_UPLOAD_SUCCESS_VIEW_CONTROLLER           = "MinisUploadSuccessViewController"
    public static let MY_UPLOADS_VIEW_CONTROLLER                     = "MyUploadsViewController"
    public static let MINIS_PLAYER_VIEW_CONTROLLER                   = "MinisPlayerViewController"
    public static let MINIS_VIDEO_TRIM_VIEW_CONTROLLER               = "MinisVideoTrimViewController"
    public static let MINI_PLAYER_VIEW_CONTROLLER                    = "MiniPlayViewController"
    
    //MARK: TableViewCell Identifier
    public static let EDIT_MINI_VIDEO_TABLE_VIEW_CELL                = "EditMiniVideoTableViewCell"
    public static let MINIS_INFO_TABLE_VIEW_CELL                     = "MiniInfoTableViewCell"
    public static let MY_UPLOADS_TABLE_VIEW_CELL                     = "MyUploadsTableViewCell"
    public static let MINIS_PLAYER_TABLE_VIEW_CELL                   = "MinisPlayerTableViewCell"
    public static let MINIS_VIDEO_TRIM_TABLE_VIEW_CELL               = "MinisVideoTrimTableViewCell"
    
    //MARK: CustomView Identifier
    public static let MINIS_POP_UP_VIEW                              = "MinisPopUp"
    
    struct VC {
        static let deviceVideoListing = "DeviceVideoListingViewController"
        static let videoCamera = "MinisVideoCameraViewController"
    }
    
    struct Cell {
        static let deviceVideoListing = "DeviceVideoListingCell"
        static let cameraInVideoListing = "CameraInVideoListingCell"
    }
    
}
