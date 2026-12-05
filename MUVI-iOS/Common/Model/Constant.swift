//
//  Constant.swift
//  MUVI-iOS
//
//  Created by DurgaMacBook on 19/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation

let defaults = UserDefaults.standard

struct Constant {
        static var No_INTERNET_MSG = defaults.string(forKey: "no_internet_connection") ?? "No Internet Connection."
        static var ALERT_TITLE_DEFAULT = defaults.string(forKey: "alert") ?? "Alert"
        static var DOWNLOAD_ALERT_TITLE_DEFAULT = defaults.string(forKey: "download_alert") ?? "Alert!"
        static var BUTTON_OK = defaults.string(forKey: "btn_ok") ?? "Ok"
        static var NO_CONTENT = defaults.string(forKey: "no_content") ?? "No Content to display."
        static var OOPS_SOMETHING_WRONG = defaults.string(forKey: "oops_something_went_wrong_try_later") ?? "Oops something went wrong.Please try again later."
        static var ERROR_DATA_FETCHING = defaults.string(forKey: "error_data_fetching") ?? "Error in data fetching. Please try again."
        
        static var YES = defaults.string(forKey: "yes") ?? "Yes"
        static var NO = defaults.string(forKey: "no") ?? "NO"
        static var SUCCESS = defaults.string(forKey: "success") ?? "Success"
        static var UPLOAD_VIDEOWARNING = defaults.string(forKey: "upload_video_warning") ?? "Broadcast Content created successfully. Do you want to upload video ?"
    
}

struct PlayoutConstant{
    static var Channel_Source = "Channel Source"
    static var Is_Running = "is_running"
    static var Server_State = "server_state"
    static var Playout = "Playout"
    static var External = "External"
    static var EventEndTime = "event_estimated_end_time_in_utc"
    static var EventStartTime = "event_estimated_start_time_in_utc"
    static var MeetingIntermediateTime = "meeting_live_intermediate_state"
    static var IsRemindMeEnabled = "is_remind_me_enabled"
    static var Json = "JSON"
    static var addToEPG = "Add_to_EPG_flag"
    static var meetingUuid = "meeting_uuid"
    static var RemindMeMinutesTime = "remind_me_minutes_time"
}
//MARK: - Language Translation - For Phoenix
//struct Constant {
//    static var No_INTERNET_MSG = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_INTERNET_CONNECTION)
//    static var ALERT_TITLE_DEFAULT = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
//    static var DOWNLOAD_ALERT_TITLE_DEFAULT = LanguageTranslation.shared.getLangString(key: LanguageKey.ALERT)
//    static var BUTTON_OK = LanguageTranslation.shared.getLangString(key: LanguageKey.OK)
//    static var NO_CONTENT = LanguageTranslation.shared.getLangString(key: LanguageKey.NO_CONTENT_TO_DISPLAY)
//    static var OOPS_SOMETHING_WRONG = LanguageTranslation.shared.getLangString(key: LanguageKey.OOPS_SOMETHING_WENT_WRONG)
//    static var ERROR_DATA_FETCHING = LanguageTranslation.shared.getLangString(key: LanguageKey.ERROR_DATA_FETCHING)
//    static var YES = LanguageTranslation.shared.getLangString(key: LanguageKey.YES)
//    static var NO = LanguageTranslation.shared.getLangString(key: LanguageKey.NO)
//    static var SUCCESS = LanguageTranslation.shared.getLangString(key: LanguageKey.SUCCESS)
//    static var UPLOAD_VIDEOWARNING = LanguageTranslation.shared.getLangString(key: LanguageKey.BROADCAST_CONTENT_CREATED)
//
//}
