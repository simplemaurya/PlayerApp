//
//  ChromeCastUtility.swift
//  Sapphire
//
//  Created by Sujit on 20/12/18.
//  Copyright © 2018 Muvi. All rights reserved.
//

import Foundation
class ChromeCastUtility
{
    static let shared = ChromeCastUtility()
    var chromeCastUtilityData: ChromcastOutputModel?
    
    init() {
    }

    func setValue(chromeCastUtilityData: ChromcastOutputModel) {
        self.chromeCastUtilityData = chromeCastUtilityData
    }
    func getValue() ->  ChromcastOutputModel {
        return chromeCastUtilityData ?? ChromcastOutputModel(castTitle: "", castSeason: "", castPoster: "",castDuration : "")
    }
//    static func getCurrentTime(currentPosition: Double) -> String{  //(Double currentPosition) -> String{
//    
//     var time = "00:00"
//     var minute = "00"
//     var second = "00"
//    
//    var sec = currentPosition / 1000
//    var min = sec / 60
//    var hours = min / 60
//    
//    
//    if(min/60 > 0){
//    
//    
//    var min1 = "00"
//        if(("" + (min % 60)).length() == 1){
//    min1 = "0" + min % 60
//        }
//        else{
//    min1 = "" + min % 60
//        }
//      var sec1 = "00"
//        if( ("" + (sec % 60)).length() == 1){
//    sec1 = "0" + sec % 60
//        }
//        else{
//    sec1 = "" + sec % 60
//        }
//    time = hours + ":" + min1 + ":" + sec1
//    }else{
//    
//    if(sec > 59){
//        if(("" + min).length() == 1){
//    minute = "0" + min
//        }
//        else{
//    minute = "" + min
//        }
//        if(("" + sec % 60).length() == 1){
//    second = "0" + sec % 60
//        }
//        else{
//    second = "" + sec % 60
//        }
//    
//    time = minute + ":" + second
//    }else{
//    
//    minute = "00"
//    
//        if(("" + sec).length() == 1){
//    second = "0" + sec
//        }
//        else{
//    second = "" + sec
//        }
//    time = minute + ":" + second
//    }
//    
//    
//    }
//    
//    return time
//    }
//   
//    
//    static func getRemainingTime(remainingTime : Double) -> String{
//    
//    var time = "00:00"
//    var minute = "00"
//    var second = "00"
//    
//    var sec = remainingTime / 1000
//    var min = sec / 60
//    var hours = min / 60
//    
//    if(min/60 > 0){
//        
//    var  min1 = "00"
//        
//        if( ("" + (min % 60)).length() == 1){
//            
//    min1 = "0" + min % 60
//        }
//        else{
//    min1 = "" + min % 60
//        }
//    
//  var  sec1 = "00"
//        if( ("" + (sec % 60)).length() == 1){
//    sec1 = "0" + sec % 60
//        }
//        else{
//    sec1 = "" + sec % 60
//        }
//    time = hours + ":" + min1 + ":" + sec1
//    }else{
//    
//    if(sec > 59){
//        if(("" + min).length() == 1){
//    minute = "0" + min
//        }
//        else{
//    minute = "" + min
//        }
//    
//        if(("" + sec % 60).length() == 1){
//    second = "0" + sec % 60
//        }
//        else{
//    second = "" + sec % 60
//        }
//    time = minute + ":" + second
//    }else{
//    
//    minute = "00"
//    
//        if(("" + sec).length() == 1){
//    second = "0" + sec
//        }
//        else{
//    second = "" + sec
//        }
//    time = minute + ":" + second
//    }
//    
//    }
//    
//    return "-" + time
//    }

}
