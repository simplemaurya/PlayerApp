// Durga Testing
//  MASTER
//  Controller.swift
//  CollectionViewShelfLayout
//
//  Created by Arun on 12/08/16.
//  Copyright © 2016 Pitiphong Phongpattranont. All rights reserved.
//

import Foundation


struct MuviTarget { // Dheeraj

    static let selected = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""

    static let mecaTVNetwork = "MecaTVNetwork"
    
    static let muviOnyx = "Muvi Onyx"
    
    static let myHiLightTV = "MyHiLight.Tv"
    
    static let sapphire = "Sapphire"
    
    static let starrrtApp = "Starrrt App"
    
    static let dambeWarriors = "Dambe Warriors"
    
    static let rabboniTv = "Rabboni TV"
    
    static let waveCvx = "Wave CVx"
    
    static let juliusPlus = "Julius Plus"
    
    static let irokotv = "IROKOtv"
    
    static let SamuhBhutan = "Samuh Bhutan"
    
    static let curedemy = "Curedemy"
    
    static let tevynowNetwork = "TevyNow Network"
    
    static let thanthiOne = "ThanthiOne"
    
    static let blossAfrica = "Bloss Africa"
    
    static let SaintMichaelsFightPromotions = "Saint Michaels Fight Promotions"
    
    static let goTv = "GO TV"
    
    static let britAsiaTV = "BritAsia TV"
    
    static let AFG = "AFG"
    
    static let RedEyeValley = "Red Eye Valley"
    
    static let Almasrah = "Almasrah"
    
    static let Chilling = "Chilling"
    
    static let BOMPIC = "BOM PIC"
    
    static let Sigma = "Sigma"
}


struct Device {
    // iDevice detection code
    static let IS_IPAD             = UIDevice.current.userInterfaceIdiom == .pad
    static let IS_IPHONE           = UIDevice.current.userInterfaceIdiom == .phone
    static let IS_RETINA           = UIScreen.main.scale >= 2.0
    
    static let SCREEN_WIDTH        = Int(UIScreen.main.bounds.size.width)
    static let SCREEN_HEIGHT       = Int(UIScreen.main.bounds.size.height)
    static let SCREEN_MAX_LENGTH   = Int( max(SCREEN_WIDTH, SCREEN_HEIGHT) )
    static let SCREEN_MIN_LENGTH   = Int( min(SCREEN_WIDTH, SCREEN_HEIGHT) )
    
    static let IS_IPHONE_4_OR_LESS = IS_IPHONE && SCREEN_MAX_LENGTH  < 568
    static let IS_IPHONE_5         = IS_IPHONE && SCREEN_MAX_LENGTH == 568
    static let IS_IPHONE_6         = IS_IPHONE && SCREEN_MAX_LENGTH == 667
    static let IS_IPHONE_6P        = IS_IPHONE && SCREEN_MAX_LENGTH == 736
    static let IS_IPHONE_X         = IS_IPHONE && SCREEN_MAX_LENGTH == 812
}


extension String {
    mutating func replace(_ originalString:String, with newString:String) {
        self = self.replacingOccurrences(of: originalString, with: newString)
    }
}
class Controller
{
    var networkSingleTone = NetworkSingletone()
    let appD = UIApplication.shared.delegate as! AppDelegate
    var movieID: String!
    var movieGenre:String!
    var permaLink:String!
    var desc:String!
    var displayName:String!
    var videoURL:String!
    var thirdparty_url:String = ""
    var embedUrl:String!
    //AOD
    // var contentDetailss:[FeaturedContent] = [FeaturedContent]()
    var playlistModelArray:[playlistModel] = [playlistModel]()
    var listsModelArray:[listsModel] = [listsModel]()
    var videoListsModelArray:[AdminVideoListModel] = [AdminVideoListModel]()
    var myFav:[MyFavModel] = [MyFavModel]()
    //======
    var titles:[Content] = [Content]()
    var deviceList:[DeviceModel] = [DeviceModel]()
    var searchResult:[SearchModel] = [SearchModel]()
    var purchasemodel:[PurchaseModel] = [PurchaseModel]()
    var episodeTiles:[EpisodeDetails] = [EpisodeDetails]()
    var titlesForRate:[ContentForRate] = [ContentForRate]()
    var contentDetails:[ContentDetails] = [ContentDetails]()
    var castData:[CastModel] = [CastModel]()
    var profileData: ProfileModel?
    var videoData: VideoDetailsModel?
    var PPVData: PPVCheckModel?
    var cardData: PollInfoModel?
    var trailerData : TrailerDetailsModel?
    var lastSeenData : LastSeenModel?
    //sub menu
    var myList :[String] = []
    var myPermalinkList :[String] = []
    var sectionArray:[String] = []
    var subMenuTitle :[String] = []
    var subMenuPermalink :[String] = []
    var subMenuTitleMain = [[String]]()
    var subMenuPermalinkMain = [[String]]()
    
    var license_url :String!
    var studio_approved_url :String!
    var third_party_url :String = ""
    var muvi_uniq_id:String!
    var story:String!
    var embeddedUrl:String!
    var movie_stream_uniq_id:String!
    var movie_id:String!
    var movie_stream_id:String!
    var ppv_plan_id:String!
    var full_movie:String!
    var genre:String!
    var release_date:String!
    var content_types_id:String!
    var is_converted:String!
    var is_ppv:Int!
    var video_duration:String!
    var is_episode:String!
    var offset:Int! = 1
    var limitNo:Int!
    var name:String!
    var video_resolution:String!
    var perm:String!
    var censor_rating:String!
    var director:String!
    var castDetail :[String] = [String]()
    var trailerUrl:String!
    var movieUrlForTv:String!
    var movieURL:String!
    var dispImage:String!
    var series_number:String!
    var episode_number:String!
    var licenceUrl:String!
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    
    var permalink:String!
    var movieName: String!
    var movieId: String!
    var isPPV:Bool!
    var isAdv:Bool!
    var bannerImage:String!
    var details:String!
    var starcast:String!
    var releaseDate:String!
    var myComments:[String]!
    var checkLogin:Bool = false
    var isFreeContent:Int = 0
    var currencyCode:String!
    var selectedSeries:String!
    var currencyId:String!
    var currencySymbol:String!
    var numberOfseries:String!
    var seasonUnSubscribed:String!
    var seasonSubscribed:String!
    var ppvPricingSubscribed:String!
    var ppvPricing:String!
    var ppvMovieId:String!
    
    
    var episode_title:String!
    var episode_date:String!
    var episode_story:String!
    var video_url:String!
    
    var poster_url:String!
    
    var posterUrl:String!
    var item_count:String!
    var offsetNumber:Int! = 1
    var limit:String! = "6"
    
    var reviews:String = ""
    var rating:String = ""
    var showrating:Int!
    
    var task:URLSessionTask!
    //getTrailerdetails
    static var trailerDetailsModel:[videoDetails] = [videoDetails]()
    var trailer_resolution:String!
    var trailer_url :String!
    var is_convertedd:Int!
    
    //    //getLastseendetails
    var resumeFrom_lastseen:[LastSeenModel] = [LastSeenModel]()
    var stream_Unique_ids:[StreamUniquId] = [StreamUniquId]()
    
    
    var stream_uniq_id :String!
    var series_no:Int!
    
    //getvideoDetails
    var is_offline:Int!
    var download_status:Int!
    var videoResolution:String = ""
    static var SubtitleModel:[Subtitle] = [Subtitle]()
    static var videoDetailsModel:[videoDetails] = [videoDetails]()
    
    static var waterObject:WaterMarkOutPut!
    
    //ad implementation by dipya
    var channel_id:String = ""
    var ad_network_id:String = ""
    var midroll_values:String = ""
    var startAds:Int = 0
    var midAds:Int = 0
    var endAds:Int = 0
    
    //filterDetails
    var genre_name = ""
    var sortby_name = ""
    var sortby_permalink = ""
    var sortby_isDefault = ""
    var filterByArray:[String] = [String]()
    
    //sortby model class initialization
    var sortBy_Model:[SortByModel] = [SortByModel]()
    var followStatus = 0
    
    //MARK: calledApiforAdminPlayList
    
    func calledApiforAdminPlayList(_ params:Dictionary<String, String>, url:String, postCompleted:@escaping (_ Success:Bool, _ msg:String, _ data: [MovieListModal],_ itemC: String, _ category_id: String) -> ())
    {
        
        var request = URLRequest(url: URL(string: url)!)
        var session = URLSession.shared
         var genreFilter:[String] = [String]()
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["permalink"], forHTTPHeaderField: "permalink")
        request.setValue(params["orderby"], forHTTPHeaderField: "orderby")
        request.setValue(params["offset"], forHTTPHeaderField: "offset")
        request.setValue(params["limit"], forHTTPHeaderField: "limit")
        request.setValue("2", forHTTPHeaderField: "result_type")
        
        request.setValue(UserDefaults.standard.string(forKey: "LangChoose") ?? "en", forHTTPHeaderField: "lang_code")
        request.setValue(self.appD.country, forHTTPHeaderField: "country")
        
        let string = genreFilter.joined(separator: "\",\"")
        
        print("\"" + string + "\"")
        
        if string != ""
        {
            request.setValue(string, forHTTPHeaderField: "genre")
        }
        
        
        var task = session.dataTask(with: request, completionHandler:{ Data, respond, errno -> Void in
            
            //var strData = NSString(data: Data!, encoding: String.Encoding.utf8.rawValue)
            //print("BodyListcalled: \(strData)")
            guard Data != nil else {
                print("no data found: \(String(describing: errno))")
                postCompleted(false, "",[MovieListModal](),"0", "")
                return
            }
            
            guard let d = Data else
            {
                return postCompleted(false, "",[MovieListModal](), "0", "")
                
            }
            
            
            var json:NSDictionary!
            
            do {
                
                json = try JSONSerialization.jsonObject(with: Data!, options: .mutableLeaves) as! NSDictionary
                
                if let parseJSON = json
                {
                    let code = parseJSON["status"] as? Int ?? 0
                    
                    if code != 200
                    {
                        postCompleted(false, json["msg"] as? String ?? "No Contents Found",[MovieListModal](), "0", "")
                    }
                    else{
                        let item_count = parseJSON["item_count"] as? String ?? "0"
                        let category_id = parseJSON["category_id"] as? String ?? "0"
                        var playListModel = [MovieListModal]()
                        if item_count == "0"
                        {
                            postCompleted(false,"No Data found.",[MovieListModal](), "0", "")
                        }
                        else
                        {
                        let movie_list = parseJSON["movieList"] as? NSArray ?? NSArray()
                        for index:Int in 0 ..< movie_list.count{
                            let dict:NSDictionary = movie_list[index] as! NSDictionary
                            let list_id = dict["list_id"] as? String ?? ""
                            let list_name = dict["list_name"] as? String ?? ""
                            let type = dict["type"] as? String ?? ""
                            let content_category = dict["content_category"] as? String ?? ""
                            let poster_playlist = dict["poster_playlist"] as? String ?? ""
                            let permalink = dict["permalink"] as? String ?? ""
                            let adminPlayListModel = MovieListModal(list_id: list_id, list_name: list_name, type: type, content_category: content_category, poster_playlist: poster_playlist, permalink: permalink)
                            
                            playListModel.append(adminPlayListModel)
                        }
                            postCompleted(true, json?["msg"] as! String, playListModel,item_count, category_id)
                    }
                       
                    }
                }
                else{
                    postCompleted(false, "No Contents Found", [MovieListModal](), "0", "")
                }
                
                
            }catch
            {
                //nserror
                postCompleted(true,"No Contents Found", [MovieListModal](), "0", "")
            }
            
            
        })
        task.resume()
    }
    //===================================
    //var sortBy_Model:[SortByModel] = [SortByModel]()
    //===================AOD=============================//
    func addToPlayList(_ params:Dictionary<String, String>, url:String, postcompleted:@escaping (_ success:Bool, _ msg:String) -> ())
    {
        var param = params
        param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
        
        self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
            print(result!)
            if success {
                
                if let json = result {
                    let code = json["code"] as! Int
                    
                    if code == 400
                    {
                        postcompleted(true, json["msg"] as! String)
                    }else
                    {
                        postcompleted(false, "")
                    }
                }
                else {
                    postcompleted(false, "Error")
                }
            } else {
                postcompleted(false, "Error")
            }
        }
    }
    
    
    
    func allPlayList(_ params:Dictionary<String,String>,url:String,postcompletd:@escaping (_ success:Bool, _ msg:String,_ data:[playlistModel]) -> ())
    {
        
        var param = params
        param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
        
        self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
            print(result!)
            if success {
                
                if let json = result {
                    let code = json["code"] as! Int
                    self.playlistModelArray.removeAll()
                    if code == 405
                    {
                        self.playlistModelArray.removeAll()
                        var jsonMSG:NSDictionary!
                        if let jsonValue = json["msg"] as? NSDictionary
                        {
                            jsonMSG = jsonValue
                        }
                        else{
                            postcompletd(false, "", self.playlistModelArray)
                            return
                        }
                        var list_name:String = ""
                        var list_id:String = ""
                        var playlist_poster:String = ""
                        var total_content:String = ""
                        if let playlistArray = jsonMSG["userplaylist"] as? NSArray
                        {
                            
                            if playlistArray.count > 0{
                                for index:Int in 0 ..< playlistArray.count
                                {
                                    let dict:NSDictionary = playlistArray[index] as! NSDictionary
                                    
                                    if let con = dict["list_name"] as? String
                                    {
                                        list_name = con
                                    }else
                                    {
                                        list_name = ""
                                    }
                                    
                                    if let con = dict["list_id"] as? String
                                    {
                                        list_id = con
                                    }else
                                    {
                                        list_id = ""
                                    }
                                    
                                    if let con = dict["poster_playlist"] as? String
                                    {
                                        playlist_poster = con
                                    }else
                                    {
                                        playlist_poster = ""
                                    }
                                    
                                    if let con = dict["total_content"] as? String
                                    {
                                        total_content = con
                                    }else
                                    {
                                        total_content = ""
                                    }
                                    
                                    
                                    let obcjec = playlistModel(list_name: list_name, list_id: list_id, playlist_poster: playlist_poster,total_content:total_content)
                                    
                                    self.playlistModelArray.append(obcjec)
                                }
                                
                                postcompletd(true, "", self.playlistModelArray)
                                
                            }
                            else
                            {
                                postcompletd(false, "", self.playlistModelArray)
                            }
                        }
                    }else
                    {
                        let obcjec = playlistModel(list_name: "", list_id: "", playlist_poster: "",total_content:"")
                        
                        self.playlistModelArray.append(obcjec)
                        
                        postcompletd(false, "", self.playlistModelArray)
                    }
                }
                else {
                    let obcjec = playlistModel(list_name: "", list_id: "", playlist_poster: "",total_content:"")
                    
                    self.playlistModelArray.append(obcjec)
                    
                    postcompletd(false, "", self.playlistModelArray)
                }
            } else {
                let obcjec = playlistModel(list_name: "", list_id: "", playlist_poster: "",total_content:"")
                
                self.playlistModelArray.append(obcjec)
                
                postcompletd(false, "", self.playlistModelArray)
            }
        }
        
        
        
        
        
    }
    
    func PlayListNameEdit(_ params:Dictionary<String,String>,url:String, postcompleted:@escaping (_ success:Bool,_ msg:String) ->())
    {
        var param = params
        param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
        
        self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
            print(result!)
            if success {
                
                if let json = result {
                    let code = json["code"] as! Int
                    if code == 200
                    {
                        postcompleted(true,json["msg"] as! String)
                        //postcompleted(true, json["msg"] as? String? ?? UserDefaults.standard.string(forKey: "playlist_updated")! as! String)
                    }else
                    {
                        postcompleted(false, "")
                    }
                }
                else {
                    postcompleted(false, "Error")
                }
            } else {
                postcompleted(false, "Error")
            }
        }
    }
    
    func playListRemove(_ params:Dictionary<String,String>,url:String,postcompleted:@escaping (_ success:Bool,_ msg:String) -> ())
    {
        
        var param = params
        param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
        self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
            print(result!)
            if success {
                
                if let json = result {
                    let code = json["code"] as! Int
                    
                    if code == 200
                    {
                        postcompleted(true, json["msg"] as? String ?? UserDefaults.standard.string(forKey: "playlist_deleted")!)
                    }else
                    {
                        postcompleted(false, "")
                    }
                }
                else {
                    postcompleted(false, "Error")
                }
            } else {
                postcompleted(false, "Error")
            }
        }
        
    }
    
    func addToPlaylistContent(_ params:Dictionary<String,String>,url:String,postcompleted:@escaping (_ success:Bool, _ msg:String) -> ())
    {
        
        var param = params
        param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
        param["country"] = self.appD.country
        self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
            print(result!)
            if success {
                
                if let json = result {
                    let code = json["code"] as! Int
                    
                    if (code == 200) || (code == 400)
                    {
                        postcompleted(true, json["msg"] as! String)
                    }
                    else{
                        postcompleted(false, "")
                    }
                }
                else {
                    postcompleted(false, "Error")
                }
            } else {
                postcompleted(false, "Error")
            }
        }
        
    }
    /////////============Delete Content===========//////////
    func DeleteContent(_ params:Dictionary<String,String>,url:String,postcompleted:@escaping (_ success:Bool, _ msg:String) -> ())
    {
        
        
        var param = params
        param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
        param["country"] = self.appD.country
        self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
            print(result!)
            if success {
                
                if let json = result {
                    let code = json["code"] as! Int
                    
                    if (code == 200) || (code == 400)
                    {
                        postcompleted(true, json["msg"] as! String)
                    }
                    else{
                        postcompleted(false, "")
                    }
                }
                else {
                    postcompleted(false, "Error")
                }
            } else {
                postcompleted(false, "Error")
            }
        }
        
    }
    // ======================**************===================//
    
    func AudioUserPlayListDetail(_ params:Dictionary<String,String>,url:String,postcompleted:@escaping (_ success:Bool,_ msg:String,_ data:[listsModel]) -> ())
    {
        
        var param = params
        param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
        self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
            
            if success {
                
                if let json = result {
                    
                    
                    let code = json["code"] as! Int
                    
                    if code == 200
                    {
                        
                        var movie_stream_id:String = ""
                        var url:String = ""
                        var audio_poster:String = ""
                        var title:String = ""
                        var permalink:String = ""
                        var movie_uniq_id:String = ""
                        var stream_uniq_id:String = ""
                        var cast:String = ""
                        var is_episode: String = ""
                        
                        
                        if let con = json["data"] as? NSDictionary
                        {
                            let dataDict = con
                            
                            if let con = dataDict["lists"] as? NSArray
                            {
                                let listsArray = con
                                
                                if listsArray.count > 0
                                {
                                    
                                    for index:Int in 0 ..< listsArray.count
                                    {
                                        let dict:NSDictionary = listsArray[index] as! NSDictionary
                                        
                                        if let con = dict["movie_stream_id"] as? String
                                        {
                                            movie_stream_id = con
                                        }else
                                        {
                                            movie_stream_id = ""
                                        }
                                        
                                        if let con = dict["is_episode"] as? String
                                        {
                                            is_episode = con
                                        }else
                                        {
                                            is_episode = ""
                                        }
                                        
                                        
                                        if let con = dict["url"] as? String
                                        {
                                            url = con
                                        }else
                                        {
                                            url = ""
                                        }
                                        
                                        if let con = dict["audio_poster"] as? String
                                        {
                                            audio_poster = con
                                        }else
                                        {
                                            audio_poster = ""
                                        }
                                        
                                        if let con = dict["title"] as? String
                                        {
                                            title = con
                                        }else
                                        {
                                            title = ""
                                        }
                                        
                                        if let con = dict["permalink"] as? String
                                        {
                                            permalink = con
                                        }else
                                        {
                                            permalink = ""
                                        }
                                        if let con = dict["movie_uniq_id"] as? String
                                        {
                                            movie_uniq_id = con
                                        }else
                                        {
                                            movie_uniq_id = ""
                                        }
                                        
                                        if let con = dict["stream_uniq_id"] as? String
                                        {
                                            stream_uniq_id = con
                                        }else
                                        {
                                            stream_uniq_id = ""
                                        }
                                        
                                        if let con = dict["cast"] as? String
                                        {
                                            cast = con
                                        }else
                                        {
                                            cast = ""
                                        }
                                        
                                        
                                        let obj = listsModel(movie_uniq_id: movie_uniq_id, stream_uniq_id: stream_uniq_id, title: title, poster: audio_poster, movie_stream_id: movie_stream_id, url: url, cast: cast, permalink: permalink, is_episode: is_episode)
                                        
                                        self.listsModelArray.append(obj)
                                    }
                                }
                                else{
                                    let obj = listsModel(movie_uniq_id: "", stream_uniq_id: "", title: "", poster: "", movie_stream_id: "", url: "", cast: "", permalink: "'", is_episode: "")
                                    
                                    self.listsModelArray.append(obj)
                                }
                            }
                            else
                            {
                                let obj = listsModel(movie_uniq_id: "", stream_uniq_id: "", title: "", poster: "", movie_stream_id: "", url: "", cast: "", permalink: "", is_episode: "")
                                
                                self.listsModelArray.append(obj)
                            }
                        }
                        
                        postcompleted(true, "", self.listsModelArray)
                    }else
                    {
                        postcompleted(false, "", self.listsModelArray)
                    }
                }
                else {
                    postcompleted(true, "", self.listsModelArray)
                }
            } else {
                postcompleted(true, "", self.listsModelArray)
            }
        }
        
    }
    
    //==================end=================================//
    /*
     =========Code created by Sujit on Jan 8,2020 for geting Admin video playlist Details=======
     */
    //MARK:- PlaylidtDetails API called for Admin playlist details in adminvideoplaylist page
    func VideoPlayListDetail(_ params:Dictionary<String,String>,url:String,postcompleted:@escaping (_ success:Bool,_ msg:String,_ total_count:String,_ data:[AdminVideoListModel]) -> ())
       {
           
           var param = params
           param["lang_code"] = UserDefaults.standard.string(forKey: "LangChoose") ?? "en"
           self.networkSingleTone.postRequestFunction(url: url, params : param) { (success, error, result) in
               
               if success {
                   
                   if let json = result {
                     var total_count : String = ""
                       
                       let code = json["code"] as! Int
                    if let con = json["total_count"] as? String
                    {
                        total_count = con
                    }else
                    {
                        total_count = ""
                    }
                       if code == 200
                       {
                           
                           var movie_stream_id:String = ""
                           var url:String = ""
                           var poster:String = ""
                           var title:String = ""
                           var permalink:String = ""
                           var movie_uniq_id:String = ""
                           var stream_uniq_id:String = ""
                           var story:String = ""
                           var is_episode: String = ""
                           var is_converted: String = ""
                           var playlist_Poster:String = ""
                           var playlist_Title:String = ""
                           var playlist_permalink:String = ""
                           var playlist_type :String = ""
                           
                        
                           if let con = json["playlist"] as? NSDictionary
                           {
                            let dataDict = con
                            if let con1 = dataDict["name"] as? String
                            {
                                playlist_Title = con1
                            }else
                            {
                                playlist_Title = ""
                            }
                               if let con = dataDict["poster"] as? String
                               {
                                   playlist_Poster = con
                               }else
                               {
                                   playlist_Poster = ""
                               }
                          
                            if let con = dataDict["permalink"] as? String
                            {
                                playlist_permalink = con
                            }else
                            {
                                playlist_permalink = ""
                            }
                           
                               if let con = dataDict["play_list_type"] as? String
                               {
                                   playlist_type = con
                               }else
                               {
                                   playlist_type = ""
                               }
                               if let con = dataDict["content_list"] as? NSArray
                               {
                                   let listsArray = con
                                   
                                   if listsArray.count > 0
                                   {
                                       
                                       for index:Int in 0 ..< listsArray.count
                                       {
                                           let dict:NSDictionary = listsArray[index] as! NSDictionary
                                           
                                           if let con = dict["movie_stream_id"] as? String
                                           {
                                               movie_stream_id = con
                                           }else
                                           {
                                               movie_stream_id = ""
                                           }
                                           
                                           if let con = dict["is_episode"] as? String
                                           {
                                               is_episode = con
                                           }else
                                           {
                                               is_episode = ""
                                           }
                                           
                                           
                                           if let con = dict["url"] as? String
                                           {
                                               url = con
                                           }else
                                           {
                                               url = ""
                                           }
                                           
                                           if let con = dict["poster_url"] as? String
                                           {
                                               poster = con
                                           }else
                                           {
                                               poster = ""
                                           }
                                           
                                           if let con = dict["title"] as? String
                                           {
                                               title = con
                                           }else
                                           {
                                               title = ""
                                           }
                                           
                                           if let con = dict["permalink"] as? String
                                           {
                                               permalink = con
                                           }else
                                           {
                                               permalink = ""
                                           }
                                           if let con = dict["movie_uniqe_id"] as? String
                                           {
                                               movie_uniq_id = con
                                           }else
                                           {
                                               movie_uniq_id = ""
                                           }
                                           
                                           if let con = dict["movie_stream_uniq_id"] as? String
                                           {
                                               stream_uniq_id = con
                                           }else
                                           {
                                               stream_uniq_id = ""
                                           }
                                           
                                           if let con = dict["story"] as? String
                                           {
                                               story = con
                                           }else
                                           {
                                               story = ""
                                           }
                                           
                                           
                                        let obj = AdminVideoListModel(movie_uniqe_id: movie_uniq_id, stream_uniq_id: stream_uniq_id, title: title, poster: poster, movie_stream_id: movie_stream_id, url: url, cast: story, permalink: permalink, is_episode: is_episode, playlist_Title:playlist_Title, playlist_poster: playlist_Poster,playlist_permalink : playlist_permalink,playlist_type: playlist_type,total_count:total_count)
                                           
                                           self.videoListsModelArray.append(obj)
                                       }
                                   }
                                   else{
                                    let obj = AdminVideoListModel(movie_uniqe_id: "", stream_uniq_id: "", title: "", poster: "", movie_stream_id: "", url: "", cast: "", permalink: "'", is_episode: "", playlist_Title: "", playlist_poster: "",playlist_permalink : "",playlist_type: "",total_count:total_count)
                                       
                                       self.videoListsModelArray.append(obj)
                                   }
                               }
                               else
                               {
                                let obj = AdminVideoListModel(movie_uniqe_id: "", stream_uniq_id: "", title: "", poster: "", movie_stream_id: "", url: "", cast: "", permalink: "", is_episode: "", playlist_Title: "", playlist_poster: "",playlist_permalink : "",playlist_type: "",total_count:total_count)
                                   
                                   self.videoListsModelArray.append(obj)
                               }
                           }
                           
                           postcompleted(true, "",total_count,self.videoListsModelArray)
                       }else
                       {
                           postcompleted(false, "","" ,self.videoListsModelArray)
                       }
                   }
                   else {
                       postcompleted(true, "", "" ,self.videoListsModelArray)
                   }
               } else {
                   postcompleted(true, "", "" ,self.videoListsModelArray)
               }
           }
           
       }
       
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called by AppStoreCollectionViewLayoutDemoViewController for getting feautredContent
     
     */
    //MARK: - FeautredContent By AppStoreCollectionViewLayoutDemoViewController
    
    func feautreContent(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[ContentX], _ itemC: Int) -> ()) {
        
        if  Storage.fileExists("getAppFeaturedContent\(params["section_id"] ?? "")\(params["lang_code"] ?? "").json", in: .caches) {
            let data = Storage.retrieve("getAppFeaturedContent\(params["section_id"] ?? "")\(params["lang_code"] ?? "").json", from: .caches, as: Data())
            let jsonData = try! JSONDecoder().decode([ContentX].self, from: data)
            postCompleted(true, "Data Received", jsonData, jsonData.count)
        }
        else {
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
            //self.titles = [Content]()
            var request = URLRequest(url: URL(string: url)!)
            let session = URLSession.shared
            request.httpMethod = "POST"
            _ = params["Index"]
            for index:Int in 0  ..< params.keys.count {
                request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
            }
            request.setValue("1", forHTTPHeaderField: "result_type")
            if UserDefaults.standard.integer(forKey: "is_season_available") == 1 {
               request.setValue("1", forHTTPHeaderField: "season_info")
            }
            request.setValue("mobile", forHTTPHeaderField: "platform")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                
                guard let data = data else {
                    postCompleted(false, "Error",[ContentX](), 0)
                    return
                }
                
                do {
                    let jsonData = try JSONDecoder().decode(MainData.self, from: data)
                    if jsonData.code == 200{
                        guard let myBoard = jsonData.section else {
                            postCompleted(false, "Error",[ContentX](), 0)
                            return
                        }
                        var itemCount:Int!
                        itemCount = myBoard.count
                        var movieData = [ContentX]()
                        for index:Int in 0  ..< itemCount {
                            
                            let json = myBoard[index]
                            
                            var _:String
                            
                            if json.content_types_id == "1" || json.content_types_id == "2" || json.content_types_id == "3" || json.content_types_id == "4" || json.content_types_id == "5" || json.content_types_id == "6" || json.is_play_list == "1" {
                                movieData.append(json)
                            }
                            
                        }
                        let data = try JSONEncoder().encode(movieData)
                        if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                            Storage.addObject(data, to: .caches, as: "getAppFeaturedContent\(params["section_id"] ?? "")\(params["lang_code"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                        }
                        postCompleted(true, "Data Received", movieData, movieData.count)
                    }
                    else{
                        postCompleted(true, "Authentication Failure",[ContentX](), 0)
                    }
                }
                catch let error{
                    print(error)
                    postCompleted(false, "Error",[ContentX](), 0)
                }
            })
            task.resume()
        }
    }
    
    /*
     
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called by ViewAllController for getting all feautredContent
     
     */
    //MARK: - getFeautreContent by ViewAllController
    
    
    /*
     
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called by ViewAllController for getting all contentList
     
     */
    //MARK: - contentList by ViewAllController
    
    func getContentList(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[ContentX],_ itemCount:Int) -> ()) {
        
        let filterValue = UserDefaults.standard.bool(forKey: "FilterCaching")
        
        if  Storage.fileExists("getContentList\(params["permalink"] ?? "")\(params["offset"] ?? "1")\(params["lang_code"] ?? "").json", in: .caches) && (filterValue == false) {
            
            let data = Storage.retrieve("getContentList\(params["permalink"] ?? "")\(params["offset"] ?? "1" )\(params["lang_code"] ?? "").json", from: .caches, as: Data())
            let jsonData = try! JSONDecoder().decode([ContentX].self, from: data)
            
            postCompleted(true, "Data Received", jsonData, jsonData.count)
        }
        else {
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
            self.titles = [Content]()
            let item_count:Int = 0
            var x = params["genre"]
            x = x?.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
            
            var s:String = url
            
            if !((x?.isEmpty)!) {
                
                if (x?.contains(","))!{
                    
                    s = s + "?genre[]="
                    let c = x?.replacingOccurrences(of: ",", with: "&genre[]=")
                    s = s + c!
                }
                else
                {
                    let c = x!
                    s = s + "?genre[]="
                    s = s + c
                }
            }
            s = s.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!
            var request = URLRequest(url: URL(string: s)!)
            
            let session = URLSession.shared
            request.httpMethod = "POST"
            for index:Int in 0  ..< params.keys.count {
                if Array(params.keys)[index] != "genre" {
                    request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
                    print("params value \(params[Array(params.keys)[index]]) \(Array(params.keys)[index])")
                }
                
            }
            //request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
            request.setValue("1", forHTTPHeaderField: "result_type")
            request.setValue(UserDefaults.standard.string(forKey: "id"), forHTTPHeaderField: "user_id")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    postCompleted(false, "Error",[ContentX](),item_count)
                    return
                }
                do {
                  let parseJSON =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                //let parseJSON = try JSONDecoder().decode(ContentListData.self, from: data)
                    
//                    ContentX(movie_stream_uniq_id: <#T##String?#>, movie_id: <#T##String?#>, movie_stream_id: <#T##String?#>, muvi_uniq_id: <#T##String?#>, permalink: <#T##String?#>, ppv_plan_id: <#T##String?#>, name: <#T##String?#>, full_movie: <#T##String?#>, story: <#T##String?#>, release_date: <#T##String?#>, content_types_id: <#T##String?#>, is_converted: <#T##String?#>, poster_url: <#T##String?#>, is_ppv: <#T##Int?#>, video_duration: <#T##String?#>, embeddedUrl: <#T##String?#>, description: <#T##String?#>, is_play_list: <#T##String?#>, list_id: <#T##String?#>, play_list_type: <#T##String?#>, season_permalink: <#T##String?#>, is_episode: <#T##String?#>)
                    if let con = parseJSON?["status"] as? Int
                    {
                        if con == 200 {
                            _ = 0//Int(parseJSON.item_count!) ?? 0
                            let myBoard = parseJSON?["movieList"] as? NSArray ?? NSArray()
                            let followStatus = parseJSON?["isFollowed"] ?? 0
                            
                            let category_id = parseJSON?["category_id"] ?? ""
                            UserDefaults.standard.set(category_id, forKey: "categoryId\(params["permalink"] ?? "")")
                            UserDefaults.standard.set(followStatus, forKey: "categoryId\(category_id)")
                            var titles: [ContentX] = [ContentX]()
                            for index:Int in 0  ..< myBoard.count {
                                
                                var json = myBoard[index] as? NSDictionary
                                
                                let muvi_uniq_id = json?["muvi_uniq_id"] as? String
                                let name = json?["name"] as? String
                                let movie_stream_uniq_id = json?["movie_stream_uniq_id"] as? String
                                let movie_id = json?["movie_id"] as? String
                                let poster_url = json?["poster_url"] as? String
                                let story = json?["story"] as? String
                                let permalink = json?["permalink"] as? String
                                let embeddedUrl = json?["embeddedUrl"] as? String
                                let movie_stream_id = json?["movie_stream_id"] as? String
                                let ppv_plan_id = json?["ppv_plan_id"] as? String
                                let full_movie = json?["full_movie"] as? String
                                let release_date = json?["release_date"] as? String
                                let content_types_id = json?["content_types_id"] as? String
                                let is_converted = json?["is_converted"] as? String
                                let is_ppv = json?["is_ppv"] as? Int
                                let is_play_list = json?["is_play_list"] as? String
                                let list_id = json?["list_id"] as? String
                                let video_duration = json?["video_duration"] as? String
                                let play_list_type = json?["play_list_type"] as? String
                                let season_permalink = json?["season_permalink"] as? String
                                let is_episode1 = json?["is_episode"] as? Int ?? 0
                                let is_episode = String(is_episode1)
                                if content_types_id == "1" || content_types_id == "2" || content_types_id == "3" || content_types_id == "4" || content_types_id == "5" || content_types_id == "6" || is_play_list == "1" {
                                    let content:ContentX = ContentX(movie_stream_uniq_id: movie_stream_uniq_id, movie_id: movie_id, movie_stream_id: movie_stream_id, muvi_uniq_id: muvi_uniq_id, permalink: permalink, ppv_plan_id: ppv_plan_id, name: name, full_movie: full_movie, story: story, release_date: release_date, content_types_id: content_types_id, is_converted: is_converted, poster_url: poster_url, is_ppv: is_ppv, video_duration: video_duration, embeddedUrl: embeddedUrl, description: "", is_play_list: is_play_list, list_id: list_id, play_list_type: play_list_type, season_permalink: season_permalink, is_episode: is_episode)
                                    titles.append(content)
                                }
                                
                            }
                            let offsetInt = (Int(params["offset"]!) ?? 1) - 1
                            if UserDefaults.standard.bool(forKey: "APIDataCaching") && (filterValue == false) {
                                if Storage.fileExists("getContentList\(params["permalink"] ?? "")\(offsetInt)\(params["lang_code"] ?? "").json", in: .caches) {
                                    let data = Storage.retrieve("getContentList\(params["permalink"] ?? "")\(offsetInt)\(params["lang_code"] ?? "").json", from: .caches, as: Data())
                                    var jsonData = try JSONDecoder().decode([ContentX].self, from: data)
                                    
                                    jsonData.append(contentsOf: titles)
                                    Storage.remove("getContentList\(params["permalink"] ?? "")\(offsetInt)\(params["lang_code"] ?? "").json", from: .caches)
                                    let dataX = try JSONEncoder().encode(jsonData)
                                    Storage.addObject(dataX, to: .caches, as: "getContentList\(params["permalink"] ?? "")\(params["offset"] ?? "1")\(params["lang_code"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                                }
                                else {
                                    
                                    let data = try JSONEncoder().encode(titles)
                                    Storage.addObject(data, to: .caches, as: "getContentList\(params["permalink"] ?? "")\(params["offset"] ?? "1")\(params["lang_code"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                                }
                            }
                            UserDefaults.standard.set(Int(params["offset"] ?? ""), forKey: "getContentList\(params["permalink"] ?? "")\(params["lang_code"] ?? "")")
                            postCompleted(true, "Data Received",titles,myBoard.count)//itemCount
                            
                            titles.removeAll()
                        }
                        else {
                            postCompleted(false, "Authentication Failure", [ContentX](),item_count)
                        }
                    }
                }
                catch let error{
                    print(error)
                }
            })
            
            task.resume()
        }
    }
    
    
    //MARK: - contentDetailsFunction by DetailsPage and EpisodeDetailsSingle
    
    func contentDetailsFunctionOffline(data: Data, permaLink: String, langCode: String, userId: String) -> (Bool, String, [ContentDetails], String, String) {
        
//        do {
//            let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
//
//            if let parseJSON = json {
//                if let success = parseJSON["code"] as? NSNumber {
//
//                    if success == 200{
//
//                        let exp = parseJSON["epDetails"] as? NSDictionary
//                        var seasons:[String] = [String]()
//                        contentDetails = [ContentDetails]()
//                        if (exp?["total_series"] as? String) != nil
//                        {
//                            if (exp?["series_number"] as? String) != nil{
//                                let myArrayString = exp?["series_number"] as? String
//                                if (myArrayString?.contains(","))!{
//                                    let myArray = myArrayString?.components(separatedBy: ",")
//                                    seasons = myArray!
//                                }
//                                else{
//                                    var array = [String]()
//                                    array.append(myArrayString!)
//                                    seasons.append(myArrayString!)
//                                }
//                            }
//                            else{
//                                seasons = [String]()
//                            }
//                        }
//                        else
//                        {
//                            seasons = [String]()
//                        }
//                        self.rating = parseJSON["rating"] as? String ?? ""
//                        self.reviews = parseJSON["review"] as? String ?? ""
//
//                        let myBoard: NSDictionary = parseJSON["movie"] as! NSDictionary
//                        let name = myBoard["name"] as? String ?? ""
//                        let full_movie = myBoard["full_movie"] as? String ?? ""
//                        let video_resolution = myBoard["video_resolution"] as? String ?? ""
//                        let perm = myBoard["permalink"] as? String ?? ""
//                        var genre:String
//                        if let directo = myBoard["genre"] as? String
//                        {
//                            genre = directo
//                            var genSt = genre.replacingOccurrences(of: "[", with: "", options: NSString.CompareOptions.literal, range: nil)
//                            genSt = genSt.replacingOccurrences(of: "]", with: "", options: NSString.CompareOptions.literal, range: nil)
//                            genSt = genSt.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
//                            genre = genSt
//
//                        }
//                        else
//                        {
//                            genre = ""
//                        }
//                        let director = myBoard["director"] as? String ?? ""
//                        let trailerUrl = myBoard["trailerUrl"] as? String ?? ""
//                        let favourite_status = myBoard["is_favorite"] as? Int ?? 0
//                        let movieUrlForTv = myBoard["movieUrlForTv"] as? String ?? ""
//                        var censor_rating:String
//                        if let censor_ratin = myBoard["censor_rating"] as? String
//                        {
//                            censor_rating = censor_ratin
//                            var genSt = censor_rating.replacingOccurrences(of: "[", with: "", options: NSString.CompareOptions.literal, range: nil)
//                            genSt = genSt.replacingOccurrences(of: "]", with: "", options: NSString.CompareOptions.literal, range: nil)
//                            genSt = genSt.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
//                            censor_rating = genSt
//                        }
//                        else {
//                            censor_rating = ""
//                        }
//                        let id = myBoard["id"] as? String ?? ""
//                        let story = myBoard["story"] as? String ?? ""
//                        let releaseDate = myBoard["release_date"] as? String ?? ""
//                        let video_duration = myBoard["video_duration"] as? String ?? ""
//                        self.is_converted = myBoard["is_converted"] as? String ?? "0"
//                        //let bannerImage = myBoard["banner"] as? String ?? ""
//                        //let details = myBoard["epDetails"] as? String ?? ""
//                        let movieURL = myBoard["movieUrl"] as? String ?? ""
//                        let dispImage = myBoard["poster"] as? String ?? ""
//                        let banner = myBoard["banner"] as? String ?? ""
//                        let movieId = myBoard["muvi_uniq_id"] as? String ?? ""
//                        //let ppvMovieId = myBoard["muvi_uniq_id"] as? String ?? ""
//                        let content_types_id = myBoard["content_types_id"] as? String ?? ""
//                        let movie_stream_id = myBoard["movie_stream_id"] as? String ?? ""
//                        let movie_stream_uniq_id = myBoard["movie_stream_uniq_id"] as? String ?? ""
//                        self.isFreeContent = myBoard["isFreeContent"] as? Int ?? 0
//                        let trailer_status = myBoard["trailer_status"] as? Int ?? 0
//                        let download_status = parseJSON["is_download_available"] as? Int ?? 0
//                        let is_media_published = parseJSON["is_media_published"] as? Int ?? 1
//                        let isFollowStatus = parseJSON["isFollowed"] as? Int ?? 0
//                        UserDefaults.standard.set(isFollowStatus, forKey: "FollowStatusForMultiPart\(id)")
//                        var isPPV:Bool! = false
//                        var isAdv:Bool! = false
//
//                        if (myBoard["is_ppv"] as? Int) != nil
//                        {
//                            if myBoard["is_ppv"] as? Int == 1
//                            {
//                                isPPV = true
//                            }
//                            else
//                            {
//                                isPPV = false
//                            }
//                        }
//
//                        if (myBoard["is_advance"] as? Int) != nil
//                        {
//                            if myBoard["is_advance"] as? Int == 1
//                            {
//                                isAdv = true
//                            }
//                            else
//                            {
//                                isAdv = false
//                            }
//                        }
//                        let is_episode  = parseJSON["is_episode"] as? Int ?? 0
//                        var castDetail:[String] = [String]()
//
//                        if let d = myBoard["cast_detail"] as? NSArray
//                        {
//                            castDetail = [String]()
//                            for index:Int in 0  ..< d.count {
//                                let mu: NSDictionary = d[index] as! NSDictionary
//                                castDetail.append(mu["celeb_name"] as! String)
//                            }
//                        }
//                        else
//                        {
//                            castDetail = [String]()
//                        }
//                        var _:String
//
//                        self.appD.ppvPlanList = [String]()
//                        self.appD.ppvPlanPriceList = [String]()
//
//
//                        let ppvPlan: PPVPlanListModel!
//                        let ppvPlanUn: PPVPlanListModel!
//
//                        if isPPV{
//
//                            self.appD.unsubscribedPPVPlans.removeAll()
//                            self.appD.subscribedPPVPlans.removeAll()
//
//                            let  ppvPricingTable: NSDictionary = parseJSON["ppv_pricing"] as? NSDictionary ?? NSDictionary()
//                            let externalId = parseJSON["external_product_id"] as? String ?? ""
//
//                            let ppv_id = ppvPricingTable["id"] as? String ?? "0"
//                            //                        let ppv_title = ppvPricingTable["title"] as? String ?? ""
//                            let pricing_id = ppvPricingTable["pricing_id"] as? String ?? ""
//                            let pricing_Subscribed = ppvPricingTable["price_for_subscribed"] as? String ?? "0.0"
//                            let pricing_unSubscribed = ppvPricingTable["price_for_unsubscribed"] as? String ?? "0.0"
//
//                            let  currencyTable: NSDictionary = parseJSON["currency"] as? NSDictionary ?? NSDictionary()
//                            let currency_id = currencyTable["id"] as? String ?? ""
//                            let country_code = currencyTable["country_code"] as? String ?? "US"
//                            let currency_code = currencyTable["code"] as? String ?? "USD"
//                            let currency_title = currencyTable["title"] as? String ?? "$"
//                            let currency_symbol = currencyTable["symbol"] as? String ?? "$"
//                            let iso_num = currencyTable["iso_num"] as? String ?? "0"
//                            let is_zero_decimal = currencyTable["is_zero_decimal"] as? String ?? "0"
//
//
//                            ppvPlan = PPVPlanListModel(id: ppv_id, title: name, pricing_id: pricing_id, price_for_content: pricing_Subscribed, is_show: 0, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_sub" : "")
//
//                            self.appD.subscribedPPVPlans.append(ppvPlan)
//
//                            ppvPlanUn = PPVPlanListModel(id: ppv_id, title: name, pricing_id: pricing_id, price_for_content: pricing_unSubscribed, is_show: 0, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_unsub" : "")
//
//                            self.appD.unsubscribedPPVPlans.append(ppvPlanUn)
//                        }
//
//
//                        let movie:ContentDetails = ContentDetails(name: name, full_movie: full_movie, video_resolution: video_resolution, permalink:perm, genre: genre, release_date: releaseDate, censor_rating: censor_rating, story: story, video_duration: video_duration, actor: "", director: director, cast_detail: castDetail, trailerUrl: trailerUrl, movieUrlForTv: movieUrlForTv, movieUrl: movieURL, resolution: "", banner: banner, poster: dispImage, content_types_id:content_types_id,seasons: seasons,isPPV:isPPV,isADV:isAdv,muvi_uniq_id:movieId,freecontent:self.isFreeContent,movie_stream_uniq_id:movie_stream_uniq_id,is_episode:String(is_episode), favourite_status: favourite_status,rating:self.rating, reviews: self.reviews,id:id, is_converted: self.is_converted,trailer_status: trailer_status,download_status: download_status,isFollowStatus:isFollowStatus,subscribedPPVPlans:  self.appD.subscribedPPVPlans, unsubscribedPPVPlans: self.appD.unsubscribedPPVPlans, movie_stream_id: movie_stream_id,is_media_published :is_media_published)
//
//                        contentDetails.append(movie)
//                    }
//                    else if success == 414
//                    {
//                        return(false, "Invalid Content",[ContentDetails](),"","")
//                    }
//                    else{
//                        return(false, "Failure",[ContentDetails](),"","")
//                    }
//
//                    let x = try JSONEncoder().encode(contentDetails)
//                    if UserDefaults.standard.bool(forKey: "APIDataCaching") {
//                        let jsonFileName = "getContentDetails\(permaLink)\(langCode)\(userId).json"
//                        Storage.addObject(x, to: .caches, as: "getContentDetails\(permaLink)\(langCode)\(userId).json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
//                        UserDefaults.standard.set(jsonFileName, forKey: "getContentDetailsJsonFile")
//
//                    }
//                    return(true, "Data Received",contentDetails, self.rating, self.reviews)
//                }
//                return(false, "Error",[ContentDetails](),"","")
//            }
//            else {
//                return(false, "Error",[ContentDetails](),"","")
//            }
//        }
//        catch {
//            return(false, "Error",[ContentDetails](),"","")
//        }
        return(false, "Error",[ContentDetails](),"","")
    }
    
    func contentDetailsFunction(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[ContentDetails],_ rating:String,_ reviews:String) -> ())
    {
        if Storage.fileExists("getContentDetails\(params["permalink"] ?? "")\(params["lang_code"] ?? "")\(params["user_id"] ?? "").json", in: .caches) {
            let data = Storage.retrieve("getContentDetails\(params["permalink"] ?? "")\(params["lang_code"] ?? "")\(params["user_id"] ?? "").json", from: .caches, as: Data())
            let parseJSON = try! JSONDecoder().decode([ContentDetails].self, from: data)
            
            /// Please use PPV inApp purchase code after this line.
            self.rating = parseJSON[0].rating ?? ""
            self.reviews = parseJSON[0].reviews ?? ""
//            self.appD.subscribedPPVPlans = parseJSON[parseJSON.count - 1].subscribedPPVPlans
//            self.appD.unsubscribedPPVPlans = parseJSON[parseJSON.count - 1].unsubscribedPPVPlans
            print(self.reviews)
            postCompleted(true, "Data", parseJSON, self.rating, self.reviews)
            
        }
        else {
            var request = URLRequest(url: URL(string: url)!)
            let session = URLSession.shared
            request.httpMethod = "POST"
            //request.setValue(params["permalink"], forHTTPHeaderField: "permalink")
            request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
            request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
            request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
            request.setValue("3", forHTTPHeaderField: "device_type")
            var userId:String = ""
            
            if let con = UserDefaults.standard.string(forKey: "id")
            {
                userId = con
            }
            request.setValue(userId, forHTTPHeaderField: "user_id")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            /*  let jsonParameter: [String: Any] = ["permalink": params["permalink"] ?? "",
             "authToken":params["authToken"] ?? "",
             "user_id":userId,
             "lang_code":params["lang_code"] ?? ""]
             do {
             request.httpBody = try JSONSerialization.data(withJSONObject: jsonParameter)
             } catch let error {
             
             print(error.localizedDescription)
             
             }*/
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                
                guard let data = data else {
                    postCompleted(false, "Error",[ContentDetails](),"","")
                    return
                }
                
                let dataArray = self.contentDetailsFunctionOffline(data: data, permaLink: params["permalink"] ?? "", langCode: params["lang_code"] ?? "", userId: params["user_id"] ?? "")
                postCompleted(dataArray.0, dataArray.1, dataArray.2, dataArray.3, dataArray.4)
            })
            task.resume()
        }
    }
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called by   EpisodeDetailsSingle and EpisodeDetailsViewController for getting episodelists..
     */
    //MARK: - getListEpisode by EpisodeDetailsSingle and EpisodeDetailsViewController
//    var episodeTask : URLSessionDataTask!
//    var episodeSession = URLSession.shared
    func getListEpisode(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[EpisodeDetails],_ itemCount:Int) -> ()) {
        let serialNo = UserDefaults.standard.bool(forKey: "isSerialNumber")
//        if self.episodeTask != nil{
//            if self.episodeTask.state == URLSessionTask.State.running
//            {
//                episodeSession.invalidateAndCancel()
//                self.episodeTask.cancel()
//            }
//        }
//        var episodeTiles = [EpisodeDetails]()
//        let item_count:Int = 0
//        var request = URLRequest(url: URL(string: url)!)
//        request.cachePolicy = .reloadIgnoringLocalCacheData
//        let episodeSession = URLSession.shared
//        if self.appD.aodEpisodeDetails{
//
//            request.httpMethod = "GET"
//            for index:Int in 0  ..< params.keys.count {
//                request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
//            }
//            //request.setValue(params["series_number"], forHTTPHeaderField: "series_number")
//            request.setValue("3", forHTTPHeaderField: "device_type")
//            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
//            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//        }else{
//            _ = [EpisodeDetails]()
//
//            request.httpMethod = "GET"
//            for index:Int in 0  ..< params.keys.count {
//                print("\(Array(params.keys)[index]) => \(params[Array(params.keys)[index]])")
//                request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
//            }
//            request.setValue("3", forHTTPHeaderField: "device_type")
//            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
//            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//        }
//        let episodeTask = episodeSession.dataTask(with: request, completionHandler: {data, response, error -> Void in
//            guard let data = data else {
//                print("Episode Error: \(error)")
//                postCompleted(false, "Error",[EpisodeDetails](),item_count)
//                return
//            }
//            var json:NSDictionary!
//            do {
//                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
//
//                if let parseJSON = json {
//                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
//                    if let success = parseJSON["code"] as? NSNumber {
//
//                        if success == 200{
//                            var itemCount:Int
//
//                            var is_pp:Bool = false
//                            var is_ad:Bool = false
//                            self.episodeTiles.removeAll()
//                            let stringNumber:String = parseJSON["item_count"] as? String ?? "0"
//                            itemCount = Int(stringNumber)!
//                            let name = parseJSON["name"] as? String ?? ""
//                            if let is_ppv = parseJSON["is_ppv"] as? Int
//                            {
//                                if is_ppv == 1
//                                {
//                                    is_pp = true
//                                }
//                                else
//                                {
//                                    is_pp = false
//                                }
//                            }
//                            if let is_adv = parseJSON["is_ppv"] as? Int
//                            {
//                                if is_adv == 1
//                                {
//                                    is_ad = true
//                                }
//                                else
//                                {
//                                    is_ad = false
//                                }
//                            }
//                            self.muvi_uniq_id = parseJSON["muvi_uniq_id"] as? String ?? ""
//                            let myBoard: NSArray = parseJSON["episode"] as! NSArray
//
//                            for index:Int in 0  ..< myBoard.count {
//
//
//
//                                let json = myBoard[index] as! NSDictionary
//                                self.movie_stream_uniq_id = json["movie_stream_uniq_id"] as? String ?? ""
//                                let movie_stream_id = json["id"] as? String ?? ""
//                                self.series_number = json["series_number"] as? String ?? ""
//                                self.episode_number = json["episode_number"] as? String ?? ""
//                                self.full_movie = json["full_movie"] as? String ?? ""
//                                self.episode_title = json["episode_title"] as? String ?? ""
//                                self.episode_date = json["episode_date"] as? String ?? ""
//                                self.episode_story = json["episode_story"] as? String ?? ""
//                                self.video_url = json["video_url"] as? String ?? ""
//                                self.video_duration = json["video_duration"] as? String ?? ""
//                                let is_converted = json["is_converted"] as? String ?? ""
//                                self.embeddedUrl = json["embeddedUrl"] as? String ?? ""
//                                self.poster_url = json["poster_url"] as? String ?? ""
//                                self.isFreeContent = json["is_free"] as? Int ?? 0
//                                let download_status = json["is_download_available"] as? Int ?? 0
//                                let is_media_published = json["is_media_published"] as? Int ?? 1
//                                let episodeArrayModel:EpisodeDetails = EpisodeDetails(name: name, permalink: "", full_movie: self.full_movie, episode_title: self.episode_title, episode_date: self.episode_date, episode_story: self.episode_story, video_url: self.video_url, video_duration: self.video_duration, poster_url: self.poster_url,movie_stream_uniq_id:self.movie_stream_uniq_id,movie_stream_id : movie_stream_id,is_ppv:is_pp,is_adv:is_ad,series_number:self.series_number,episode_number:self.episode_number,is_free:self.isFreeContent,download_status:download_status,is_converted: is_converted,is_media_published: is_media_published)
//
//                                episodeTiles.append(episodeArrayModel)
//                            }
//
//
//                            if is_pp{
//
//                                self.appD.unsubscribedPPVPlans.removeAll()
//                                self.appD.subscribedPPVPlans.removeAll()
//
//                                let  ppvPricingTable: NSDictionary = parseJSON["ppv_pricing"] as? NSDictionary ?? NSDictionary()
//                                let externalId = parseJSON["external_product_id"] as? String ?? ""
//                                let show_ppv_id = ppvPricingTable["id"] as? String ?? "0"
//                                let show_ppv_title = "Show"
//                                let show_pricing_id = ppvPricingTable["pricing_id"] as? String ?? ""
//                                let show_pricing_Subscribed = ppvPricingTable["show_subscribed"] as? String ?? "0.0"
//                                let show_pricing_unSubscribed = ppvPricingTable["show_unsubscribed"] as? String ?? "0.0"
//                                let is_show = ppvPricingTable["is_show"] as? Int ?? 0
//
//                                let season_ppv_id = ppvPricingTable["id"] as? String ?? "0"
//                                let season_ppv_title = "Season"
//                                let season_pricing_id = ppvPricingTable["pricing_id"] as? String ?? ""
//                                let season_pricing_Subscribed = ppvPricingTable["season_subscribed"] as? String ?? "0.0"
//                                let season_pricing_unSubscribed = ppvPricingTable["season_unsubscribed"] as? String ?? "0.0"
//                                let is_season = ppvPricingTable["is_season"] as? Int ?? 0
//
//                                let episode_ppv_id = ppvPricingTable["id"] as? String ?? "0"
//                                let episode_ppv_title = "Episode"
//                                let episode_pricing_id = ppvPricingTable["pricing_id"] as? String ?? ""
//                                let episode_pricing_Subscribed = ppvPricingTable["episode_subscribed"] as? String ?? "0.0"
//                                let episode_pricing_unSubscribed = ppvPricingTable["episode_unsubscribed"] as? String ?? "0.0"
//                                let isEpisode = ppvPricingTable["is_episode"] as? Int ?? 0
//
//                                let  currencyTable: NSDictionary = parseJSON["currency"] as? NSDictionary ?? NSDictionary()
//                                let currency_id = currencyTable["id"] as? String ?? ""
//                                let country_code = currencyTable["country_code"] as? String ?? "US"
//                                let currency_code = currencyTable["code"] as? String ?? "USD"
//                                let currency_title = currencyTable["title"] as? String ?? "$"
//                                let currency_symbol = currencyTable["symbol"] as? String ?? "$"
//                                let iso_num = currencyTable["iso_num"] as? String ?? "0"
//                                let is_zero_decimal = currencyTable["is_zero_decimal"] as? String ?? "0"
//
//                                //                            if (UserDefaults.standard.integer(forKey: "subscribed") == 1){
//                                if is_show == 1{
//                                    let show_ppvPlan = PPVPlanListModel(id: show_ppv_id, title: show_ppv_title, pricing_id: show_pricing_id, price_for_content: show_pricing_Subscribed, is_show: is_show, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_show_sub":"")
//                                    //_sub_show
//                                    self.appD.subscribedPPVPlans.append(show_ppvPlan)
//
//                                    let show_ppvPlan_unscribe = PPVPlanListModel(id: show_ppv_id, title: show_ppv_title, pricing_id: show_pricing_id, price_for_content: show_pricing_unSubscribed, is_show: is_show, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_show_unsub":"")
//                                    //_unsub_show
//                                    self.appD.unsubscribedPPVPlans.append(show_ppvPlan_unscribe)
//                                }
//                                if is_season == 1{
//                                    let season_ppvPlan = PPVPlanListModel(id: season_ppv_id, title: season_ppv_title, pricing_id: season_pricing_id, price_for_content: season_pricing_Subscribed, is_show: is_season, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_season_sub" : "")
//                                    //_sub_season
//                                    self.appD.subscribedPPVPlans.append(season_ppvPlan)
//
//                                    let season_ppvPlan_unscribe = PPVPlanListModel(id: season_ppv_id, title: season_ppv_title, pricing_id: season_pricing_id, price_for_content: season_pricing_unSubscribed, is_show: is_season, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_season_unsub":"")
//                                    //_unsub_season
//                                    self.appD.unsubscribedPPVPlans.append(season_ppvPlan_unscribe)
//                                }
//                                if isEpisode == 1{
//                                    let episode_ppvPlan = PPVPlanListModel(id: episode_ppv_id, title: episode_ppv_title, pricing_id: episode_pricing_id, price_for_content: episode_pricing_Subscribed, is_show: isEpisode, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_episode_sub":"")
//                                    //_sub_episode
//                                    self.appD.subscribedPPVPlans.append(episode_ppvPlan)
//
//                                    let episode_ppvPlan_unscribe = PPVPlanListModel(id: episode_ppv_id, title: episode_ppv_title, pricing_id: episode_pricing_id, price_for_content: episode_pricing_unSubscribed, is_show: isEpisode, currency_id: currency_id, country_code: country_code, currency_code: currency_code, currency_title: currency_title, currency_symbol: currency_symbol, iso_num: iso_num, is_zero_decimal: is_zero_decimal, isSelected: false, isActive: (UserDefaults.standard.string(forKey: "subscribed") == "true"),externalProductId:externalId != "" ? externalId + "_episode_unsub":"")
//                                    //_unsub_episode
//                                    self.appD.unsubscribedPPVPlans.append(episode_ppvPlan_unscribe)
//                                }
//                            }
//                            else{
//
//                            }
//
//                            let offsetInt = (Int(params["offset"]!) ?? 1) - 1
//
//                            if ( UserDefaults.standard.bool(forKey: "APIDataCaching") && serialNo == true ){
//
//                                if Storage.fileExists("episodeDetails\(params["permalink"] ?? "")\(params["series_number"] ?? "")\(offsetInt)\(params["lang_code"] ?? "").json", in: .caches) {
//                                    let data = Storage.retrieve("episodeDetails\(params["permalink"] ?? "")\(params["series_number"] ?? "")\(offsetInt)\(params["lang_code"] ?? "").json", from: .caches, as: Data())
//                                    var jsonData = try JSONDecoder().decode([EpisodeDetails].self, from: data)
//                                    jsonData.append(contentsOf: episodeTiles)
//                                    Storage.remove("episodeDetails\(params["permalink"] ?? "")\(params["series_number"] ?? "")\(offsetInt)\(params["lang_code"] ?? "").json", from: .caches)
//                                    let dataX = try JSONEncoder().encode(jsonData)
//                                    Storage.addObject(dataX, to: .caches, as: "episodeDetails\(params["permalink"] ?? "")\(params["series_number"] ?? "")\(params["offset"] ?? "")\(params["lang_code"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
//                                }
//                                else {
//
//                                    let data = try JSONEncoder().encode(episodeTiles)
//                                    Storage.addObject(data, to: .caches, as: "episodeDetails\(params["permalink"] ?? "")\(params["series_number"] ?? "")\(params["offset"] ?? "")\(params["lang_code"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
//                                }
//                                UserDefaults.standard.set(Int(params["offset"] ?? "1"), forKey: "episodeDetails\(params["permalink"] ?? "")\(params["lang_code"] ?? "")")
//                                let totalEpisodesKey = "episodeDetails\(params["permalink"] ?? "")\(params["series_number"] ?? "")\(params["offset"] ?? "")\(params["lang_code"] ?? "")"
//                                UserDefaults.standard.set(itemCount, forKey: totalEpisodesKey)
//                            }
//
//
//                            postCompleted(true, "Data Received",episodeTiles,itemCount)
//                            self.episodeTiles.removeAll()
//                        }
//                        else{
//                            postCompleted(false, "Authentication Failure",[EpisodeDetails](),item_count)
//                        }
//                    }
//                    return
//                }
//                else {
//
//                    postCompleted(false, "Error",[EpisodeDetails](),item_count)
//                }
//            }
//            catch {
//                postCompleted(false, "Error",[EpisodeDetails](),item_count)
//            }
//        })
//        episodeTask.resume()
        
    }
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called by   MenuViewControllers for getting genrelist..
     */
    
    //MARK: - getGenreList by MenuViewControllers
    func getGenreList(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String, _ genre:[String]) -> ()) {
        
        if  Storage.fileExists("getGenreList\(params["lang_code"] ?? "").json", in: .caches) {
            postCompleted(true, "Data Received", UserDefaults.standard.array(forKey: "GenreLists") as! [String])
        }
        else {
            
            var request = URLRequest(url: URL(string: url)!)
            let session = URLSession.shared
            request.httpMethod = "POST"
            request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
            request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    postCompleted(false, "Error", [String]())
                    return
                }
                do {
                    //json =  try! JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                    let parseJSON = try JSONDecoder().decode(GenreListModel.self, from: data)
                    if let success = parseJSON.status {
                        if success == "Error"{
                            postCompleted(false, "Authentication Failure",[String]())
                        }
                        else
                        {
                            guard let myBoard = parseJSON.genre_list else {
                                return
                            }
                            let data = try JSONEncoder().encode(myBoard)
                            if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                                Storage.addObject(data, to: .caches, as: "getGenreList\(params["lang_code"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                            }
                            UserDefaults.standard.set(myBoard, forKey: "GenreLists")
                            postCompleted(true, "Data Come" ,myBoard)
                        }
                    }
                }
                catch {
                    postCompleted(false, "Authentication Failure",[String]())
                }
                
            })
            task.resume()
        }
    }
    
    /// langTextPost : For posting LanguagePost as postMethodology
    /// - Parameter params: Allows Dictionary Values
    /// - Parameter url: Allows String Url
    /// - Parameter postCompleted: Returning response as _succeeded and _msg
    /// - Returns: Void
    func langTextPost(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        var _: NSError?
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success == 418)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            
                            let myBoard: NSDictionary = parseJSON["translation"] as? NSDictionary ?? NSDictionary()
                            
                            let defaults = UserDefaults.standard
                            defaults.setValue(myBoard["planpage_title"] as? String ?? "Select Your Plan", forKeyPath: "planpage_title")
                            //select_plan ppv_plan_unsubscribed ppv_plan_subscribed
                            defaults.setValue(myBoard["ppv_plan_unsubscribed"] as? String ?? "PPV Plan Unsubscribed", forKeyPath: "ppv_plan_unsubscribed")
                            defaults.setValue(myBoard["ppv_plan_subscribed"] as? String ?? "PPV Plan Subscribed", forKeyPath: "ppv_plan_subscribed")
                            defaults.setValue(myBoard["select_plan"] as? String ?? "Select Your Plan", forKeyPath: "select_plan")
                            defaults.setValue(myBoard["btn_skip"] as? String ?? "Skip", forKeyPath: "btn_skip")
                            defaults.setValue(myBoard["buy_now"] as? String ?? "Buy now", forKeyPath: "buy_now")
                            defaults.setValue(myBoard["btn_play"] as? String ?? "Play", forKeyPath: "btn_play")
                            defaults.setValue(myBoard["logged_in_as"] as? String ?? "Logged in as", forKeyPath: "logged_in_as")
                            defaults.setValue(myBoard["no_plan_list"] as? String ?? "No plan to show", forKeyPath: "no_plan_list")
                            
                            defaults.setValue(myBoard["banner_login"] as? String ?? "You have already Logged In. Log out if you want to Log-In with different account", forKeyPath: "banner_login")
                            defaults.setValue(myBoard["banner_register"] as? String ?? "You have already Logged In . Please Log out before Registering", forKeyPath: "banner_register")
                            defaults.setValue(myBoard["banner_subscription"] as? String ?? "You have already subscribed", forKeyPath: "banner_subscription")
                            
                            defaults.setValue(myBoard["added_to_fav"] as? String, forKeyPath: "added_to_fav")
                            defaults.setValue(myBoard["view_less"] as? String, forKeyPath: "view_less")
                            defaults.setValue(myBoard["submit_rating"] as? String, forKeyPath: "submit_rating")
                            defaults.setValue(myBoard["enter_review_here"] as? String, forKeyPath: "enter_review_here")
                            defaults.setValue(myBoard["need_login_to_review"] as? String, forKeyPath: "need_login_to_review")
                            defaults.setValue(myBoard["purchase"] as? String, forKeyPath: "purchase")
                            //continue_as_a_guest_user
                            defaults.setValue(myBoard["continue_as_a_guest_user"] as? String, forKeyPath: "continue_as_a_guest_user")
                            defaults.setValue(myBoard["account_info"] as? String, forKeyPath: "account_info")
                            defaults.setValue(myBoard["manage_device"] as? String ?? "Manage Devices", forKeyPath: "manage_device")
                            defaults.setValue(myBoard["already_member"] as? String, forKeyPath: "already_member")
                            if let c = myBoard["exceed_no_devices"] as? String{
                                defaults.setValue(c, forKeyPath: "exceed_no_devices")
                            }
                            //videos
                            defaults.setValue(myBoard["videos"] as? String ?? "videos", forKeyPath: "videos")
                            defaults.setValue(myBoard["watch_history_cleared"] as? String ?? "Watch history data has been cleared", forKeyPath: "watch_history_cleared")
                            //video_not_published
                            defaults.setValue(myBoard["video_not_published"] as? String, forKeyPath: "video_not_published")
                            defaults.setValue(myBoard["already_registered"] as? String, forKeyPath: "already_registered")
                            defaults.setValue(myBoard["your_device"] as? String, forKeyPath: "your_device")
                            defaults.setValue(myBoard["deregister"] as? String, forKeyPath: "deregister")
                            defaults.setValue(myBoard["remove_device_request_succ"] as? String, forKeyPath: "remove_device_request_succ")
                            
                            defaults.setValue(myBoard["add_a_review"] as? String, forKeyPath: "add_a_review")
                            defaults.setValue(myBoard["reviews"] as? String, forKeyPath: "reviews")
                            
                            defaults.setValue(myBoard["cast_crew_details"] as? String, forKeyPath: "cast_crew_details")
                            
                            defaults.setValue(myBoard["filmography"] as? String, forKeyPath: "filmography")
                            
                            defaults.setValue(myBoard["account_detail"] as? String, forKeyPath: "account_detail")
                            
                            defaults.setValue(myBoard["action"] as? String, forKeyPath: "action")
                            defaults.setValue(myBoard["activate"] as? String, forKeyPath: "activate")
                            defaults.setValue(myBoard["actors"] as? String, forKeyPath: "actors")
                            //contents
                            defaults.setValue(myBoard["contents"] as? String, forKeyPath: "contents")
                            
                            defaults.setValue(myBoard["apartment_suite"] as? String, forKeyPath: "apartment_suite")
                            defaults.setValue(myBoard["back"] as? String, forKeyPath: "back")
                            defaults.setValue(myBoard["chk_over_18"] as? String, forKeyPath: "chk_over_18")
                            defaults.setValue(myBoard["watch_now"] as? String, forKeyPath: "watch_now")
                            defaults.setValue(myBoard["view_trailer"] as? String, forKeyPath: "view_trailer")
                            
                            defaults.setValue(myBoard["cast"] as? String, forKeyPath: "cast")
                            
                            defaults.setValue(myBoard["cast_details"] as? String, forKeyPath: "cast_details")
                            
                            defaults.setValue(myBoard["censor_rating"] as? String, forKeyPath: "censor_rating")
                            
                            defaults.setValue(myBoard["change_your_picture"] as? String, forKeyPath: "change_your_picture")
                            
                            defaults.setValue(myBoard["text_choose_password"] as? String, forKeyPath: "text_choose_password")
                            
                            defaults.setValue(myBoard["confirm_password"] as? String, forKeyPath: "confirm_password")
                            defaults.setValue(myBoard["change_password"] as? String, forKeyPath: "change_password")
                            defaults.setValue(myBoard["contact_info"] as? String, forKeyPath: "contact_info")
                            defaults.setValue(myBoard["contact_us"] as? String, forKeyPath: "contact_us")
                            defaults.setValue(myBoard["content_available_from"] as? String, forKeyPath: "content_available_from")
                            
                            
                            defaults.setValue(myBoard["resume_watching"] as? String, forKeyPath: "resume_watching")
                            defaults.setValue(myBoard["resume"] as? String, forKeyPath: "resume")
                            defaults.setValue(myBoard["director"] as? String, forKeyPath: "director")
                            
                            defaults.setValue(myBoard["date"] as? String, forKeyPath: "date")
                            //size_of
                            defaults.setValue(myBoard["day"] as? String, forKeyPath: "day")
                            //verify
                            
                            defaults.setValue(myBoard["description"] as? String, forKeyPath: "description")
                            defaults.setValue(myBoard["no_downloaded_videos_available"] as? String, forKeyPath: "no_downloaded_videos_available")
                            defaults.setValue(myBoard["details"] as? String, forKeyPath: "details")
                            defaults.setValue(myBoard["dont_have_account"] as? String, forKeyPath: "dont_have_account")
                            defaults.setValue(myBoard["directors"] as? String, forKeyPath: "directors")
                            
                            defaults.setValue(myBoard["duration"] as? String, forKeyPath: "duration")
                            //defaults.setValue(myBoard["related_movies"] as? String, forKeyPath: "related_movies")
                            //defaults.setValue(myBoard["related_audios"] as? String, forKeyPath: "related_audios")
                            defaults.setValue(myBoard["episodes"] as? String, forKeyPath: "episodes")
                            defaults.setValue(myBoard["view_details"] as? String, forKeyPath: "view_details")
                            defaults.setValue(myBoard["edit_btn"] as? String, forKeyPath: "edit_btn")
                            defaults.setValue(myBoard["size_of"] as? String ?? "Size Of", forKeyPath: "size_of")
                            //verify
                            defaults.setValue(myBoard["verify"] as? String ?? "Verify", forKeyPath: "verify")
                            //verify_from_email
                            defaults.setValue(myBoard["verify_from_email"] as? String ?? "Thank You! An email has been sent to your email address with an activation link. Please activate your account in order to continue.", forKeyPath: "verify_from_email")
                            defaults.setValue(myBoard["no_video_avaialable"] as? String ?? "No details available", forKeyPath: "no_video_avaialable")
                            let con = myBoard["email"] as? String
                            if  con == ""
                            {
                                defaults.setValue("email", forKeyPath: "email")
                            }
                            else
                            {
                                defaults.setValue(myBoard["email"] as? String, forKeyPath: "email")
                            }
                            defaults.setValue(myBoard["email_exists"] as? String, forKeyPath: "email_exists")
                            
                            
                            let ed = myBoard["email_does_not_exist"] as? String
                            if  ed == ""
                            {
                                defaults.setValue("Email does not exist. Please enter correct email.", forKeyPath: "email_does_not_exist")
                            }
                            else
                            {
                                defaults.setValue(myBoard["email_does_not_exist"] as? String, forKeyPath: "email_does_not_exist")
                            }
                            
                            //btn_submit
                            
                            
                            let sub = myBoard["btn_submit"] as? String
                            if  sub == ""
                            {
                                defaults.setValue("Submit", forKeyPath: "btn_submit")
                                
                            }
                            else
                            {
                                defaults.setValue(myBoard["btn_submit"] as? String, forKeyPath: "btn_submit")
                                
                            }
                            //btn_post_review
                            defaults.setValue(myBoard["btn_post_review"] as? String ?? "Post Review", forKeyPath: "btn_post_review")
                            defaults.setValue(myBoard["email_exists_us"] as? String, forKeyPath: "email_exists_us")
                            defaults.setValue(myBoard["ensure_before_review"] as? String, forKeyPath: "ensure_before_review")
                            defaults.setValue(myBoard["ensure_enter_email"] as? String, forKeyPath: "ensure_enter_email")
                            
                            defaults.setValue(myBoard["text_new_password"] as? String, forKeyPath: "text_new_password")
                            defaults.setValue(myBoard["text_comment_placeholder"] as? String, forKeyPath: "text_comment_placeholder")
                            defaults.setValue(myBoard["text_email_placeholder"] as? String, forKeyPath: "text_email_placeholder")
                            
                            defaults.setValue(myBoard["text_name_placeholder"] as? String, forKeyPath: "text_name_placeholder")
                            defaults.setValue(myBoard["text_message_placeholder"] as? String, forKeyPath: "text_message_placeholder")
                            
                            
                            
                            let enteremail = myBoard["text_email"] as? String
                            if  enteremail == ""
                            {
                                defaults.setValue("Enter your Email Address", forKeyPath: "text_email")
                                print("EnterEmail:-\("Enter your Email Address")")
                            }
                            else
                            {
                                defaults.setValue(myBoard["text_email"] as? String, forKeyPath: "text_email")
                                print("Enteremail:-\(String(describing: myBoard["text_email"] as? String))")
                            }
                            
                            
                            
                            let tp = myBoard["text_password"] as? String
                            if  tp == ""
                            {
                                defaults.setValue("Enter your Password", forKeyPath: "text_password")
                                print("EnterPassword:-\("Enter password")")
                            }
                            else
                            {
                                defaults.setValue(myBoard["text_password"] as? String, forKeyPath: "text_password")
                                print("EnterPassword:-\(String(describing: myBoard["text_password"] as? String))")
                            }
                            defaults.setValue(myBoard["forgot_password"] as? String, forKeyPath: "forgot_password")
                            defaults.setValue(myBoard["password_atleast_6_char"] as? String, forKeyPath: "password_atleast_6_char")
                            
                            defaults.setValue(myBoard["genre"] as? String, forKeyPath: "genre")
                            defaults.setValue(myBoard["have_an_account"] as? String, forKeyPath: "have_an_account")
                            defaults.setValue(myBoard["btn_apply"] as? String, forKeyPath: "btn_apply")
                            defaults.setValue(myBoard["faq"] as? String, forKeyPath: "faq")
                            defaults.setValue(myBoard["home"] as? String, forKeyPath: "home")
                            defaults.setValue(myBoard["login"] as? String, forKeyPath: "login")
                            defaults.setValue(myBoard["login_here"] as? String, forKeyPath: "login_here")
                            defaults.setValue(myBoard["app_select_language"] as? String, forKeyPath: "app_select_language")
                            defaults.setValue(myBoard["login_failed_try_again"] as? String, forKeyPath: "login_failed_try_again")
                            
                            defaults.setValue(myBoard["try_again"] as? String, forKeyPath: "try_again")
                            
                            defaults.setValue(myBoard["logout"] as? String, forKeyPath: "logout")
                            defaults.setValue(myBoard["no_clip_found"] as? String, forKeyPath: "no_clip_found")
                            defaults.setValue(myBoard["no_content_found"] as? String, forKeyPath: "no_content_found")
                            defaults.setValue(myBoard["no_live_feed_available"] as? String, forKeyPath: "no_live_feed_available")
                            defaults.setValue(myBoard["no_content_found_with_searched_keyword"] as? String, forKeyPath: "no_content_found_with_searched_keyword")
                            //no_content
                            defaults.setValue(myBoard["no_content"] as? String, forKeyPath: "no_content")
                            defaults.setValue(myBoard["no_result_found_refine_your_search"] as? String, forKeyPath: "no_result_found_refine_your_search")
                            defaults.setValue(myBoard["no_video"] as? String, forKeyPath: "no_video")
                            defaults.setValue(myBoard["non_subscribers"] as? String, forKeyPath: "non_subscribers")
                            defaults.setValue(myBoard["or"] as? String, forKeyPath: "or")
                            defaults.setValue(myBoard["oops_invalid_email"] as? String, forKeyPath: "oops_invalid_email")
                            defaults.setValue(myBoard["invalid_token_for_confirm"] as? String, forKeyPath: "invalid_token_for_confirm")
                            
                            defaults.setValue(myBoard["video_content_not_available"] as? String, forKeyPath: "video_content_not_available")
                            defaults.setValue(myBoard["oops_invalid_video"] as? String, forKeyPath: "oops_invalid_video")
                            defaults.setValue(myBoard["yes"] as? String, forKeyPath: "yes")
                            defaults.setValue(myBoard["no"] as? String, forKeyPath: "no")
                            defaults.setValue(myBoard["download"] as? String ?? "Download", forKeyPath: "download")
                            let psplace = myBoard["text_password_placeholder"] as? String
                            if  psplace == ""
                            {
                                defaults.setValue("Password", forKeyPath: "text_password_placeholder")
                                print("translateLang_pwdplace:-\("text_password_placeholder")")
                            }
                            else
                            {
                                defaults.setValue(myBoard["text_password_placeholder"] as? String, forKeyPath: "text_password_placeholder")
                                print("translateLang_pwdplace:-\(String(describing: myBoard["text_password_placeholder"] as? String))")
                            }
                            
                            defaults.setValue(myBoard["password_reset_link"] as? String, forKeyPath: "password_reset_link")
                            defaults.setValue(myBoard["password_atleast_6_char"] as? String, forKeyPath: "password_atleast_6_char")
                            defaults.setValue(myBoard["password_donot_match"] as? String, forKeyPath: "password_donot_match")
                            
                            let btnlg = myBoard["btn_login"] as? String
                            if  btnlg == ""
                            {
                                defaults.setValue("Login", forKeyPath: "btn_login")
                            }
                            else
                            {
                                defaults.setValue(myBoard["btn_login"] as? String, forKeyPath: "btn_login")
                            }
                            
                            let vem = myBoard["valid_email"] as? String
                            if  vem == ""
                            {
                                defaults.setValue("Please enter a valid email address", forKeyPath: "valid_email")
                            }
                            else
                            {
                                defaults.setValue(myBoard["valid_email"] as? String, forKeyPath: "valid_email")
                                
                            }
                            
                            
                            defaults.setValue(myBoard["profile"] as? String, forKeyPath: "profile")
                            defaults.setValue(myBoard["profile_details"] as? String, forKeyPath: "profile_details")
                            defaults.setValue(myBoard["btn_ok"] as? String, forKeyPath: "btn_ok")
                            
                            defaults.setValue(myBoard["profile_updated"] as? String, forKeyPath: "profile_updated")
                            defaults.setValue(myBoard["rating"] as? String, forKeyPath: "rating")
                            defaults.setValue(myBoard["register"] as? String, forKeyPath: "register")
                            defaults.setValue(myBoard["new_here_title"] as? String, forKeyPath: "new_here_title")
                            defaults.setValue(myBoard["already_member"] as? String, forKeyPath: "already_member")
                            
                            
                            
                            
                            defaults.setValue(myBoard["btn_register"] as? String, forKeyPath: "btn_register")
                            
                            
                            
                            //AOD==========
                            defaults.setValue(myBoard["tracks"] as? String ?? "Tracks", forKeyPath: "tracks")
                            defaults.setValue(myBoard["track"] as? String ?? "Track", forKeyPath: "track")
                            defaults.setValue(myBoard["my_playlist"] as? String ?? "My Playlist", forKeyPath: "my_playlist")
                            
                            defaults.setValue(myBoard["play_all"] as? String ?? "Play All", forKeyPath: "play_all")
                            defaults.setValue(myBoard["my_favourite"] as? String ?? "My Favorites", forKeyPath: "my_favourite")
                            defaults.setValue(myBoard["already_added_to_queue"] as? String ?? "Already Added To queue", forKeyPath: "already_added_to_queue")
                            defaults.setValue(myBoard["added_to_queue"] as? String ?? "Added To queue successfully", forKeyPath: "added_to_queue")
                            defaults.setValue(myBoard["added_to_fav"] as? String ?? "Added to Favorites", forKeyPath: "added_to_fav")
                            defaults.setValue(myBoard["content_remove_favourite"] as? String ?? "Content Removed from favourite list successfully", forKeyPath: "content_remove_favourite")
                            
                            defaults.setValue(myBoard["content_remove_favourite"] as? String ?? "Content Removed from favourite list successfully", forKeyPath: "content_remove_favourite")
                            defaults.setValue(myBoard["content_remove_favourite"] as? String ?? "Content Removed from favourite list successfully", forKeyPath: "content_remove_favourite")
                            
                            defaults.setValue(myBoard["add_to_playlist"] as? String ?? "Add To Playlist", forKeyPath: "add_to_playlist")
                            defaults.setValue(myBoard["add_to_queue"] as? String ?? "Add To Queue", forKeyPath: "add_to_queue")
                            
                            defaults.setValue(myBoard["new_playList"] as? String ?? "New PlayList", forKeyPath: "new_playList")
                            
                            defaults.setValue(myBoard["my_playlist"] as? String ?? "My Playlist", forKeyPath: "my_playlist")
                            defaults.setValue(myBoard["create_your_playlist"] as? String ?? "Create Your PlayList", forKeyPath: "create_your_playlist")
                            defaults.setValue(myBoard["playlist_name_hint"] as? String ?? "Enter PlayList Name", forKeyPath: "playlist_name_hint")
                            
                            defaults.setValue(myBoard["btn_save"] as? String ?? "Save", forKeyPath: "btn_save")
                            defaults.setValue(myBoard["btn_cancel"] as? String ?? "Cancel", forKeyPath: "btn_cancel")
                            
                            defaults.setValue(myBoard["playlist_name_not_blank"] as? String ?? "Playlist Name Cannot be blank", forKeyPath: "playlist_name_not_blank")
                            defaults.setValue(myBoard["are_you_sure_to_delete_playlist"] as? String ?? "Are you sure to delete the playlist?", forKeyPath: "are_you_sure_to_delete_playlist")
                            defaults.setValue(myBoard["playlist_deleted"] as? String ?? "Playlist Deleted Successfully.", forKeyPath: "playlist_deleted")
                            defaults.setValue(myBoard["edit_playlist_name"] as? String ?? "Edit Your Playlist Name", forKeyPath: "edit_playlist_name")
                            defaults.setValue(myBoard["playlist_updated"] as? String ?? "Playlist Updated Successfully.", forKeyPath: "playlist_updated")
                            defaults.setValue(myBoard["clear_queue"] as? String ?? "Clear Queue", forKeyPath: "clear_queue")
                            defaults.setValue(myBoard["no_camera"] as? String ?? "Your device has no camera", forKeyPath: "no_camera")
                            defaults.setValue(myBoard["clear"] as? String ?? "Clear All", forKeyPath: "clear")
                            defaults.setValue(myBoard["edit_profile"] as? String ?? "Edit Profile", forKeyPath: "edit_profile")
                            
                            defaults.setValue(myBoard["open_settings"] as? String ?? "Open Settings", forKeyPath: "open_settings")
                            defaults.setValue(myBoard["allow"] as? String ?? "Allow", forKeyPath: "allow")
                            defaults.setValue(myBoard["donot_allow"] as? String ?? "Don't Allow", forKeyPath: "donot_allow")
                            //=============
                            
                            //login_facebook
                            defaults.setValue(myBoard["login_facebook"] as? String, forKeyPath: "login_facebook")
                            defaults.setValue(myBoard["register_facebook"] as? String, forKeyPath: "register_facebook")
                            //google_signup
                            
                            defaults.setValue(myBoard["google_signup"] as? String, forKeyPath: "google_signup")
                            defaults.setValue(myBoard["google_signin"] as? String, forKeyPath: "google_signin")
                            defaults.setValue(myBoard["my_plan"] as? String ?? "My Plans", forKeyPath: "my_plan")
                            defaults.setValue(myBoard["my_favourite"] as? String, forKeyPath: "my_favourite")
                            defaults.setValue(myBoard["my_library"] as? String, forKeyPath: "my_library")
                            defaults.setValue(myBoard["watch_history"] as? String, forKeyPath: "watch_history")
                            defaults.setValue(myBoard["register_here"] as? String, forKeyPath: "register_here")
                            defaults.setValue(myBoard["register_with_social"] as? String, forKeyPath: "register_with_social")
                            
                            defaults.setValue(myBoard["registration_successful"] as? String, forKeyPath: "registration_successful")
                            /// key used for follow/unfollow
                            defaults.setValue(myBoard["follow"] as? String, forKeyPath: "follow")
                            defaults.setValue(myBoard["followings"] as? String, forKeyPath: "followings")
                            
                            defaults.setValue(myBoard["following"] as? String, forKeyPath: "following")
                            
                            defaults.setValue(myBoard["no_category_found_follow"] as? String, forKeyPath: "no_category_found")
                            defaults.setValue(myBoard["no_content_found_follow"] as? String, forKeyPath: "no_content_found")
                            defaults.setValue(myBoard["no_castcrew_found_follow"] as? String, forKeyPath: "no_castcrew_found")
                            
                            defaults.setValue(myBoard["followers"] as? String ?? "followers", forKeyPath: "followers")
                            defaults.setValue(myBoard["payment_logout_msg"] as? String ?? "If you want to leave the app, have to logout first.", forKeyPath: "payment_logout_msg")
                            defaults.setValue(myBoard["payment_logout_btn"] as? String ?? "logout", forKeyPath: "payment_logout_btn")
                            /////
                            
                            defaults.setValue(myBoard["text_search_placeholder"] as? String, forKeyPath: "text_search_placeholder")
                            
                            defaults.setValue(myBoard["search_results"] as? String, forKeyPath: "search_results")
                            defaults.setValue(myBoard["season"] as? String, forKeyPath: "season")
                            defaults.setValue(myBoard["text_security_code"] as? String, forKeyPath: "text_security_code")
                            
                            defaults.setValue(myBoard["first_name"] as? String, forKeyPath: "first_name")
                            defaults.setValue(myBoard["last_name"] as? String, forKeyPath: "last_name")
                            
                            defaults.setValue(myBoard["see_details"] as? String, forKeyPath: "see_details")
                            defaults.setValue(myBoard["show_more"] as? String, forKeyPath: "show_more")
                            defaults.setValue(myBoard["sign_in"] as? String, forKeyPath: "sign_in")
                            
                            defaults.setValue(myBoard["sign_in_with_password"] as? String, forKeyPath: "sign_in_with_password")
                            defaults.setValue(myBoard["sign_in_with"] as? String, forKeyPath: "sign_in_with")
                            defaults.setValue(myBoard["sign_up_with"] as? String, forKeyPath: "sign_up_with")
                            
                            defaults.setValue(myBoard["see_details"] as? String, forKeyPath: "see_details")
                            defaults.setValue(myBoard["show_more"] as? String, forKeyPath: "show_more")
                            defaults.setValue(myBoard["sign_in"] as? String, forKeyPath: "sign_in")
                            
                            defaults.setValue(myBoard["sign_in_with_password"] as? String, forKeyPath: "sign_in_with_password")
                            defaults.setValue(myBoard["sign_in_with"] as? String, forKeyPath: "sign_in_with")
                            defaults.setValue(myBoard["sign_up_with"] as? String, forKeyPath: "sign_up_with")
                            defaults.setValue(myBoard["language_popup_language"] as? String, forKeyPath: "language_popup_language")
                            //language_popup_language
                            
                            defaults.setValue(myBoard["purchase_history"] as? String, forKeyPath: "purchase_history")
                            defaults.setValue(myBoard["profile"] as? String, forKeyPath: "profile")
                            defaults.setValue(myBoard["view_more"] as? String, forKeyPath: "view_more")
                            
                            //geo_blocked_alert
                            defaults.setValue(myBoard["geo_blocked_alert"] as? String, forKeyPath: "geo_blocked_alert")
                            
                            defaults.setValue(myBoard["new_here_title"] as? String, forKeyPath: "new_here_title")
                            defaults.setValue(myBoard["name_hint"] as? String, forKeyPath: "name_hint")
                            defaults.setValue(myBoard["transaction_status_active"] as? String, forKeyPath: "transaction_status_active")
                            defaults.setValue(myBoard["episodes_title"] as? String, forKeyPath: "episodes_title")
                            
                            defaults.setValue(myBoard["amount"] as? String, forKeyPath: "amount")
                            defaults.setValue(myBoard["cast_crew_button_title"] as? String, forKeyPath: "cast_crew_button_title")
                            defaults.setValue(myBoard["censor_rating"] as? String, forKeyPath: "censor_rating")
                            defaults.setValue(myBoard["search_alert"] as? String, forKeyPath: "search_alert")
                            defaults.setValue(myBoard["fill_form_below"] as? String, forKeyPath: "fill_form_below")
                            defaults.setValue(myBoard["alert"] as? String, forKeyPath: "alert")
                            defaults.setValue(myBoard["transaction_status_expired"] as? String, forKeyPath: "transaction_status_expired")
                            defaults.setValue(myBoard["enter_register_fields_data"] as? String, forKeyPath: "enter_register_fields_data")
                            //expired
                            defaults.setValue(myBoard["expired"] as? String ?? "Expired!", forKeyPath: "expired")
                            defaults.setValue(myBoard["download_cancelled"] as? String, forKeyPath: "download_cancelled")
                            defaults.setValue(myBoard["want_download_cancel"] as? String, forKeyPath: "want_download_cancel")
                            defaults.setValue(myBoard["genre"] as? String, forKeyPath: "genre")
                            defaults.setValue(myBoard["filter_by"] as? String, forKeyPath: "filter_by")
                            
                            if let con = myBoard["content_remove_favourite"] as? String
                            {
                                defaults.setValue(con, forKey: "content_remove_favourite")
                            }
                            else
                            {
                                defaults.setValue("Content Removed from favourite list successfully", forKey: "content_remove_favourite")
                            }
                            
                            defaults.setValue(myBoard["sort_by"] as? String, forKeyPath: "sort_by")
                            
                            defaults.setValue(myBoard["sort_last_uploaded"] as? String, forKeyPath: "sort_last_uploaded")
                            defaults.setValue(myBoard["sort_release_date"] as? String, forKeyPath: "sort_release_date")
                            defaults.setValue(myBoard["sort_alpha_a_z"] as? String, forKeyPath: "sort_alpha_a_z")
                            defaults.setValue(myBoard["sort_alpha_z_a"] as? String, forKeyPath: "sort_alpha_z_a")
                            defaults.setValue(myBoard["btn_cancel"] as? String, forKeyPath: "btn_cancel")
                            defaults.setValue(myBoard["delete_btn"] as? String, forKeyPath: "delete_btn")
                            
                            defaults.setValue(myBoard["want_to_delete"] as? String, forKeyPath: "want_to_delete")
                            //confirm_delete_message
                            defaults.setValue(myBoard["confirm_delete_message"] as? String, forKeyPath: "confirm_delete_message")
                            defaults.setValue(myBoard["logout_success"] as? String, forKeyPath: "logout_success")
                            defaults.setValue(myBoard["new_password"] as? String, forKeyPath: "new_password")
                            defaults.setValue(myBoard["no_data"] as? String, forKeyPath: "no_data")
                            defaults.setValue(myBoard["no_internet_connection"] as? String, forKeyPath: "no_internet_connection")
                            defaults.setValue(myBoard["transaction_detail_order_id"] as? String, forKeyPath: "transaction_detail_order_id")
                            defaults.setValue(myBoard["valid_confirm_password"] as? String, forKeyPath: "valid_confirm_password")
                            defaults.setValue(myBoard["email_required"] as? String, forKeyPath: "email_required")
                            defaults.setValue(myBoard["signup_title"] as? String, forKeyPath: "signup_title")
                            defaults.setValue(myBoard["already_purchase_this_content"] as? String, forKeyPath: "already_purchase_this_content")
                            defaults.setValue(myBoard["transaction_date"] as? String, forKeyPath: "transaction_date")
                            defaults.setValue(myBoard["transaction_detail"] as? String, forKeyPath: "transaction_detail")
                            defaults.setValue(myBoard["transaction_status"] as? String, forKeyPath: "transaction_status")
                            defaults.setValue(myBoard["transaction"] as? String, forKeyPath: "transaction")
                            defaults.setValue(myBoard["btn_update_profile"] as? String, forKeyPath: "btn_update_profile")
                            defaults.setValue(myBoard["email_password_invalid"] as? String, forKeyPath: "email_password_invalid")
                            
                            
                            defaults.setValue(myBoard["download_completed"] as? String, forKeyPath: "download_completed")
                            defaults.setValue(myBoard["my_download"] as? String, forKeyPath: "my_download")
                            defaults.setValue(myBoard["no_purchase_history"] as? String, forKeyPath: "no_purchase_history")
                            
                            defaults.setValue(myBoard["btn_cancel"] as? String, forKeyPath: "btn_cancel")
                            defaults.setValue(myBoard["success_msg"] as? String, forKeyPath: "success_msg")
                            
                            defaults.setValue(myBoard["error_data_fetching"] as? String, forKeyPath: "error_data_fetching")
                            //no_devices_available
                            defaults.setValue(myBoard["no_devices_available"] as? String, forKeyPath: "no_devices_available")
                            
                            defaults.setValue(myBoard["slow_internet_connection"] as? String, forKeyPath: "slow_internet_connection")
                            defaults.setValue(myBoard["slow_issue_internet_connection"] as? String, forKeyPath: "slow_issue_internet_connection")
                            defaults.setValue(myBoard["error_in_registration"] as? String, forKeyPath: "error_in_registration")
                            //invoice//transaction_detail_purchase_date//download_button_title
                            
                            //force update key *********
                            defaults.setValue(myBoard["new_version_available"] as? String, forKeyPath: "new_version_available")
                            defaults.setValue(myBoard["new_version_available_update_latest_version"] as? String, forKeyPath: "new_version_available_update_latest_version")
                            defaults.setValue(myBoard["update"] as? String, forKeyPath: "update")
                            defaults.setValue(myBoard["later"] as? String, forKeyPath: "later")
                            //*********************
                            
                            //plan_name
                            defaults.setValue(myBoard["btn_cancel"] as? String, forKeyPath: "btn_cancel")
                            //Notification Change
                            if let con = myBoard["notification_title"] as? String
                            {
                                defaults.setValue(con, forKeyPath: "notification_title")
                            }
                            else
                            {
                                defaults.setValue("Notification(s)", forKeyPath: "notification_title")
                            }
                            defaults.setValue(myBoard["not_found"] as? String, forKeyPath: "not_found")
                            
                            defaults.setValue(myBoard["invoice"] as? String, forKeyPath: "invoice")
                            defaults.setValue(myBoard["transaction_detail_purchase_date"] as? String, forKeyPath: "transaction_detail_purchase_date")
                            defaults.setValue(myBoard["download_button_title"] as? String, forKeyPath: "download_button_title")
                            defaults.setValue(myBoard["plan_name"] as? String, forKeyPath: "plan_name")
                            
                            defaults.setValue(myBoard["sign_out_warning"] as? String, forKeyPath: "sign_out_warning")
                            defaults.setValue(myBoard["search_hint"] as? String, forKeyPath: "search_hint")
                            defaults.setValue(myBoard["user_data_retrieved"] as? String, forKeyPath: "user_data_retrieved")
                            defaults.setValue(myBoard["profile_updated"] as? String, forKeyPath: "profile_updated")
                            defaults.setValue(myBoard["update_profile_alert"] as? String, forKeyPath: "update_profile_alert")
                            
                            defaults.setValue(myBoard["activate_subscription_watch_video"] as? String, forKeyPath: "activate_subscription_watch_video")
                            defaults.setValue(myBoard["content_not_available_in_your_country"] as? String, forKeyPath: "content_not_available_in_your_country")
                            defaults.setValue(myBoard["crossed_max_limit_of_watching"] as? String, forKeyPath: "crossed_max_limit_of_watching")
                            defaults.setValue(myBoard["downloaded_access_expired"] as? String, forKeyPath: "downloaded_access_expired")
                            defaults.setValue(myBoard["app_expired"] as? String, forKeyPath: "app_expired")
                            defaults.setValue(myBoard["survey_title"] as? String, forKeyPath: "survey_title")
                            
                            //save_offline_video
                            defaults.setValue(myBoard["save_offline_video"] as? String, forKeyPath: "save_offline_video")
                            defaults.setValue(myBoard["want_to_download"] as? String, forKeyPath: "want_to_download")
                            //want_to_download
                            defaults.setValue(myBoard["btn_reset"] as? String, forKeyPath: "btn_reset")
                            defaults.setValue(myBoard["file_size"] as? String, forKeyPath: "file_size")
                            defaults.setValue(myBoard["clear_history"] as? String ?? "Clear History", forKeyPath: "clear_history")
                            
                            defaults.setValue(myBoard["stop_casting_alert"] as? String ?? "Please stop casting before log out from app.", forKeyPath: "stop_casting_alert")
                            
                            defaults.setValue(myBoard["btn_save"] as? String, forKeyPath: "btn_save")
                            
                            defaults.setValue(myBoard["my_uploads"] as? String ?? "My Uploads", forKeyPath: "my_uploads")
                            defaults.setValue(myBoard["upload_content"] as? String ?? "Upload Content", forKeyPath: "upload_content")
                            defaults.setValue(myBoard["live_content"] as? String ?? "Live Content", forKeyPath: "live_content")
                            defaults.setValue(myBoard["content_name"] as? String ?? "Content Name", forKeyPath: "content_name")
                            defaults.setValue(myBoard["content_description"] as? String ?? "Story/Description", forKeyPath: "content_description")
                            defaults.setValue(myBoard["content_category"] as? String ?? "Category", forKeyPath: "content_category")
                            defaults.setValue(myBoard["content_upload_poster"] as? String ?? "Upload Poster", forKeyPath: "content_upload_poster")
                            defaults.setValue(myBoard["content_upload_banner"] as? String ?? "Upload Banner", forKeyPath: "content_upload_banner")
                            defaults.setValue(myBoard["btn_browse"] as? String ?? "Browse", forKeyPath: "btn_browse")
                            defaults.setValue(myBoard["btn_remove"] as? String ?? "Remove", forKeyPath: "btn_remove")
                            defaults.setValue(myBoard["btn_save_continue"] as? String ?? "Save and Continue", forKeyPath: "btn_save_continue")
                            defaults.setValue(myBoard["btn_share"] as? String ?? "Share", forKeyPath: "btn_share")
                            defaults.setValue(myBoard["btn_delete"] as? String ?? "Delete", forKeyPath: "btn_delete")
                            defaults.setValue(myBoard["btn_edit"] as? String ?? "Edit", forKeyPath: "btn_edit")
                            defaults.setValue(myBoard["btn_changevideo"] as? String ?? "Change Video", forKeyPath: "btn_changevideo")
                            defaults.setValue(myBoard["upload_video_warning"] as? String ?? "Content created successfully. Do you want to upload video ?", forKeyPath: "upload_video_warning")
                            defaults.setValue(myBoard["upload_success"] as? String ?? "Upload Success", forKeyPath: "upload_success")
                            defaults.setValue(myBoard["btn_addvideo"] as? String ?? "Add Video", forKeyPath: "btn_addvideo")
                            defaults.setValue(myBoard["tap_to_choose"] as? String ?? "Tap to choose", forKeyPath: "tap_to_choose")
                            defaults.setValue(myBoard["select_a_category"] as? String ?? "Select atleast one category", forKeyPath: "select_a_category")
                            defaults.setValue(myBoard["select_category"] as? String ?? "Select category(s)", forKeyPath: "select_category")
                            defaults.setValue(myBoard["label_action"] as? String ?? "Action", forKeyPath: "label_action")
                            defaults.setValue(myBoard["edit_content"] as? String ?? "Edit Content", forKeyPath: "edit_content")
                            defaults.setValue(myBoard["edit_category"] as? String ?? "Edit category(s)", forKeyPath: "edit_category")
                            defaults.setValue(myBoard["content_name_required"] as? String ?? "Content name required", forKeyPath: "content_name_required")
                            defaults.setValue(myBoard["success"] as? String ?? "Success", forKeyPath: "success")
                            
                            defaults.setValue(myBoard["add_video_warning"] as? String ?? "Do you want to add a video?", forKeyPath: "add_video_warning")
                            defaults.setValue(myBoard["change_video_warning"] as? String ?? "Do you want to change the video?", forKeyPath: "change_video_warning")
                            defaults.setValue(myBoard["upload_video"] as? String ?? "Upload Video", forKeyPath: "upload_video")
                            
                            defaults.setValue(myBoard["upload_video_complete_msg"] as? String ?? "Video uploaded successfully.", forKeyPath: "upload_video_complete_msg")
                            defaults.setValue(myBoard["upload_video_status_message"] as? String ?? "Video upload is in progress. Do you want to cancel the upload? ", forKeyPath: "upload_video_status_message")
                            defaults.setValue(myBoard["upload_video_cancel_msg"] as? String ?? "Video Uploading has been canceled.", forKeyPath: "upload_video_cancel_msg")
                            defaults.setValue(myBoard["sharing_msg"] as? String ?? "Check this app out:", forKeyPath: "sharing_msg")
                            
                            defaults.setValue(myBoard["oops_something_went_wrong_try_later"] as? String ?? "Oops something went wrong.Please try again later.", forKeyPath: "oops_something_went_wrong_try_later")
                            
                            defaults.setValue(myBoard["language_mismatch_message"] as? String ?? "Sorry! This content can only be edited in", forKeyPath: "language_mismatch_message")
                            defaults.setValue(myBoard["pending"] as? String ?? "Pending", forKeyPath: "pending")
                            defaults.setValue(myBoard["settings"] as? String ?? "Settings", forKeyPath: "settings")
                            defaults.setValue(myBoard["or"] as? String ?? "Or", forKeyPath: "or")
                            defaults.setValue(myBoard["oops"] as? String ?? "Oops!", forKeyPath: "oops")
                            defaults.setValue(myBoard["stream"] as? String ?? "Stream", forKeyPath: "stream")
                            defaults.setValue(myBoard["manage_stream_settings"] as? String ?? "Manage Streaming Settings", forKeyPath: "manage_stream_settings")
                            defaults.setValue(myBoard["manage_download_settings"] as? String ?? "Manage Download Settings", forKeyPath: "manage_download_settings")
                            defaults.setValue(myBoard["app_on"] as? String ?? "On", forKeyPath: "app_on")
                            defaults.setValue(myBoard["off"] as? String ?? "Off", forKeyPath: "off")
                            defaults.setValue(myBoard["see_all_registered_devices"] as? String ?? "See all registered devices", forKeyPath: "see_all_registered_devices")
                            defaults.setValue(myBoard["clear_watch_history"] as? String ?? "Clear Watch History", forKeyPath: "clear_watch_history")
                            
                            defaults.setValue(myBoard["download_on_wifi_only"] as? String ?? "Download on wifi only", forKeyPath: "download_on_wifi_only")
                            defaults.setValue(myBoard["connected_mobile_data"] as? String ?? "Connected to mobile data", forKeyPath: "connected_mobile_data")
                            
                            defaults.setValue(myBoard["always_play_best_resolution"] as? String ?? "Always Play Best Resolution", forKeyPath: "always_play_best_resolution")
                            
                            defaults.setValue(myBoard["notify_when_streaming_on_mobile_data"] as? String ?? "Notify When Streaming on Mobile Data", forKeyPath: "notify_when_streaming_on_mobile_data")
                            defaults.setValue(myBoard["log_in_with_a_different_account"] as? String ?? "Log in with a different account", forKeyPath: "log_in_with_a_different_account")
                            
                            defaults.setValue(myBoard["swipe_right_go_back"] as? String ?? "Swipe Right to go back", forKeyPath: "swipe_right_go_back")
                            ///key used for my plans page
                            defaults.setValue(myBoard["expiry_date"] as? String ?? "Expiry Date", forKeyPath: "expiry_date")
                            defaults.setValue(myBoard["cancelled"] as? String ?? "Cancelled", forKeyPath: "cancelled")
                            defaults.setValue(myBoard["active"] as? String ?? "Active", forKeyPath: "active")
                            ///
                            ///:-key for guest user
                            defaults.setValue(myBoard["continue_as_a_guestuser"] as? String ?? "Continue as a Guest User", forKeyPath: "continue_as_a_guestuser")
                            defaults.setValue(myBoard["guest_user_details"] as? String ?? "Guest User Details", forKeyPath: "guest_user_details")
                            defaults.setValue(myBoard["guestuser_purchase_sucess"] as? String ?? "Thank you for your purchase!", forKeyPath: "guestuser_purchase_sucess")
                            defaults.setValue(myBoard["guestuser_downloadlink_msg"] as? String ?? "You will receive an email with the download link of the purchased content.", forKeyPath: "guestuser_downloadlink_msg")
                            defaults.setValue(myBoard["guestuser_playnow_msg"] as? String ?? " To continue playing on the app, click on Play Now button.", forKeyPath: "guestuser_playnow_msg")
                            defaults.setValue(myBoard["playnow_btn_text"] as? String ?? " Play Now ", forKeyPath: "playnow_btn_text")
                            defaults.setValue(myBoard["guestuser_download_alert_msg"] as? String ?? " Already a download link has been sent to your given email id.  ", forKeyPath: "guestuser_download_alert_msg")
                            ///
                            
                            //download_alert
                             defaults.setValue(myBoard["download_alert"] as? String ?? "Alert!", forKeyPath: "download_alert")
                            
                            //AudioMiniPlayer
                            defaults.setValue(myBoard["next_audio_purchase_error"] as? String ?? "You are not authorized to play the next content", forKeyPath: "next_audio_purchase_error")
                            defaults.setValue(myBoard["previous_audio_purchase_error"] as? String ?? "You are not authorized to play the previous content", forKeyPath: "previous_audio_purchase_error")
                            
                            postCompleted(true, "Please check your email for password reset.")
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        
        task.resume()
        
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for updateGoogleid......
     */
    //MARK: - updateGoogleid
    func updateGoogleid(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        if success == 200{
                            postCompleted(true, "update successful")
                        }
                        else
                        {
                            postCompleted(false, "Please check your Internet Connection.")
                        }
                        return
                    }
                    else {
                        postCompleted(false, "Error")
                    }
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for checkIfUserLoggedIn......
     */
    //MARK: - checkIfUserLoggedIn
    func checkIfUserLoggedIn(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue("2", forHTTPHeaderField: "device_type")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        if success == 200{
                            if parseJSON["is_login"] as! String == "1"{
                                postCompleted(true, "loggedin")
                            }
                            else{
                                postCompleted(true, "notloggedin")
                            }
                        }
                        else
                        {
                            postCompleted(false, "Please check your Internet Connection.")
                        }
                        return
                    }
                    else {
                        postCompleted(false, "Error")
                    }
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for logout......
     */
    //MARK: - callLogOut
    func callLogOut(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["login_history_id"], forHTTPHeaderField: "login_history_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        /*let jsonParameter: [String: Any] = params
         do {
         request.httpBody = try JSONSerialization.data(withJSONObject: jsonParameter)
         } catch let error {
         
         print(error.localizedDescription)
         
         }*/
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        if success == 200{
                            postCompleted(true, "Logout successful")
                        }
                        else
                        {
                            postCompleted(false, "Please check your Internet Connection.")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    
    /*
     
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for cast details
     
     */
    
    
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for getLangaugeList......
     */
    //MARK: - getLangaugeList
    func getLanguageListOffline(data: Data) -> (Bool, String) {
        do {
            //json =  try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
            let parseJSON = try JSONDecoder().decode(LanguageListData.self, from: data)
            
            if let success = parseJSON.code {
                
                if success == 200{
                    
                    let defaults = UserDefaults.standard
                    if defaults.string(forKey: "setDefault") != nil {
                    }
                    else{
                        defaults.setValue(parseJSON.default_lang, forKey: "LangChoose")
                        defaults.synchronize()
                    }
                    self.appD.langCodeList = [String]()
                    self.appD.langNameList = [String]()
                    guard let myBoard = parseJSON.lang_list else {
                        return(false, "Authentication Failure")
                    }
                    if myBoard.count == 1{
                        defaults.setValue("1", forKey: "lang_count")
                        defaults.synchronize()
                    }
                    for index:Int in 0  ..< myBoard.count {
                        let lojson = myBoard[index]
                        self.appD.langCodeList.append(lojson.code ?? "")
                        self.appD.langNameList.append(lojson.language ?? "")
                    }
                    return(true, "success")
                }
                else{
                    return(false, "Authentication Failure")
                }
            }
            else {
                return(false, "Authentication Failure")
            }
        }
        catch {
            return(false, "Authentication Failure")
        }
    }
    
    func getLanguageList(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        if Storage.fileExists("getLanguageList.json", in: .caches) {
            
            let data = Storage.retrieve("getLanguageList.json", from: .caches, as: Data())
            let dataArray = self.getLanguageListOffline(data: data)
            postCompleted(dataArray.0, dataArray.1)
        }
        else {
            let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
            let session = URLSession.shared
            request.httpMethod = "POST"
            request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            /* let jsonParameter: [String: Any] = params
             do {
             request.httpBody = try JSONSerialization.data(withJSONObject: jsonParameter)
             } catch let error {
             
             print(error.localizedDescription)
             
             }*/
            let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    postCompleted(false, "Error")
                    return
                }
                let dataArray = self.getLanguageListOffline(data: data)
                if dataArray.0 {
                    if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                        Storage.addObject(data, to: .caches, as: "getLanguageList.json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                    }
                }
                postCompleted(dataArray.0, dataArray.1)
            })
            task.resume()
        }
    }
    // ====================== created by Sujit=================
    
    
    
    /// getFilterDetailsFunc : getting genere list details
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postcompleted: Post data in _ succeeded and _ msg
    func getFilterDetailsFunc(_ params:Dictionary<String,String>,url:String, postcompleted:@escaping (_ Succeeded:Bool,_ msg:String,_ data:[SortByModel],_ data1:[String], _ defaultSortPermalink: String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
       // request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        let task = session.dataTask(with: request, completionHandler:{ data,responds, error -> Void in
            
            guard let data = data else {
                postcompleted(false, "Error",[],[],"")
                return
            }
            
            var json:NSDictionary!
            
            do
            {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                let code = json["code"] as? Int ?? 0
                
                if code != 200
                {
                    postcompleted(false, json["msg"] as? String ?? "",[],[], "")
                }
                else{
                    
                    let genre_listArray:NSArray = json["genre"] as? NSArray ?? NSArray()
                    self.filterByArray.removeAll()
                    for index:Int in 0 ..< genre_listArray.count
                    {
                        let json1 = genre_listArray[index] as? NSDictionary ?? NSDictionary()
                        self.genre_name = json1["name"] as? String ?? ""
                        self.filterByArray.append(self.genre_name)
                        
                    }
                    
                    let sortedArray:NSArray = json["sort_by"] as? NSArray ?? NSArray()
                    self.sortBy_Model.removeAll()
                    var isSelected = ""
                    for index:Int in 0 ..< sortedArray.count
                    {
                        let json2 = sortedArray[index] as? NSDictionary ?? NSDictionary()
                        
                        self.sortby_name = json2["name"] as? String ?? ""
                        self.sortby_permalink = json2["permalink"] as? String ?? ""
                        self.sortby_isDefault = json2["is_default"] as? String ?? ""
                        
                        
                        if self.sortby_isDefault == "1"{
                            isSelected = self.sortby_permalink
                            
                        }
                        let obj = SortByModel(name: self.sortby_name, permalink: self.sortby_permalink, is_default: self.sortby_isDefault)
                        self.sortBy_Model.append(obj)
                        //self.sendSortArray = self.sortB_yModel
                        
                    }
                    
                    postcompleted(true,json["status"] as? String ?? "",self.sortBy_Model,self.filterByArray,isSelected)
                }
            }catch
            {
                postcompleted(false, json["msg"] as? String ?? "",self.sortBy_Model,self.filterByArray,"")
            }
            
        })
        task.resume()
    }
    
    
    // ================
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for getmenulist......
     */
    //MARK: - getmenulist
    func getmenulistOffline(data: Data) -> (Bool, String) {
        do {
            //json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
            let parseJSON = try JSONDecoder().decode(MenuListData.self, from: data)
            
            if let success = parseJSON.code {
                if (success != 200){
                    self.myList = [String]()
                    self.myPermalinkList = [String]()
                    self.appD.myList.removeAll()
                    self.appD.myPermalinkList.removeAll()
                    self.appD.myList =  [String]()
                    self.appD.mylists.removeAll()
                    self.appD.mylists = [String]()
                    self.appD.myPermalinkList = [String]()
                    self.appD.footer_menuDis = [String]()
                    self.appD.footer_menuPer = [String]()
                    
                    if UserDefaults.standard.string(forKey: "Keylogin") != nil
                    {
                        if UserDefaults.standard.string(forKey: "isMyLib") == "1"
                        {
                            self.appD.myList.append(UserDefaults.standard.string(forKey: "my_library") ?? "My Library")
                            
                            self.appD.myPermalinkList.append(contentsOf: self.myPermalinkList)
                            self.appD.myList.append(contentsOf: self.myList)
                            self.appD.subMenuTitle = []
                            self.appD.subMenuPermalink = []
                            self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                            self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                            
                            self.appD.myList.append(UserDefaults.standard.string(forKey: "settings") ?? "Settings")
                            self.appD.myPermalinkList.append(UserDefaults.standard.string(forKey: "settings") ?? "Settings")
                            self.appD.myList.append(UserDefaults.standard.string(forKey: "contact_us") ?? "Contact Us")
                            self.appD.myPermalinkList.append(UserDefaults.standard.string(forKey: "contact_us") ?? "Contact Us")
                            
                            
                            self.appD.subMenuTitle = []
                            self.appD.subMenuPermalink = []
                            
                            self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                            self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                        }
                    }
                        
                    else{
                        
                        if let con = UserDefaults.standard.string(forKey: "contact_us")
                        {
                            self.appD.myList.append(con)
                            self.appD.myPermalinkList.append(con)
                        }else{
                            self.appD.myList.append("Contact Us")
                            self.appD.myPermalinkList.append("Contact Us")
                        }
                        self.appD.subMenuTitle = []
                        self.appD.subMenuPermalink = []
                        self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                        self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                    }
                    return(false, "Authentication Failure")
                }
                else
                {
                    self.myList = [String]()
                    self.myPermalinkList = [String]()
                    self.appD.myList.removeAll()
                    self.appD.myPermalinkList.removeAll()
                    self.appD.myList =  [String]()
                    self.appD.mylists.removeAll()
                    self.appD.mylists = [String]()
                    self.appD.myPermalinkList = [String]()
                    self.appD.footer_menuDis = [String]()
                    self.appD.footer_menuPer = [String]()
                    self.appD.subMenuTitleMain.removeAll()
                    self.appD.subMenuPermalinkMain.removeAll()
                    self.appD.footer_menuDis.removeAll()
                    self.appD.footer_menuPer.removeAll()
                    self.appD.staticPage.removeAll()
                    self.appD.staticPage_permalink.removeAll()
                    self.appD.staticPage_link_type.removeAll()
                    self.appD.settingPage_permalink.removeAll()
                    self.appD.settingPage.removeAll()
                    guard let myBoard = parseJSON.menu_items else {
                        return(false, "Authentication Failure")
                    }
                    for index:Int in 0  ..< myBoard.count {
                        let lojson = myBoard[index]
                        if lojson.link_type == "0" || (lojson.link_type == "3" && (lojson.permalink == "faqs" || lojson.permalink == "blog" || lojson.permalink == "muvikart" || lojson.permalink == "playout")) {
                            
                            self.myPermalinkList.append(lojson.permalink ?? "")
                            self.myList.append(lojson.title ?? "")
                            self.appD.staticPage_link_type.append(lojson.link_type ?? "")
                            if lojson.child != nil {
                                guard var childPart = lojson.child else {
                                    return(false, "Authentication Failure")
                                }
                                self.subMenuTitle.removeAll()
                                self.subMenuPermalink.removeAll()
                                if childPart.count > 0{
                                    for index:Int in 0 ..< childPart.count
                                    {
                                        let submenu = childPart[index]
                                        if submenu.link_type == "0"{
                                            self.subMenuTitle.append(submenu.title ?? "")
                                            self.subMenuPermalink.append(submenu.permalink ?? "")
                                        }
                                    }
                                    self.appD.subMenuTitleMain.append(self.subMenuTitle)
                                    self.appD.subMenuPermalinkMain.append(self.subMenuPermalink)
                                }
                                else{
                                    let arr:[String] = [String]()
                                    self.appD.subMenuTitleMain.append(arr)
                                    self.appD.subMenuPermalinkMain.append(arr)
                                }
                            }
                            else{
                                self.appD.subMenuTitle = []
                                self.appD.subMenuPermalink = []
                                self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                                self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                            }
                        }else if lojson.link_type == "1" || lojson.link_type == "2"  {
                            
                            if((lojson.permalink ?? "").contains("about-us") || (lojson.permalink ?? "").contains("terms")){
                                
                                self.appD.settingPage_permalink.append(lojson.permalink ?? "")
                                self.appD.settingPage.append(lojson.title ?? "")

                            }
                            else{
                                self.appD.staticPage_permalink.append(lojson.permalink ?? "")
                                self.appD.staticPage.append(lojson.title ?? "")
                                self.appD.footer_menuPer.append(lojson.link_type ?? "")
                                self.appD.subMenuTitle = []
                                self.appD.subMenuPermalink = []
                                self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                                self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                            }
                            
                        }
                        
                    }
                    if UserDefaults.standard.string(forKey: "Keylogin") != nil
                    {
                        self.appD.mylists.append(contentsOf: self.myList)
                        self.appD.myPermalinkList.append(contentsOf: self.myPermalinkList)
                        self.appD.myList.append(contentsOf: self.myList)
                        self.appD.subMenuTitle = []
                        self.appD.subMenuPermalink = []
                        self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                        self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                    }
                    else
                    {
                        self.appD.mylists.append(contentsOf: self.myList)
                        self.appD.myPermalinkList.append(contentsOf: self.myPermalinkList)
                        self.appD.myList.append(contentsOf: self.myList)
                        self.appD.subMenuTitle = []
                        self.appD.subMenuPermalink = []
                        self.appD.subMenuTitleMain.append(self.appD.subMenuTitle)
                        self.appD.subMenuPermalinkMain.append(self.appD.subMenuTitle)
                        
                        
                        //                        if let con = UserDefaults.standard.string(forKey: "contact_us")
                        //                        {
                        //                            self.appD.myList.append(con)
                        //                        }
                        //                        else
                        //                        {
                        //                            self.appD.myList.append("Contact_us")
                        //                        }
                        
                    }
                    return(true, "Please check your email for password reset.")
                }
            }
            else {
                return(false, "Authentication Failure")
            }
        }
        catch {
            return(false, "Authentication Failure")
        }
    }
    
    
    func getmenulist(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        let name = "\(UserDefaults.standard.string(forKey: "Keylogin") ?? "")\(UserDefaults.standard.string(forKey: "LangChoose") ?? "")"
        if Storage.fileExists("getAppMenu\(name).json", in: .caches) {
            
            let data = Storage.retrieve("getAppMenu\(name).json", from: .caches, as: Data())
            let dataArray = self.getmenulistOffline(data: data)
            postCompleted(dataArray.0, dataArray.1)
        }
        else {
            var request = URLRequest(url: URL(string: url)!)
            //var request = URLRequest(url:myUrl!)
            let session = URLSession.shared
            request.httpMethod = "POST"
            request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
            request.setValue(UserDefaults.standard.string(forKey: "LangChoose")!, forHTTPHeaderField: "lang_code")
            request.setValue(UserDefaults.standard.string(forKey: "id") ?? "", forHTTPHeaderField: "user_id")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    postCompleted(false, "Error")
                    return
                }
                
                let dataArray = self.getmenulistOffline(data: data)
                if dataArray.0 {
                    if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                        Storage.addObject(data, to: .caches, as: "getAppMenu\(name).json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                    }
                }
                postCompleted(dataArray.0, dataArray.1)
                
            })
            task.resume()
        }
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting section name
     */
    //MARK: - getAppHomeFeature
    
    func getAppHomeFeature(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String, _ totalSection: Int, _ homeStruct: [HomePageData]) -> ()) {
        
        print("getAppHomeFeature\(Int(params["sectionOffSet"] ?? "1") ?? 1)\(params["lang_code"] ?? "").json")
        var contentImageHeight = CGFloat()
        var contentImageWidth = CGFloat()
        
        let homeData = HomePageData(contentData: [], banner_section_list: [], title: "", section_id: "", section_type: "", contentDataCount: 0, contentImageHeight: 0.0, contentImageWidth: 0.0)
        var movieDataAllHome = [HomePageData]()
        var movieDataHome: HomePageData!
        
        if Storage.fileExists("getAppHomeFeature\(Int(params["sectionOffSet"] ?? "1") ?? 1)\(params["lang_code"] ?? "")\(params["user_id"] ?? "").json", in: .caches) {
            let data = Storage.retrieve("getAppHomeFeature\(Int(params["sectionOffSet"] ?? "1") ?? 1)\(params["lang_code"] ?? "")\(params["user_id"] ?? "").json", from: .caches, as: Data())
            let jsonData = try! JSONDecoder().decode([HomePageData].self, from: data)
            postCompleted(true, "Data Received", jsonData.count, jsonData)
            
        }
        else {
            var request = URLRequest(url: URL(string: url)!)
            let session = URLSession.shared
            request.httpMethod = "POST"
            _ = 0
            let secOffSet = params["sectionOffSet"] ?? "1"
            request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
            request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
            request.setValue("1", forHTTPHeaderField: "feature_content_offset")
            if self.targetName == "Sango TV"{
                request.setValue("10", forHTTPHeaderField: "feature_content_limit")
            }else{
                request.setValue("6", forHTTPHeaderField: "feature_content_limit")
            }
           
            if UserDefaults.standard.integer(forKey: "is_season_available") == 1 {
               request.setValue("1", forHTTPHeaderField: "season_info")
            }
            request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
            if Device.IS_IPAD {
                request.setValue("5", forHTTPHeaderField: "feature_sec_limit")
            }
            else {
                request.setValue("5", forHTTPHeaderField: "feature_sec_limit")
            }
            request.setValue("1", forHTTPHeaderField: "result_type")
            request.setValue(secOffSet, forHTTPHeaderField: "feature_sec_offset")
            request.setValue("mobile", forHTTPHeaderField: "platform")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    postCompleted(false, "Error", 0, [homeData])
                    return
                }
                
                do {
                    //let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                    let parseJSON = try JSONDecoder().decode(HomePageMainData.self, from: data)
                    
                    if let success = parseJSON.code {
                        if success == 448{
                            postCompleted(false, "Authentication Failure", 0, movieDataAllHome)
                        }
                        else
                        {
                            self.appD.mySectionId = [String]()
                            self.appD.mySectionList = [String]()
                            self.appD.totalContent = [String]()
                            //
                            var movieDataAll = [[ContentData]]()
                            var movieData = [ContentData]()
                            
                            if let myBoard = parseJSON.section_name{
                                if myBoard.count == 0 {
                                    self.appD.index_sec = 0
                                    postCompleted(false, "Error", 0, [homeData])
                                    return
                                }
                                for index:Int in 0  ..< myBoard.count {
                                    
                                    let lojson = myBoard[index]
                                    
                                    
                                    guard let myData = lojson.data else {
                                        postCompleted(false, "Error", 0, [homeData])
                                        return
                                    }
                                    var itemCount:Int!
                                    itemCount = myData.count
                                    if itemCount > 0{
                                        if myData[0].content_types_id == "1" || myData[0].content_types_id == "3" || myData[0].content_types_id == "4" || myData[0].content_types_id == "5" || myData[0].content_types_id == "6" ||
                                            myData[0].is_play_list == "1" {
                                            
                                            let dataCount = itemCount
                                            //                                        self.appD.totalContent.append(String(itemCount))
                                            
                                            var checkCount = 5
                                            
                                            if(self.targetName == "Sango TV"){
                                                checkCount = 10
                                            }
                                            
                                            
                                            if itemCount < checkCount{
                                                itemCount = myData.count
                                            }
                                            else{
                                                itemCount = checkCount
                                            }
                                            
                                            for index:Int in 0  ..< itemCount {
                                                
                                                var json = myData[index]
                                                
                                                var poster:String
                                                
                                                if let posterCheck = json.poster_url
                                                {
                                                    poster = posterCheck
                                                    if index == 0{
                                                        
                                                        let fileUrl = NSURL(string: myData[0].poster_url ?? "")
                                                        
                                                        
                                                        let nsd = NSData(contentsOf: fileUrl! as URL)
                                                        
                                                        if nsd != nil{
                                                            
                                                            let image = UIImage(data: nsd! as Data)
                                                            contentImageWidth = image?.size.width ?? 0
                                                            contentImageHeight = image?.size.height ?? 0
                                                        }
                                                        else{
                                                            
                                                            let defaults = UserDefaults.standard
                                                            let key = "DurgaHeight" + String(describing: self.appD.index_sec)
                                                            defaults.set("potrait", forKey: key )
                                                            defaults.synchronize()
                                                        }
                                                    }
                                                }
                                                else
                                                {
                                                    poster = ""
                                                }
                                                json.poster_url = poster
                                                if json.content_types_id == "1" || json.content_types_id == "2" || json.content_types_id == "3" || json.content_types_id == "4" || json.content_types_id == "5" || json.content_types_id == "6" || json.is_play_list == "1" {
                                                    
                                                    movieData.append(json)
                                                }
                                            }
                                            movieDataHome = HomePageData(contentData: movieData, banner_section_list: parseJSON.banner_section_list ?? [], title: lojson.title ?? "", section_id: lojson.section_id ?? "", section_type: "", contentDataCount: dataCount ?? 0, contentImageHeight: contentImageHeight, contentImageWidth: contentImageWidth)
                                            
                                            //                                        self.appD.index_sec = self.appD.index_sec + 1
                                            movieDataAll.append(movieData)
                                            movieData.removeAll()
                                            movieDataAllHome.append(movieDataHome)
                                        }
                                        else{
                                        }
                                        
                                    }
                                }
                                
                            }
                            
                            let myBoardnew = parseJSON.banner_section_list ?? []
                            self.appD.bannerDeatils.removeAll()
                            self.appD.bannerDeatils = myBoardnew
                            self.appD.myBannerUrl.removeAll()
                            for index:Int in 0  ..< myBoardnew.count {
                                let lojson = myBoardnew[index]
                                self.appD.myBannerUrl.append(lojson.image_path ?? "")
                            }
                            
                            postCompleted(true, "Data Received", parseJSON.section_count ?? 0, movieDataAllHome)
                            //postCompleted(true, "Please check your email for password reset.", [])
                        }
                    }
                }
                catch let error{
                    print(error)
                    postCompleted(false, "\(error)", 0, [homeData])
                }
            })
            task.resume()
        }
        
    }
    /*=======Related content for aod+vod ===========*/
    
    func getRelatedContent(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:NSMutableArray,_ data1:NSMutableArray) -> ())
    {
        
        self.contentDetails = [ContentDetails]()
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        var _: NSError?
        request.setValue(params["content_id"], forHTTPHeaderField: "content_id")
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["content_stream_id"], forHTTPHeaderField: "content_stream_id")
        if UserDefaults.standard.integer(forKey: "is_season_available") == 1 {
           request.setValue("1", forHTTPHeaderField: "season_info")
        }
        request.setValue(params["language_code"], forHTTPHeaderField: "language_code")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            print("Response: \(String(describing: response))")
            
            
            guard data != nil else {
                print("no data found: \(String(describing: error))")
                postCompleted(false, "Error",[],[])
                return
            }
            
            let strData = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
            print("BodyContentDetails: \(String(describing: strData))")
            
            
            
            guard let d = data else
            {
                return postCompleted(false, "Error",[],[])
                
            }
            var err: NSError?
            
            var json:NSDictionary!
            
            do {
                
                json =  try JSONSerialization.jsonObject(with: data!, options: .mutableLeaves) as? NSDictionary
            }
            catch {
                // report error
                return postCompleted(false, "Error",[],[])
            }
            
            
            
            // Did the JSONObjectWithData constructor return an error? If so, log the error to the console
            if(err != nil) {
                print(err!.localizedDescription)
                let jsonStr = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
                print("Error could not parse JSON: '\(String(describing: jsonStr))'")
                postCompleted(false, "Error",[],[])
            }
            else {
                
                // The JSONObjectWithData constructor didn't return an error. But, we should still
                // check and make sure that json has a value using optional binding.
                if let parseJSON = json {
                    
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? NSNumber {
                        
                        if success == 200{
                            let exp : NSArray = (parseJSON["contentData"] as? NSArray) ?? []
                            let arrRelatedContent_Vod = NSMutableArray()
                            let arrRelatedContent_Aod = NSMutableArray()
                            for index in 0..<exp.count{
                                let jsonObj = exp[index] as! NSDictionary
                                let relatedContet = RelatedContentBO()
                                _ = RelatedContentBO()
                                _ = RelatedContentBO()
                                if let movie_id = jsonObj["movie_id"] as? String
                                {
                                    relatedContet.movieId = movie_id
                                }
                                else
                                    
                                {
                                    relatedContet.movieId = ""
                                }
                                if let c_permalink = jsonObj["c_permalink"] as? String
                                {
                                    relatedContet.c_permalink = c_permalink
                                }
                                else
                                    
                                {
                                    relatedContet.c_permalink = ""
                                }
                                if let casting = jsonObj["casting"] as? String
                                {
                                    relatedContet.casting = casting
                                }
                                else
                                    
                                {
                                    relatedContet.casting = ""
                                }
                                
                                if let casts = jsonObj["casts"] as? String
                                {
                                    relatedContet.casts = casts
                                }
                                else
                                    
                                {
                                    relatedContet.casts = ""
                                }
                                relatedContet.content_banner = ""
                                if let content_banner = jsonObj["content_banner"] as? String
                                {
                                    relatedContet.content_banner = content_banner
                                }
                                
                                relatedContet.content_category_value = ""
                                if let content_category_value = jsonObj["content_category_value"] as? String
                                {
                                    relatedContet.content_category_value = content_category_value
                                }
                                relatedContet.content_details = ""
                                if let content_details = jsonObj["content_details"] as? String
                                {
                                    relatedContet.content_details = content_details
                                }
                                relatedContet.content_permalink = ""
                                if let content_permalink = jsonObj["content_permalink"] as? String
                                {
                                    relatedContet.content_permalink = content_permalink
                                }
                                relatedContet.content_title = ""
                                if let content_title = jsonObj["content_title"] as? String
                                {
                                    relatedContet.content_title = content_title
                                }
                                relatedContet.content_type_id = ""
                                if let content_type_id = jsonObj["content_type_id"] as? String
                                {
                                    relatedContet.content_type_id = content_type_id
                                }
                                
                                if let content_types_id = jsonObj["content_types_id"] as? String
                                {
                                    relatedContet.content_types_id = content_types_id
                                }
                                else
                                    
                                {
                                    relatedContet.content_types_id = ""
                                }
                                if let data_type = jsonObj["data_type"] as? String
                                {
                                    relatedContet.data_type = data_type
                                }
                                else
                                    
                                {
                                    relatedContet.data_type = ""
                                }
                                if let defaultResolution = jsonObj["defaultResolution"] as? String
                                {
                                    relatedContet.defaultResolution = defaultResolution
                                }
                                else
                                    
                                {
                                    relatedContet.defaultResolution = ""
                                }
                                if let display_name = jsonObj["display_name"] as? String
                                {
                                    relatedContet.display_name = display_name
                                }
                                else
                                    
                                {
                                    relatedContet.display_name = ""
                                }
                                if let episode_number = jsonObj["episode_number"] as? String
                                {
                                    relatedContet.episode_number = episode_number
                                }
                                else
                                    
                                {
                                    relatedContet.episode_number = ""
                                }
                                if let full_release_date = jsonObj["full_release_date"] as? String
                                {
                                    relatedContet.full_release_date = full_release_date
                                }
                                else
                                    
                                {
                                    relatedContet.full_release_date = ""
                                }
                                if let full_movie = jsonObj["full_movie"] as? String
                                {
                                    relatedContet.full_movie = full_movie
                                }
                                else
                                    
                                {
                                    relatedContet.full_movie = ""
                                }
                                if let genres = jsonObj["genres"] as? String
                                {
                                    relatedContet.genres = genres
                                }
                                else
                                    
                                {
                                    relatedContet.genres = ""
                                }
                                if let is_converted = jsonObj["is_converted"] as? String
                                {
                                    relatedContet.is_converted = is_converted
                                }
                                else
                                    
                                {
                                    relatedContet.is_converted = ""
                                }
                                if let is_episode = jsonObj["is_episode"] as? String
                                {
                                    relatedContet.is_episode = is_episode
                                }
                                else
                                    
                                {
                                    relatedContet.is_episode = ""
                                }
                                if let is_landscape = jsonObj["is_landscape"] as? String
                                {
                                    relatedContet.is_landscape = is_landscape
                                }
                                else
                                    
                                {
                                    relatedContet.is_landscape = ""
                                }
                                if let movie_stream_id = jsonObj["movie_stream_id"] as? String
                                {
                                    relatedContet.movie_stream_id = movie_stream_id
                                }
                                else
                                    
                                {
                                    relatedContet.movie_stream_id = ""
                                }
                                if let movie_uniq_id = jsonObj["movie_uniq_id"] as? String
                                {
                                    relatedContet.movie_uniq_id = movie_uniq_id
                                }
                                else
                                    
                                {
                                    relatedContet.movie_uniq_id = ""
                                }
                                if let parent_content_title = jsonObj["parent_content_title"] as? String
                                {
                                    relatedContet.parent_content_title = parent_content_title
                                }
                                else
                                    
                                {
                                    relatedContet.parent_content_title = ""
                                }
                                if let payment_type = jsonObj["payment_type"] as? String
                                {
                                    relatedContet.payment_type = payment_type
                                }
                                else
                                    
                                {
                                    relatedContet.payment_type = ""
                                }
                                if let permalink = jsonObj["permalink"] as? String
                                {
                                    relatedContet.permalink = permalink
                                }
                                else
                                    
                                {
                                    relatedContet.permalink = ""
                                }
                                if let poster = jsonObj["poster"] as? String
                                {
                                    relatedContet.poster = poster
                                }
                                else
                                    
                                {
                                    relatedContet.poster = ""
                                }
                                if let ppv = jsonObj["ppv"] as? String
                                {
                                    relatedContet.ppv = ppv
                                }
                                else
                                    
                                {
                                    relatedContet.ppv = ""
                                }
                                if let ppv_plan_id = jsonObj["ppv_plan_id"] as? String
                                {
                                    relatedContet.ppv_plan_id = ppv_plan_id
                                }
                                else
                                    
                                {
                                    relatedContet.ppv_plan_id = ""
                                }
                                if let reviewformonly = jsonObj["reviewformonly"] as? String
                                {
                                    relatedContet.reviewformonly = reviewformonly
                                }
                                else
                                    
                                {
                                    relatedContet.reviewformonly = ""
                                }
                                if let season_number = jsonObj["season_number"] as? String
                                {
                                    relatedContet.season_number = season_number
                                }
                                else
                                    
                                {
                                    relatedContet.season_number = ""
                                }
                                if let short_story = jsonObj["short_story"] as? String
                                {
                                    relatedContet.short_story = short_story
                                }
                                else
                                    
                                {
                                    relatedContet.short_story = ""
                                }
                                if let story = jsonObj["story"] as? String
                                {
                                    relatedContet.story = story
                                }
                                else
                                    
                                {
                                    relatedContet.story = ""
                                }
                                
                                if let stream_uniq_id = jsonObj["stream_uniq_id"] as? String
                                {
                                    relatedContet.stream_uniq_id = stream_uniq_id
                                }
                                else
                                    
                                {
                                    relatedContet.stream_uniq_id = ""
                                }
                                if let title = jsonObj["title"] as? String
                                {
                                    relatedContet.title = title
                                }
                                else
                                    
                                {
                                    relatedContet.title = ""
                                }
                                let season_permalink = jsonObj["season_permalink"] as? String ?? ""
                                relatedContet.season_permalink = season_permalink
                                if let trailer_is_converted = jsonObj["trailer_is_converted"] as? String
                                {
                                    relatedContet.trailer_is_converted = trailer_is_converted
                                }
                                else
                                    
                                {
                                    relatedContet.trailer_is_converted = ""
                                }
                                if let trailer_player = jsonObj["trailer_player"] as? String
                                {
                                    relatedContet.trailer_player = trailer_player
                                }
                                else
                                    
                                {
                                    relatedContet.trailer_player = ""
                                }
                                if let trailer_url = jsonObj["trailer_url"] as? String
                                {
                                    relatedContet.trailer_url = trailer_url
                                }
                                else
                                    
                                {
                                    relatedContet.trailer_url = ""
                                }
                                if let uniq_id = jsonObj["uniq_id"] as? String
                                {
                                    relatedContet.uniq_id = uniq_id
                                }
                                else
                                    
                                {
                                    relatedContet.uniq_id = ""
                                }
                                if let video_duration = jsonObj["video_duration"] as? String
                                {
                                    relatedContet.video_duration = video_duration
                                }
                                else
                                    
                                {
                                    relatedContet.video_duration = ""
                                }
                                if let watch_duration = jsonObj["watch_duration"] as? String
                                {
                                    relatedContet.watch_duration = watch_duration
                                }
                                else
                                    
                                {
                                    relatedContet.watch_duration = ""
                                }
                                
                                let content_form_id: String = (jsonObj["content_form_id"] as? String) ?? ""
                                relatedContet.content_form_id = content_form_id
                                // self.content_types_id = relatedContet.content_types_id
                                
                                if relatedContet.content_types_id == "5" || relatedContet.content_types_id == "6"{
                                    arrRelatedContent_Aod.add(relatedContet)
                                    
                                }
                                else if relatedContet.content_types_id == "1" || relatedContet.content_types_id == "2" || relatedContet.content_types_id == "3" || relatedContet.content_types_id == "4"{
                                    arrRelatedContent_Vod.add(relatedContet)
                                    
                                }else{
                                    //Physical contents
                                }
                                //                                postCompleted(true, "", arrRelatedContent)
                            }
                            postCompleted(true, "", arrRelatedContent_Vod,arrRelatedContent_Aod)
                        }
                            
                        else{
                            
                            postCompleted(false, "Failure",[],[])
                            return
                        }
                        
                    }
                    return
                }
                else {
                    // Woa, okay the json object was nil, something went worng. Maybe the server isn't running?
                    let jsonStr = NSString(data: data!, encoding: String.Encoding.utf8.rawValue)
                    print("Error could not parse JSON: \(String(describing: jsonStr))")
                    postCompleted(false, "Error",[],[])
                    NSLog("5")
                }
            }
        })
        
        task.resume()
    }
    
    //MARK: - postForCheckUserValidity
    func postForCheckUserValidity(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        let defaults = UserDefaults.standard
        let id = defaults.string(forKey: "id")
        
        request.setValue(params["movie_id"], forHTTPHeaderField:"movie_id" )
        request.setValue("show", forHTTPHeaderField: "purchase_type")
        request.setValue(id!, forHTTPHeaderField: "user_id")
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue("0", forHTTPHeaderField: "season_id")
        request.setValue("0", forHTTPHeaderField: "episode_id")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            let _: NSError? = nil
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success == 425 || success == 426 || success == 427 || success == 428 || success == 431)
                        if isEqual == true{
                            if(success == 425){
                                postCompleted(false, "Please activate your subscription to watch video.")
                            }
                            if(success == 426){
                                postCompleted(false, "Please reactivate your subscription to watch video.")
                            }
                            if(success == 427){
                                postCompleted(false, "This video is not allowed to play in your country.")
                            }
                            if(success == 428){
                                postCompleted(false, "Sorry, you have crossed the maximum limit of watching this content.")
                            }
                            if(success == 431){
                                postCompleted(false, "You have already purchased this Content Earlier.")
                            }
                        }
                        else
                        {
                            if(parseJSON["code"] as? Int == 429 || parseJSON["code"] as? Int == 430){
                                if(parseJSON["status"] as? String == "OK" && parseJSON["code"] as? Int == 429 )
                                {
                                    postCompleted(true, "User")
                                }
                                else {
                                    if(parseJSON["msg"] as? String == "Unpaid") {
                                        postCompleted(true, "No")
                                    }
                                    else {
                                        postCompleted(true, (parseJSON["msg"] as? String)!)
                                    }
                                }
                            }
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    //MARK: - postPurchase
    func postPurchase(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[PurchaseModel]) -> ()) {
        
        if  Storage.fileExists("PurchaseHistory\(params["user_id"] ?? "").json", in: .caches) {
            let data = Storage.retrieve("PurchaseHistory\(params["user_id"] ?? "").json", from: .caches, as: Data())
            let jsonData = try! JSONDecoder().decode([PurchaseModel].self, from: data)
            postCompleted(true, "Data Received", jsonData)
        }
        else {
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
            
            self.purchasemodel = [PurchaseModel]()
            var _:Int = 0
            
            var request = URLRequest(url: URL(string: url)!)
            let session = URLSession.shared
            request.httpMethod = "POST"
            
            
            request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
            request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    postCompleted(false, "Error",[PurchaseModel]())
                    return
                }
                var json:NSDictionary!
                do {
                    json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                    if let parseJSON = json {
                        NSLog("1")
                        // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                        if let success = parseJSON["code"] as? Int {
                            NSLog("2")
                            let isEqual = (success != 200)
                            if isEqual == true{
                                NSLog("3")
                                postCompleted(false, "Authentication Failure",[PurchaseModel]())
                            }
                            else
                            {
                                let myBoard: NSArray = parseJSON["section"] as! NSArray
                                
                                for index:Int in 0  ..< myBoard.count {
                                    
                                    let json = myBoard[index] as? NSDictionary ?? NSDictionary()
                                    
                                    let invoice_id = json["invoice_id"] as? String ?? ""
                                    let transaction_date = json["transaction_date"] as? String ?? ""
                                    let amount = json["amount"] as? String ?? ""
                                    let transaction_status = json["transaction_status"] as? String ?? ""
                                    let currency_symbol = json["currency_symbol"] as? String ?? ""
                                    let currency_code = json["currency_code"] as? String ?? ""
                                    let id = json["id"] as? String ?? ""
                                    let movie_name  = json["movie_name"] as? String ?? ""
                                    let expiry_dateppv = json["expiry_dateppv"] as? String ?? ""
                                    let statusppv = json["statusppv"] as? String ?? ""
                                    let Content_type = json["Content_type"] as? String ?? ""
                                    let plan_name = json["plan_name"] as? String ?? ""
                                    let plan_duration = json["plan_duration"] as? String ?? ""
                                    let transaction_for = json["transaction_for"] as? String ?? ""
                                    
                                    let movie:PurchaseModel = PurchaseModel(invoice_id: invoice_id, transaction_date: transaction_date, amount: amount, transaction_status: transaction_status, currency_symbol: currency_symbol, currency_code: currency_code, id: id, movie_name: movie_name, expiry_dateppv: expiry_dateppv, statusppv: statusppv, Content_type: Content_type, plan_name: plan_name, plan_duration: plan_duration, transaction_for: transaction_for)
                                    
                                    
                                    
                                    self.purchasemodel.append(movie)
                                    
                                    
                                }
                                let data = try JSONEncoder().encode(self.purchasemodel)
                                if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                                    Storage.addObject(data, to: .caches, as: "PurchaseHistory\(params["user_id"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                                }
                                postCompleted(true, "Data Received",self.purchasemodel)
                                
                                self.purchasemodel.removeAll()
                                
                            }
                            
                        }
                        return
                    }
                    else {
                        postCompleted(false, "Error",[PurchaseModel]())
                    }
                }
                catch {
                    postCompleted(false, "Error",[PurchaseModel]())
                }
                
            })
            
            task.resume()
        }
    }
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for getting ip address......
     */
    //MARK: - postForCountry
    func postForCountry(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "GET"
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if parseJSON["ip"] != nil
                    {
                        if let success = parseJSON["ip"] as? String {
                            let isEqual = (success != "")
                            if isEqual == false{
                                postCompleted(false, "Data Received")
                            }
                            else
                            {
                                let myBoard: String = parseJSON["ip"] as! String
                                self.appD.ip = myBoard
                                postCompleted(true, "Data Received")
                            }
                        }
                        return
                    }
                    else {
                        postCompleted(true, "Data Received")
                    }
                }
                else
                {
                    postCompleted(true, "Data Received")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function   for check for country restriction......
     
     */
    //MARK: - postrestrictForCountry
    func postrestrictForCountry(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "GET"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(self.appD.ip, forHTTPHeaderField: "ip")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(true, "Data Received")
                return
            }
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if parseJSON["code"] != nil
                    {
                        if let success = parseJSON["code"] as? Int {
                            if success == 454{
                                postCompleted(false, "Restrictions")
                            }
                            if success == 410{
                                postCompleted(false, "failure")
                            }
                            else if success == 200{
                                var myBoard: String = ""
                                if let con = parseJSON["country"] as? String
                                {
                                    myBoard = con
                                }else
                                {
                                    myBoard = "IN"
                                }
                                self.appD.country = myBoard
                                postCompleted(true, "Data Received")
                            }
                            else{
                                postCompleted(false, "Restrictions")
                            }
                        }
                        return
                    }
                    else {
                        postCompleted(false, "Wrong")
                    }
                }
                else
                {
                    postCompleted(false, "Wrong")
                }
            }
            catch {
                postCompleted(false, "Wrong")
            }
        })
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called for getting internet speed
     */
    //MARK: - postForImage / check internet speed
    func postForImage(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
  
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Sorry, you have crossed the maximum limit of watching this content.")
                        }
                        else
                        {
                            postCompleted(true, (parseJSON["image_url"] as? String)!)
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for social login
     */
    
    //MARK: - getSocialRegistered
    func getSocialRegistered(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        var _:String?
        request.setValue(params["email"], forHTTPHeaderField: "email")
        if params["fb_userid"] != nil {
            request.setValue(params["fb_userid"], forHTTPHeaderField: "fb_userid")
            //  userId = params["fb_userid"]
        } else {
            request.setValue(params["gplus_userid"], forHTTPHeaderField: "fb_userid")
            // userId = params["gplus_userid"]
        }
        request.setValue(params["name"], forHTTPHeaderField: "name")
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            _ = error
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? NSNumber {
                        if success == 200{
                            let defaults = UserDefaults.standard
                            defaults.set("YES", forKey: "Keylogin")
                            defaults.set(parseJSON["id"] as! String, forKey: "id")
                            defaults.set(parseJSON["email"] as! String, forKey: "registeredemail")
                            defaults.set("false", forKey: "subscribed")
                            defaults.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                            defaults.set(parseJSON["display_name"] as? String ?? "", forKey: "display_name")
                            let date = Date()
                            let formatter: DateFormatter = DateFormatter()
                            formatter.dateFormat = "MM-dd-yyyy"
                            defaults.set(formatter.string(from: date), forKey: "loginDate")
                            defaults.synchronize()
                            postCompleted(true, "Logged in.")
                        }
                        else{
                            postCompleted(false, "Authentication Failure")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
   
    //MARK: - getLogin
    func getLogin(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String, _ isFree: String) -> ()) {
        
        self.networkSingleTone.postRequestFunction(url: url, params : params) { (success, error, result) in
           
            if success {
           
                if let parseJSON = result {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? NSNumber {
                        
                        if success == 300{
                            
                            postCompleted(false, "logout","0")
                            
                        }
                            
                        else if success == 200
                        {
                            let defaults = UserDefaults.standard
                            defaults.set("YES", forKey: "Keylogin")
                            defaults.set(parseJSON["id"] as! String, forKey: "id")
                            defaults.set(parseJSON["email"] as! String, forKey: "registeredemail")
                            defaults.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                            defaults.set(parseJSON["display_name"] as? String ?? "", forKey: "display_name")
                            let isSubscribe = parseJSON["isSubscribed"] as? Int
                            if isSubscribe == 1{
                                defaults.set("true", forKey: "subscribed")
                            }else{
                                defaults.set("false", forKey: "subscribed")
                            }
                            let date = Date()
                            let formatter: DateFormatter = DateFormatter()
                            formatter.dateFormat = "MM-dd-yyyy"
                            defaults.set(formatter.string(from: date), forKey: "loginDate")
                            defaults.synchronize()
                            let isFree = parseJSON["isFree"] as! String
                            UserDefaults.standard.set(isFree, forKey: "isFree")
                            postCompleted(true, "Logged in.",isFree)
                        }
                        else if success == 202{
                            postCompleted(false,"202","0")
                        }
                        else{
                            postCompleted(false, "Authentication Failure","0")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error","0")
                }
            } else {
                postCompleted(false, "Error","0")
            }
        }
        
        
    }
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for checking device for login
     */
    //MARK: - checkDevice
    func checkDevice(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue("2", forHTTPHeaderField: "device_type")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        if success == 200{
                            postCompleted(true, "success")
                        }
                        else if success == 450 {
                            let deviceMsg = (parseJSON["msg"] as? String)!
                            postCompleted(true, deviceMsg)
                        }
                        else
                        {
                            postCompleted(false, "Please check your Internet Connection.")
                        }
                        return
                    }
                    else {
                        postCompleted(false, "Error")
                    }
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting register
     */
    //MARK: - getRegistered
    func getRegistered(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? NSNumber {
                        if success == 300{
                            postCompleted(false, "logout")
                        }
                        else if success == 200{
                            let defaults = UserDefaults.standard
                            defaults.set("YES", forKey: "Keylogin")
                            defaults.set(parseJSON["id"], forKey: "id")
                            defaults.set(parseJSON["email"], forKey: "registeredemail")
                            defaults.set("false", forKey: "subscribed")
                            defaults.set(parseJSON["login_history_id"] as! String, forKey: "login_history_id")
                            defaults.set(parseJSON["display_name"] as? String ?? "", forKey: "display_name")
                            let date = Date()
                            let formatter: DateFormatter = DateFormatter()
                            formatter.dateFormat = "MM-dd-yyyy"
                            defaults.set(formatter.string(from: date), forKey: "loginDate")
                            defaults.synchronize()
                            postCompleted(true, "Logged in.")
                        }
                        else if success == 422{
                            postCompleted(false, "422")
                        }
                        else if success == 202{
                            postCompleted(false,"202")
                        }
                        else{
                            postCompleted(false, "Authentication Failure")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting search result
     */
    //MARK: - getSearchResult
    var searchTask : URLSessionDataTask!
    var session = URLSession.shared
    func getSearchResult(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[SearchModel]) -> ()) {
        
        //stop parallel task at the same time
        if self.searchTask != nil{
            if self.searchTask.state == URLSessionTask.State.running
            {
                session.invalidateAndCancel()
                self.searchTask.cancel()
            }
        }
        
        var c = url
        let searchData = params["q"]!
        c = c + "?q=\(searchData)"
        c = c.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!
        var request = URLRequest(url: URL(string: c)!)
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["offset"], forHTTPHeaderField: "offset")
        request.setValue(params["limit"], forHTTPHeaderField: "limit")
        if UserDefaults.standard.integer(forKey: "is_season_available") == 1 {
           request.setValue("1", forHTTPHeaderField: "season_info")
        }
        request.setValue(UserDefaults.standard.string(forKey: "LangChoose")!, forHTTPHeaderField: "lang_code")
        request.setValue(UserDefaults.standard.string(forKey: "id") ?? "", forHTTPHeaderField: "user_id")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        searchTask = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error", [SearchModel]())
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? NSNumber {
                        if success == 200{
                            
                            self.appD.isSearch = false
                            let item: String = parseJSON["item_count"] as! String
                            //if params["offset"] == "1"{
                            self.searchResult.removeAll(keepingCapacity: false)
                            // }
                            if(Int(String(item))! > 0) {
                                self.searchResult.removeAll()
                                let myBoard: NSArray = parseJSON["search"] as! NSArray
                                
                                for index:Int in 0  ..< myBoard.count {
                                    
                                    let json:NSDictionary = myBoard[index] as! NSDictionary
                                    self.story = json["story"] as? String ?? ""
                                    let series_number = json["series_number"] as? String ?? ""
                                    self.movieID = json["movie_id"] as? String ?? "No Details Provided"
                                    
                                    if let epDetails = json["episode_title"] as? String{
                                        if epDetails == ""{
                                            self.movieName = json["name"] as? String ?? "No Details Provided"
                                        }
                                        else{
                                            self.movieName = epDetails
                                        }
                                    }
                                    else{
                                        self.movieName = json["name"] as? String ?? "No Details Provided"
                                    }
                                    self.release_date = json["release_date"] as? String ?? ""
                                    let posterImage = json["poster_url"] as? String ?? ""
                                    
                                    if let epDetails = json["genre"] as? String
                                    {
                                        self.movieGenre = epDetails
                                        var genSt = self.movieGenre.replacingOccurrences(of: "[", with: "", options: NSString.CompareOptions.literal, range: nil)
                                        genSt = genSt.replacingOccurrences(of: "]", with: "", options: NSString.CompareOptions.literal, range: nil)
                                        genSt = genSt.replacingOccurrences(of: "\"", with: "", options: NSString.CompareOptions.literal, range: nil)
                                        self.movieGenre = genSt
                                    }
                                    else
                                    {
                                        self.movieGenre = ""
                                    }
                                    self.desc = json["story"] as? String ?? "No Details"
                                    if(self.desc == "")
                                    {
                                        self.desc = "No Details"
                                    }
                                    self.content_types_id = json["content_types_id"] as? String ?? "No Details"
                                    self.displayName = json["display_name"] as? String ?? "No Details"
                                    self.videoURL = json["video_url"] as? String ?? ""
                                    self.permaLink = json["permalink"] as? String ?? ""
                                    self.video_duration = json["video_duration"] as? String ?? ""
                                    self.is_episode = json["is_episode"] as? String ?? ""
                                    
                                    var is_ppv:Bool = false
                                    //var is_adv:Bool = false
                                    
                                    if let permCheck = json["is_ppv"] as? Int
                                    {
                                        if permCheck == 1
                                        {
                                            is_ppv = true
                                        }else
                                        {
                                            is_ppv = false
                                        }
                                    }
                                    self.embedUrl = json["embeddedUrl"] as? String ?? ""
                                    self.muvi_uniq_id = json["muvi_uniq_id"] as? String ?? ""
                                    self.movie_stream_uniq_id = json["movie_stream_uniq_id"] as? String ?? ""
                                    self.thirdparty_url = json["thirdparty_url"] as? String ?? ""
                                    let season_permalink =  json["season_permalink"] as? String ?? ""
                                    if self.content_types_id == "1" || self.content_types_id == "3" || self.content_types_id == "4" || self.content_types_id == "5" || self.content_types_id == "6"
                                    {
                                        let searchData :SearchModel = SearchModel(movieID: self.movieID, movieName: self.movieName, posterImage: posterImage, movieGenre: self.movieGenre, permaLink: self.permaLink, desc: self.desc, content_types_id: self.content_types_id, displayName: self.displayName, videoURL: self.videoURL, is_episode: self.is_episode,isPPV:is_ppv,story: self.story,embeddedUrl: self.embedUrl,muvi_uniq_id:self.muvi_uniq_id,movie_stream_uniq_id:self.movie_stream_uniq_id,thirdparty_url:self.thirdparty_url,series_number:series_number,video_duration:self.video_duration,release_date:self.release_date, season_permalink: season_permalink)
                                        self.searchResult.append(searchData)
                                    }
                                    
                                }
                                postCompleted(true, "Data Received", self.searchResult)
                            }
                            else
                            {
                                self.searchResult.removeAll(keepingCapacity: false)
                                postCompleted(true, "Data Received", self.searchResult)
                            }
                        }
                        else{
                            postCompleted(false, "Authentication Failure", [SearchModel]())
                        }
                        //                        postCompleted(true, "Data Received", self.searchResult)
                    }
                    return
                }
                else {
                    postCompleted(false, "Error", [SearchModel]())
                }
            }
            catch {
                postCompleted(false, "Error", [SearchModel]())
            }
        })
        self.searchTask.resume()
    }
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting devicelist
     */
    //MARK: - getDeiveList
    func getDeiveList(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[DeviceModel]) -> ()) {
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
        _ = [Content]()
        var deviceList:[DeviceModel] = [DeviceModel]()
        var request = URLRequest(url: URL(string: url)!)
        let sessionConfiguration = URLSessionConfiguration.default
        let session = URLSession(configuration: sessionConfiguration)
        let queue = DispatchQueue.global(qos: .background)
        
        request.httpMethod = "POST"
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["device"], forHTTPHeaderField: "device")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        queue.async(execute: {
            
            
            self.task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                guard let data = data else {
                    postCompleted(false, "Error",[DeviceModel]())
                    return
                }
                //var json:NSDictionary!
                do {
                    //json =  try! JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                    let parseJSON = try JSONDecoder().decode(DeviceData.self, from: data)
                    
                    if let success = parseJSON.code {
                        if success == 200{
                            deviceList.removeAll()
                            guard let myBoard = parseJSON.device_list else {
                                return
                            }
                            for index:Int in 0  ..< myBoard.count {
                                var json = myBoard[index]
                                json.device_info =  json.device_info ?? ""
                                json.flag = json.flag ?? ""
                                json.device = json.device ?? ""
                                deviceList.append(json)
                            }
                            postCompleted(true, "Data Received",deviceList)
                        }
                        else{
                            postCompleted(false, "Authentication Failure",[DeviceModel]())
                        }
                    }
                }
                catch {
                    postCompleted(false, "Error",[DeviceModel]())
                }
            })
            self.task.resume()
        })
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for remove device
     */
    //MARK: - removeDevice
    func removeDevice(params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        
        let request = NSMutableURLRequest(url: NSURL(string: url)! as URL)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["device"], forHTTPHeaderField: "device")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let _: [String: Any] = params
        let task = session.dataTask(with: request as URLRequest, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        if success == 200{
                            
                            postCompleted(true, (parseJSON["msg"] as? String)!)
                        }
                        else
                        {
                            postCompleted(false, "Please check your Internet Connection.")
                        }
                        return
                    }
                    else {
                        postCompleted(false, "Error")
                    }
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting cast details
     */
    //MARK: - getCastDetails
    func getCastDetails(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[CastModel]) -> ()) {
        
        if  Storage.fileExists("getCelibrity\(params["lang_code"] ?? "")\(params["movie_id"] ?? "").json", in: .caches) {
            let data = Storage.retrieve("getCelibrity\(params["lang_code"] ?? "")\(params["movie_id"] ?? "").json", from: .caches, as: Data())
            let jsonData = try! JSONDecoder().decode([CastModel].self, from: data)
            postCompleted(true, "Data Received", jsonData)
            
        }
        else {
            
            var request = URLRequest(url: URL(string: url)!)
            let session = URLSession.shared
            var castData:[CastModel] = [CastModel]()
            request.httpMethod = "POST"
            request.setValue(params["movie_id"], forHTTPHeaderField: "movie_id")
            request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
            request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
            request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
            request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"),forHTTPHeaderField: "country")
            request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
                
                guard let data = data else {
                    postCompleted(false, "Error",[CastModel]())
                    return
                }
                do {
                    let parseJSON = try JSONDecoder().decode(CastData.self, from: data)
                    //try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                    
                    if let success = parseJSON.code {
                        if success == 200{
                            guard let myBoard = parseJSON.celibrity else {
                                return
                            }
                            for index:Int in 0  ..< myBoard.count {
                                var json = myBoard[index]
                                json.name = json.name ?? ""
                                json.permalink = json.permalink ?? ""
                                json.cast_type = json.cast_type ?? ""
                                json.celebrity_image = json.celebrity_image ?? ""
                                castData.append(json)
                            }
                            let data = try JSONEncoder().encode(castData)
                            if UserDefaults.standard.bool(forKey: "APIDataCaching") {
                                Storage.addObject(data, to: .caches, as: "getCelibrity\(params["lang_code"] ?? "")\(params["movie_id"] ?? "").json", withExpireTime: .milliseconds(UserDefaults.standard.integer(forKey: "APIDataCachingExpireTime")))
                            }
                            postCompleted(true, "Data Received",castData)
                        }
                        else{
                            postCompleted(false, "Data Received",[CastModel]())
                        }
                    }
                }
                catch {
                    postCompleted(false, "Error",[CastModel]())
                }
            })
            task.resume()
        }
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting profile details
     */
    //MARK: - getProfileDetails
    func getProfileDetails(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:ProfileModel) -> ()) {
        
        var _: ProfileModel?
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error", ProfileModel(code: 0, status: "", msg: "Failure", displayName: "", email: "", image: "", country: "", language: "", birth_date: "", gender: ""))
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure", ProfileModel(code: 0, status: "", msg: "Failure", displayName: "", email: "", image: "", country: "", language: "", birth_date: "", gender: ""))
                        }
                        else
                        {
                            let displayname = parseJSON["display_name"] as? String ?? ""
                            let defaults = UserDefaults.standard
                            
                            defaults.set(displayname, forKey: "display_name")
                            let isSubscribe = parseJSON["isSubscribed"] as! Int
                            if isSubscribe == 1{
                                defaults.set("true", forKey: "subscribed")
                            }else{
                                defaults.set("false", forKey: "subscribed")
                            }
                            let displayemail = parseJSON["email"] as? String ?? ""
                            let displayImage = parseJSON["profile_image"] as? String ?? ""
                            let con_name = parseJSON["custom_country"] as? String ?? ""
                            var lang_name = ""
                            let birth_date = parseJSON["custom_date_of_bith"] as? String ?? ""
                            let gender = parseJSON["custom_gender"] as? String ?? ""

                            if let l_name = parseJSON["custom_languages"] as? NSArray {
                                if l_name.count > 0 {
                                    
                                    lang_name = l_name[0] as! String
                                }
                                else{
                                    lang_name = ""
                                }
                            }
                            self.profileData = ProfileModel(code: success, status: "Success", msg: "Success", displayName: displayname, email: displayemail, image: displayImage, country: con_name, language: lang_name, birth_date: birth_date, gender: gender)
                            postCompleted(true, "Data Received", self.profileData!)
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error", ProfileModel(code: 0, status: "", msg: "Failure", displayName: "", email: "", image: "", country: "", language: "", birth_date: "", gender: ""))
                }
            }
            catch {
                // report error
            }
        })
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for updating profile
     */
    //MARK: - updateProfileinfo
    func updateProfileInfo(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()){
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["name"], forHTTPHeaderField: "name")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        
        
        if params["password"] != ""{
            request.setValue(params["password"], forHTTPHeaderField: "password")
            request.setValue(params["current_password"], forHTTPHeaderField: "current_password")
            
        }
        request.setValue(params["mobile_number"], forHTTPHeaderField: "mobile_number")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            let _: NSError? = nil
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, parseJSON["msg"] as? String ?? "Authentication Failure")
                        }
                        else
                        {
                            postCompleted(true, "Data Received")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    
    func updateProfileInfoKru(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()){
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["name"], forHTTPHeaderField: "name")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["custom_date_of_bith"], forHTTPHeaderField: "custom_date_of_bith")
        request.setValue(params["custom_gender"], forHTTPHeaderField: "custom_gender")
        
        if params["password"] != ""{
            request.setValue(params["password"], forHTTPHeaderField: "password")
            request.setValue(params["current_password"], forHTTPHeaderField: "current_password")
            
        }
        //        if params["password"] != "" {
        //            request.setValue(params["password"], forHTTPHeaderField: "password")
        //        }
        request.setValue(params["mobile_number"], forHTTPHeaderField: "mobile_number")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        //        let jsonParameter: [String: Any] = params
        //        do {
        //            request.httpBody = try JSONSerialization.data(withJSONObject: jsonParameter)
        //        } catch let error {
        //
        //            print(error.localizedDescription)
        //
        //        }
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            let err: NSError? = nil
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, parseJSON["msg"] as? String ?? "Authentication Failure")
                        }
                        else
                        {
                            postCompleted(true, "Data Received")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    /*
     =======code updated by Sujit on oct15,2018 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting Trailerdetails
     */
    //MARK: - getTrailerDetailsApi
    func getTrailerDetailsApi(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data: MuviPlayerModel) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["muvi_uniq_id"], forHTTPHeaderField: "muvi_uniq_id")
        request.setValue("2", forHTTPHeaderField: "license_type")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        if let c = UserDefaults.standard.string(forKey: "id"){
            
            request.setValue(c, forHTTPHeaderField: "user_id")
        }
       
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                
                postCompleted(false, "Error", MuviPlayerModel())
                return
            }
            do {
               /* let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary ?? NSDictionary()
                if (json["code"] as? Int ?? 0) == 200{
                    let json1 = json["data"] as? NSDictionary ?? NSDictionary()
                    
                    let trailerArray = json1["trailer_details"] as? NSArray ?? NSArray()
                   
                    if trailerArray.count > 0
                    {
                        let dict:NSDictionary = trailerArray[0] as? NSDictionary ?? NSDictionary()
                        
                        let videoUrl = dict["trailer_url"] as? String ?? ""
                        let hls_url = dict["hls_url"] as? String ?? ""
                        let licenseUrl = dict["license_url"] as? String ?? ""
                        let thirdPartyUrl = dict["third_party_url"] as? String ?? ""
                        let chromecastLicenseUrl = dict["chromecast_license_url"] as? String ?? ""
                        
                        let studioAapprovedUrl = dict["studio_approved_url"] as? String ?? ""

                        let videoSubtitle = dict["subTitle"] as? NSArray ?? NSArray()
                        var subtitleData = [Subtitle]()
                        let obj = Subtitle(url: "nil", code: "", language: "OFF")
                        subtitleData.append(obj)
                        for index in 0..<videoSubtitle.count{
                            let currentSubtitle = videoSubtitle[index] as? NSDictionary ?? NSDictionary()
                            let subtitleURL = currentSubtitle["url"] as? String ?? ""
                            let subtitleCode = currentSubtitle["code"] as? String ?? ""
                            let subtitleLanguageID = currentSubtitle["language_subtitle_id"] as? String ?? ""
                            let subtitleLanguage = currentSubtitle["language"] as? String ?? ""
                            
                            let subtitle = Subtitle(url: subtitleURL, code: subtitleCode, language_subtitle_id: subtitleLanguageID, language: subtitleLanguage)
                            subtitleData.append(subtitle)
                        }
                        
                        let defaultVideoResolution = dict["trailer_resolution"] as? String ?? ""
                        let videoresolutions = dict["video_resolution"] as? NSArray ?? NSArray()
                        var resolutionData = [VideoResolutionModel]()
                        for index in 0..<videoresolutions.count{
                            let currentResolution = videoresolutions[index] as? NSDictionary ?? NSDictionary()
                            let resolutionURL = currentResolution["url"] as? String ?? ""
                            let resolutionName = currentResolution["resolution"] as? String ?? ""
                            let resolution = VideoResolutionModel(resolution: resolutionName, url: resolutionURL)
                            resolutionData.append(resolution)
                        }
                        let contentUniqID  = params["muvi_uniq_id"] ?? ""
                        
                        let muviPlayerData = MuviPlayerModel(videoURL: videoUrl, hls_url: hls_url, played_length: "0", waterMark: WaterMarkModel(), videoResolution: resolutionData, subtitleData: subtitleData, thirdparty_url: thirdPartyUrl, licenseUrl: licenseUrl, chromecastLicenseUrl: chromecastLicenseUrl, download_status: 0, contentUniqID: contentUniqID, streamUniqID: "", seasonID: "", contentTypesID: "2", studioApprovedUrl: studioAapprovedUrl, defaultVideoResolution: defaultVideoResolution)
                        postCompleted(true, "Data Recieved", muviPlayerData)
                    }else{
                        postCompleted(false, "Error", MuviPlayerModel())
                    }
                    
                }
                else{
                    postCompleted(false, "Error", MuviPlayerModel())
                }*/
            }
            catch {
                // report error
                postCompleted(false, "Error", MuviPlayerModel())
            }
            
        })
        task.resume()
    }
    
    
    /*
     =======code updated by Sujit on feb21,2019 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting getLastSeenDetilsApi
     */
    //MARK: - getTrailerDetailsApi
    func getLastSeenDetilsApi(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data: LastSeenModel) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["movie_uniq_id"], forHTTPHeaderField: "movie_uniq_id")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        if let c = UserDefaults.standard.string(forKey: "id"){
            
            request.setValue(c, forHTTPHeaderField: "user_id")
        }
        else{
            
        }
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                
                self.lastSeenData = LastSeenModel(code: 0, status: "", msg: "Failure",series_no: "", last_seen_stream_uniq_id: "",last_seen_muvi_uniq_id:"",completd_status:0,next_episodes:[])
                postCompleted(false, "Error", self.lastSeenData!)
                return
            }
            var json:NSDictionary!
            let err: NSError? = nil
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                // Did the JSONObjectWithData constructor return an error? If so, log the error to the console
                if(err != nil) {
                    self.lastSeenData = LastSeenModel(code: 0, status: "", msg: "Failure",series_no: "", last_seen_stream_uniq_id: "",last_seen_muvi_uniq_id:"",completd_status: 0,next_episodes:[])
                    postCompleted(false, "Error in Data Fetching", self.lastSeenData!)
                }
                else {
                    if let parseJSON = json {
                        // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                        if let success = parseJSON["code"] as? Int {
                            if success != 200{
                                
                                self.lastSeenData = LastSeenModel(code: 0, status: "", msg: "Failure",series_no: "", last_seen_stream_uniq_id: "",last_seen_muvi_uniq_id:"",completd_status:0,next_episodes:[])
                                postCompleted(false, (parseJSON["msg"] as? String)!, self.lastSeenData!)
                            }
                            else
                            {
                                
                                
                                //let stream_uniq_id = parseJSON["stream_uniq_id"] as? String ?? ""
                                let last_seen_stream_uniq_id = parseJSON["last_seen_stream_uniq_id"] as? String ?? ""
                                let last_seen_muvi_uniq_id = parseJSON["last_seen_muvi_uniq_id"] as? String ?? ""
                                let series_no = parseJSON["series_no"] as? String ?? ""
                                let completd_status = parseJSON["completd_status"] as? Int ?? 0
                                if (parseJSON["next_episodes"] as? NSArray) != nil
                                {
                                    let next_episodes:NSArray = parseJSON["next_episodes"] as! NSArray
                                    
                                    self.stream_Unique_ids = [StreamUniquId]()
                                    
                                    for index:Int in 0 ..< next_episodes.count
                                    {
                                        let dict:NSDictionary = next_episodes[index] as! NSDictionary
                                        
                                        var stream_unique_id:String = ""
                                        
                                        
                                        if let con = dict["stream_uniq_id"] as? String                                {
                                            stream_unique_id = con
                                        }
                                        
                                        
                                        let obj = StreamUniquId(stream_uniq_id: stream_unique_id)
                                        self.stream_Unique_ids.append(obj)
                                    }
                                }
                                else
                                {
                                    let obj = StreamUniquId(stream_uniq_id: "")
                                    self.stream_Unique_ids.append(obj)
                                }
                                self.lastSeenData = LastSeenModel(code: 0, status: "", msg: "Sucess",series_no: series_no,last_seen_stream_uniq_id: last_seen_stream_uniq_id,last_seen_muvi_uniq_id: last_seen_muvi_uniq_id,completd_status:completd_status,next_episodes:self.stream_Unique_ids)
                                postCompleted(true, "Data Recieved", self.lastSeenData!)
                                
                                
                            }
                        }
                        return
                    }
                    else {
                        self.lastSeenData = LastSeenModel(code: 0, status: "", msg: "Failure",series_no: "", last_seen_stream_uniq_id: "",last_seen_muvi_uniq_id:"",completd_status: 0,next_episodes:[])
                        postCompleted(false, "Error", self.lastSeenData!)
                    }
                }
                
            }
            catch {
                
            }
        })
        task.resume()
    }
    
    func getmediaqueueWebService(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ prevMedia: MediaQueueModel, _ nextMedia: MediaQueueModel) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue("1", forHTTPHeaderField: "content_info")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.setValue(UserDefaults.standard.string(forKey: "id"), forHTTPHeaderField: "user_id")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error", MediaQueueModel(), MediaQueueModel())
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        
                        if success != 200{
                            postCompleted(false, "", MediaQueueModel(), MediaQueueModel())
                        }
                        else
                        {
                            // Next Media Info
                            let next_media_info = parseJSON["next_media_info"] as? NSDictionary ?? NSDictionary()
                            
                            let content_title = next_media_info["content_title"] as? String ?? ""
                            let content_types_id = next_media_info["content_types_id"] as? String ?? ""
                            let content_uniq_id = next_media_info["content_uniq_id"] as? String ?? ""
                            let stream_uniq_id = next_media_info["stream_uniq_id"] as? String ?? ""
                            let default_poster = next_media_info["default_poster"] as? String ?? ""
                            let description = next_media_info["description"] as? String ?? ""
                            let duration = next_media_info["duration"] as? String ?? ""
                            let nextMediaInfo = MediaQueueModel(content_title: content_title, content_types_id: content_types_id, content_uniq_id: content_uniq_id, stream_uniq_id: stream_uniq_id, default_poster: default_poster, isPurchased: false, description: description ,duration: duration)
                            
                            // Previous Media Info
                            let prev_media_info = parseJSON["previous_media_info"] as? NSDictionary ?? NSDictionary()
                            
                            let prev_content_title = prev_media_info["content_title"] as? String ?? ""
                            let prev_content_types_id = prev_media_info["content_types_id"] as? String ?? ""
                            let prev_content_uniq_id = prev_media_info["content_uniq_id"] as? String ?? ""
                            let prev_stream_uniq_id = prev_media_info["stream_uniq_id"] as? String ?? ""
                            let prev_default_poster = prev_media_info["default_poster"] as? String ?? ""
                            let prev_description = prev_media_info["description"] as? String ?? ""
                            let prev_duration = prev_media_info["duration"] as? String ?? ""
                            let prevMediaInfo = MediaQueueModel(content_title: prev_content_title, content_types_id: prev_content_types_id, content_uniq_id: prev_content_uniq_id, stream_uniq_id: prev_stream_uniq_id, default_poster: prev_default_poster, isPurchased: false, description: prev_description ,duration: prev_duration)
                            
                            postCompleted(true, (parseJSON["msg"] as? String ?? ""), prevMediaInfo, nextMediaInfo )
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error", MediaQueueModel(), MediaQueueModel())
                }
            }
            catch {
                postCompleted(false, "Error", MediaQueueModel(), MediaQueueModel())
            }
        })
        task.resume()
    }
    
    
    
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting videodetails
     */
    //MARK: - getVideoDetailsApi
    func getVideoDetailsApi(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:VideoDetailsModel, _ resolutionData: [videoDetails]) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["content_uniq_id"], forHTTPHeaderField: "content_uniq_id")
        request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        if let x = UserDefaults.standard.string(forKey: "InternetSpeed") {
            request.setValue(x, forHTTPHeaderField: "internet_speed")
        }
        else {
            request.setValue("1.0", forHTTPHeaderField: "internet_speed")
        }
        
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        if let c = UserDefaults.standard.string(forKey: "id"){
            
            request.setValue(c, forHTTPHeaderField: "user_id")
        }
        else{
            
        }
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                
                self.videoData = VideoDetailsModel(code: 0, status: "", msg: "Failure", videoUrl: "", trailerUrl: "", playedLength: "", licenceUrl: "",studio_approved_url:"",is_offline:0,download_status:0,videoResolution:"", adActive: "", channel_id: self.channel_id, ad_network_id: self.ad_network_id, midroll_values: "",thirdparty_url:"", startAds: self.startAds, midAds: self.midAds, endAds: self.endAds,video_card_enabled:0)
                postCompleted(false, "Error", self.videoData!, [videoDetails]())
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success != 200)
                        if isEqual == true{
                            self.videoData = VideoDetailsModel(code: 0, status: "", msg: "Failure", videoUrl: "", trailerUrl: "", playedLength: "", licenceUrl: "",studio_approved_url:"",is_offline:0,download_status:0,videoResolution:"", adActive: "", channel_id: self.channel_id, ad_network_id: self.ad_network_id, midroll_values: "",thirdparty_url:"", startAds: self.startAds, midAds: self.midAds, endAds: self.endAds,video_card_enabled:0)
                            postCompleted(false, (parseJSON["msg"] as? String ?? ""), self.videoData!, [videoDetails]())
                        }
                        else
                        {
                            var videoUrl = parseJSON["videoUrl"] as? String ?? ""
                            let video_card_enabled = parseJSON["has_video_card"] as? Int ?? 0
                            let trailerUrl = parseJSON["trailerUrl"] as? String ?? ""
                            let studio_approved_url:String = parseJSON["studio_approved_url"] as? String ?? ""
                            self.videoResolution = parseJSON["videoResolution"] as? String ?? "Auto"
                            self.licenceUrl = parseJSON["licenseUrl"] as? String ?? ""
                            self.thirdparty_url = json["thirdparty_url"] as? String ?? ""
                            
                            var played_length = parseJSON["played_length"] as? String ?? "0"
                            if played_length == "" {
                                played_length = "0"
                            }
                            self.is_offline = parseJSON["is_offline"] as? Int ?? 0
                            self.download_status = parseJSON["download_status"] as? Int ?? 0
                            // let def = UserDefaults.standard
                            UserDefaults.standard.setValue(self.download_status, forKey: "download_status")
                            UserDefaults.standard.setValue(self.is_offline, forKey: "is_offline")
                            self.appD.streamMsg = parseJSON["msg"] as? String ?? ""
                            self.appD.isContentFree = parseJSON["is_free"] as! Int
                            let streamRestrict = UserDefaults.standard.string(forKey: "isStream")
                            if streamRestrict == "1" {
                                self.appD.streaming_restriction = parseJSON["streaming_restriction"] as? Int ?? 0
                            }
                            if let myBoard: NSDictionary = parseJSON["adsDetails"] as? NSDictionary {
                                //_ = myBoard["adActive"] as? String ?? ""
                                
                                if let myB: NSArray = myBoard["adNetwork"] as? NSArray {
                                    for index:Int in 1  ..< myB.count {
                                        let json:NSDictionary = myB[index] as! NSDictionary
                                        self.channel_id = json["channel_id"] as? String ?? ""
                                        self.ad_network_id = json["ad_network_id"] as? String ?? ""
                                    }
                                }
                                if let boards: NSDictionary = myBoard["adsTime"] as? NSDictionary {
                                    self.midroll_values = boards["midroll_values"] as? String ?? ""
                                    self.startAds = boards["start"] as? Int ?? 0
                                    self.midAds = boards["mid"] as? Int ?? 0
                                    self.endAds = boards["end"] as? Int ?? 0
                                    
                                }
                            }
                            
                            Controller.videoDetailsModel.removeAll()
                            self.appD.videoDetailsModel = [videoDetails]()
                            var resolutionData = [videoDetails]()
                            if (parseJSON["videoDetails"] as? NSArray) != nil
                            {
                                let videoDetailsModelArray:NSArray = parseJSON["videoDetails"] as! NSArray
                                
                                
                                
                                for index:Int in 0 ..< videoDetailsModelArray.count
                                {
                                    let dict:NSDictionary = videoDetailsModelArray[index] as! NSDictionary
                                    
                                    var resolution:String = ""
                                    var url:String = ""
                                    
                                    if let con = dict["resolution"] as? String                                {
                                        resolution = con
                                    }
                                    else if let con = dict["resolution"] as? Int
                                    {
                                        resolution = String(con)
                                    }
                                    url = dict["url"] as? String ?? ""
                                    let obj = videoDetails(resolution: resolution, url: url)
                                    self.appD.videoDetailsModel.append(obj)
                                    resolutionData.append(obj)
                                }
                            }
                            
                            if UserDefaults.standard.bool(forKey: "always_play_best") && !videoUrl.contains(".mpd"){
                                videoUrl = self.appD.videoDetailsModel.count > 0 ? self.appD.videoDetailsModel[0].url : videoUrl
                            }
                            
                            
                            let watermarkDetails:NSDictionary = parseJSON["is_watermark"] as! NSDictionary
                            var waterStatus = watermarkDetails["status"] as? Int ?? 0
                            var wateremail = false
                            var waterip = false
                            var waterdate = false
                            
                            if waterStatus == 1{
                                if let w_email = watermarkDetails["email"] as? String
                                {
                                    if w_email == "1"{
                                        wateremail = true
                                    }
                                    else
                                    {
                                        wateremail = false
                                    }
                                }
                                else{
                                    wateremail = false
                                }
                                
                                if let w_ip = watermarkDetails["ip"] as? String
                                {
                                    if w_ip == "1"{
                                        waterip = true
                                    }else
                                    {
                                        waterip = false
                                    }
                                }
                                else{
                                    waterip = false
                                }
                                
                                if let w_status = watermarkDetails["date"] as? String
                                {
                                    if w_status == "1"{
                                        waterdate = true
                                    }else
                                    {
                                        waterdate = false
                                    }
                                }
                                else{
                                    waterdate = false
                                }
                            }
                            else{
                                waterStatus = 0
                                wateremail = false
                                waterip = false
                                waterdate = false
                            }
                            
                            Controller.waterObject = WaterMarkOutPut(waterStatus:waterStatus, wateremail: wateremail, waterip: waterip, waterdate: waterdate)
                            
                            
                            if let con = parseJSON["subTitle"] as? NSArray
                            {
                                
                                Controller.SubtitleModel.removeAll()
                                print("sujit before subtitle array:-\(Controller.SubtitleModel)")
                                //Controller.SubtitleModel = [Subtitle]()
                                let obj = Subtitle(url: "nil", code: "", language: "OFF")
                                Controller.SubtitleModel.append(obj)
                                var subTitleArray:NSArray = NSArray()
                                subTitleArray = NSMutableArray(array: con)
                                print("sujit after subtitle array:-\(Controller.SubtitleModel)")
                                
                                
                                if subTitleArray.count > 0{
                                    
                                    for index:Int in 0 ..< subTitleArray.count
                                    {
                                        let dict:NSDictionary = subTitleArray[index] as! NSDictionary
                                        
                                        let url:String = dict["url"] as? String ?? ""
                                        let code:String = dict["code"] as? String ?? ""
                                        let language:String = dict["language"] as? String ?? ""
                                        let obj = Subtitle(url: url, code: code, language: language)
                                        Controller.SubtitleModel.append(obj)
                                    }
                                }
                                else
                                {
                                    Controller.SubtitleModel.removeAll()
                                    let obj = Subtitle(url: "nil", code: "", language: "OFF")
                                    Controller.SubtitleModel.append(obj)
                                }
                            }
                            else
                            {
                                Controller.SubtitleModel.removeAll()
                                let obj = Subtitle(url: "nil", code: "", language: "OFF")
                                Controller.SubtitleModel.append(obj)
                            }
                            self.videoData = VideoDetailsModel(code: success, status: "Success", msg: "Success", videoUrl: videoUrl, trailerUrl: trailerUrl, playedLength: played_length,licenceUrl: self.licenceUrl,studio_approved_url:studio_approved_url,is_offline:self.is_offline,download_status:self.download_status, videoResolution:self.videoResolution, adActive: "", channel_id: self.channel_id, ad_network_id: self.ad_network_id, midroll_values: self.midroll_values, thirdparty_url: self.thirdparty_url, startAds: self.startAds, midAds: self.midAds, endAds: self.endAds,video_card_enabled: video_card_enabled)
                            postCompleted(true, "Data Recieved", self.videoData!, resolutionData)
                        }
                    }
                    return
                }
                else {
                    self.videoData = VideoDetailsModel(code: 0, status: "", msg: "Failure", videoUrl: "", trailerUrl: "", playedLength: "",licenceUrl:"",studio_approved_url:"",is_offline:0,download_status:0, videoResolution:"", adActive: "", channel_id: self.channel_id, ad_network_id: self.ad_network_id, midroll_values: "", thirdparty_url: "", startAds: self.startAds, midAds: self.midAds, endAds: self.endAds,video_card_enabled:0)
                    postCompleted(false, "Error", self.videoData!, [videoDetails]())
                }
            }
            catch {
                self.videoData = VideoDetailsModel(code: 0, status: "", msg: "Failure", videoUrl: "", trailerUrl: "", playedLength: "",licenceUrl:"",studio_approved_url:"",is_offline:0,download_status:0, videoResolution:"", adActive: "", channel_id: self.channel_id, ad_network_id: self.ad_network_id, midroll_values: "", thirdparty_url: "", startAds: self.startAds, midAds: self.midAds, endAds: self.endAds,video_card_enabled:0)
                postCompleted(false, "Error", self.videoData!, [videoDetails]())
            }
        })
        task.resume()
    }
    
    
    /// For One Player
    /// - Parameters:
    ///   - params: parameter dictionary
    ///   - url: URL for the API Call
    ///   - postCompleted: to get the response
    func getVideoDetailsWebService(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data: MuviPlayerModel) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["content_uniq_id"], forHTTPHeaderField: "content_uniq_id")
        request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue("2", forHTTPHeaderField: "license_type")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.setValue((UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0"), forHTTPHeaderField: "internet_speed")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(UserDefaults.standard.string(forKey: "id") ?? "", forHTTPHeaderField: "user_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                
                postCompleted(false, "Error", MuviPlayerModel())
                return
            }
            do {
                /*let json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary ?? NSDictionary()
                
                if((json["code"] as? Int ?? 0) == 200){
                    let videoUrl = json["videoUrl"] as? String ?? ""
                    let hls_url = json["hls_url"] as? String ?? ""
                    let licenseUrl = json["licenseUrl"] as? String ?? ""
                    let thirdPartyUrl = json["thirdparty_url"] as? String ?? ""
                    let played_length = json["played_length"] as? String ?? ""
                    let download_status = json["download_status"] as? Int ?? 0
                    let chromecastLicenseUrl = json["chromecast_license_url"] as? String ?? ""
                    let defaultVideoResolution = json["videoResolution"] as? String ?? ""
                    let studioApprovedUrl = json["studio_approved_url"] as? String ?? ""
                    
                    let watermark = json["is_watermark"] as? NSDictionary ?? NSDictionary()
                    let watermarkStatus = watermark["status"] as? Int ?? 0
                    let watermarkEmail = Int(watermark["email"] as? String ?? "0")
                    let watermarkIP = Int(watermark["ip"] as? String ?? "0")
                    let watermarkDate = Int(watermark["date"] as? String ?? "0")
                    let watermarkData = WaterMarkModel(status: watermarkStatus, email: watermarkEmail ?? 0, ip: watermarkIP ?? 0, date: watermarkDate ?? 0)
                    
                    let videoresolutions = json["videoDetails"] as? NSArray ?? NSArray()
                    var resolutionData = [VideoResolutionModel]()
                    for index in 0..<videoresolutions.count{
                        let currentResolution = videoresolutions[index] as? NSDictionary ?? NSDictionary()
                        let resolutionURL = currentResolution["url"] as? String ?? ""
                        let resolutionName = currentResolution["resolution"] as? String ?? ""
                        let resolution = VideoResolutionModel(resolution: resolutionName, url: resolutionURL)
                        resolutionData.append(resolution)
                    }
                    
                    let videoSubtitle = json["subTitle"] as? NSArray ?? NSArray()
                    var subtitleData = [Subtitle]()
                    let obj = Subtitle(url: "nil", code: "", language: "OFF")
                    subtitleData.append(obj)
                    if (params["download"] ?? "0" == "0"){
                        Controller.SubtitleModel.removeAll()
                        Controller.SubtitleModel.append(obj)
                    }
                    
                    for index in 0..<videoSubtitle.count{
                        let currentSubtitle = videoSubtitle[index] as? NSDictionary ?? NSDictionary()
                        let subtitleURL = currentSubtitle["url"] as? String ?? ""
                        let subtitleCode = currentSubtitle["code"] as? String ?? ""
                        let subtitleLanguageID = currentSubtitle["language_subtitle_id"] as? String ?? ""
                        let subtitleLanguage = currentSubtitle["language"] as? String ?? ""
                        
                        let subtitle = Subtitle(url: subtitleURL, code: subtitleCode, language_subtitle_id: subtitleLanguageID, language: subtitleLanguage)
                        subtitleData.append(subtitle)
                        if (params["download"] ?? "0" == "0"){
                            Controller.SubtitleModel.append(subtitle)
                        }
                    }
                    
                    self.appD.streamMsg = json["msg"] as? String ?? ""
                    let streamRestrict = UserDefaults.standard.string(forKey: "isStream")
                    if streamRestrict == "1" {
                        self.appD.streaming_restriction = json["streaming_restriction"] as? Int ?? 0
                    }
                    
                    let hasVideoCard = json["has_video_card"] as? Int ?? 0
                    
                    let contentUniqID  = params["content_uniq_id"] ?? ""
                    let streamUniqID   = params["stream_uniq_id"] ?? ""
                
                    let muviPlayerData = MuviPlayerModel(videoURL: videoUrl, hls_url: hls_url, played_length: played_length, waterMark: watermarkData, videoResolution: resolutionData, subtitleData: subtitleData, thirdparty_url: thirdPartyUrl, licenseUrl: licenseUrl, chromecastLicenseUrl: chromecastLicenseUrl, download_status: download_status, contentUniqID: contentUniqID, streamUniqID: streamUniqID, seasonID: "", contentTypesID: "", studioApprovedUrl: studioApprovedUrl, defaultVideoResolution: defaultVideoResolution, hasVideoCard: hasVideoCard)
                    
                    postCompleted(true, "", muviPlayerData)
                }
                else{
                    postCompleted(false, "Error", MuviPlayerModel())
                }*/
            }
            catch {
                postCompleted(false, "Error", MuviPlayerModel())
            }
        })
        task.resume()
    }
    
    
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for checking subscription
     */
    //MARK: - checkPPVSubscription
    func checkPPVSubscription(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:PPVCheckModel) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        var guest_user = ""
        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
            guest_user = "1"
        }else{
            guest_user = "0"
        }
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue(guest_user, forHTTPHeaderField: "is_a_guestuser")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                self.PPVData = PPVCheckModel(code: 0, status: "", msg: "Failure")
                postCompleted(false, "Error", self.PPVData!)
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success == 425 || success == 426 || success == 427 || success == 428 || success == 429 || success == 430 || success == 431 || success == 811 )
                        if isEqual == true{
                            self.PPVData = PPVCheckModel(code: success, status: (parseJSON["status"] as? String)!, msg: (parseJSON["msg"] as? String)!)
                            postCompleted(true, "Data Recieved", self.PPVData!)
                        }
                        else if success == 639{
                            self.PPVData = PPVCheckModel(code: 429, status: "OK", msg: "")
                            postCompleted(true, "Data Recieved", self.PPVData!)
                        }
                        else
                        {
                            self.PPVData = PPVCheckModel(code: 0, status: "", msg: "Failure")
                            postCompleted(false, "No Video Url", self.PPVData!)
                        }
                    }
                    return
                }
                else {
                    self.PPVData = PPVCheckModel(code: 0, status: "", msg: "Failure")
                    postCompleted(false, "Error", self.PPVData!)
                }
            }
            catch {
                // report error
            }
        })
        
        task.resume()
    }
    /*
     =======code updated by Santanu on May18,2017 (only function name change(keeping eye on nomenclature)) and comment (what's the purpose)===================
     this function called  for getting forgot password link
     */
    //MARK: - forgot password
    func forgotPost(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["email"], forHTTPHeaderField: "email")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success == 418)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            postCompleted(true, "Please check your email for password reset.")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    //MARK: - Call for video card information
    //===========================================================
    func cardInfoApi(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data: [PollInfoModel]) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
//        var guest_user = ""
//        if UserDefaults.standard.string(forKey: "UserIdForGuest") != nil {
//            guest_user = "1"
//        }else{
//            guest_user = "0"
//        }
//        for index:Int in 0  ..< params.keys.count {
//            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
//        }
//        request.setValue(guest_user, forHTTPHeaderField: "is_a_guestuser")
        request.addValue(params["authToken"]!, forHTTPHeaderField: "authToken")
        request.addValue(params["stream_unique_id"]!, forHTTPHeaderField: "stream_unique_id")
        request.addValue(params["user_id"]!, forHTTPHeaderField: "user_id")
        request.addValue(params["lang_code"]!, forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error", [PollInfoModel]())
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        
                        if success != 200{
                            postCompleted(false, "Error", [PollInfoModel]())
                        }else{
                            var pollInfoModel = [PollInfoModel]()
                            let myBoard = parseJSON["polling_card_info"] as? NSArray ?? NSArray()
                            for index:Int in 0  ..< myBoard.count {
                                let json1 = myBoard[index] as? NSDictionary ?? NSDictionary()
                                let pollType = json1["poll_type"] as? String ?? ""
                                let pollId  = json1["poll_id"] as? String ?? ""
                                let question = json1["question"] as? String ?? ""
                                
                                if pollType == "1"{
                                    var answerArr = [AnswerModel] ()
                                    let answerOptions = json1["answer_options"] as? NSArray ?? NSArray()
                                    
                                    for j in 0  ..< answerOptions.count {
                                        let ansDict = answerOptions[j] as? NSDictionary ?? NSDictionary()
                                        let ansModel = AnswerModel()
                                        ansModel.option = ansDict["option"] as? String ?? ""
                                        ansModel.option_id = ansDict["option_id"] as? String ?? ""
                                        answerArr.append(ansModel)
                                    }
                                    
                                     /*"selected_answer": {
                                        "option_id": "",
                                        "option": ""
                                    }*/
                                    let selectedAnswer = json1["selected_answer"] as? NSDictionary ?? NSDictionary()
                                    let option_id = selectedAnswer["option_id"] as?  String ?? ""
                                    let option = selectedAnswer["option"] as?  String ?? ""
                                    
                                    let selectedAnswerData = SelectedOptionModel(option_id: option_id, option: option)
                                    let pollData = PollInfoModel(poll_type: pollType, poll_id: pollId, question: question, answers:answerArr,titTle: "",imageUrl: "",Link: "", selectedAnswer: selectedAnswerData )
                                    pollInfoModel.append(pollData)
                                }else if pollType == "2"{
                                    let tiTle = json1["title"] as? String ?? ""
                                    let imageUrl = json1["image_url"] as? String ?? ""
                                    let externalLink = json1["link"] as? String ?? ""
                                    let pollData = PollInfoModel(poll_type: pollType, poll_id: pollId, question: "", answers:[],titTle: tiTle,imageUrl: imageUrl,Link: externalLink)
                                    pollInfoModel.append(pollData)
                                }
                            }
                            postCompleted(true, "Success", pollInfoModel)
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error", [PollInfoModel]())
                }
            }
            catch {
                // report error
                postCompleted(false, "Error", [PollInfoModel]())
            }
        })
        
        task.resume()
    }
    //=========================================================
    //MARK: - call for SaveCardPollAPI
    //===================================
    func SaveCardInfoApi(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.addValue(params["authToken"]!, forHTTPHeaderField: "authToken")
        request.addValue(params["stream_unique_id"]!, forHTTPHeaderField: "stream_unique_id")
        request.addValue(params["poll_type"]!, forHTTPHeaderField: "poll_type")
        request.addValue(params["poll_id"]!, forHTTPHeaderField: "poll_id")
        request.addValue(params["option_id"]!, forHTTPHeaderField: "option_id")
        request.addValue(params["user_id"]!, forHTTPHeaderField: "user_id")
        request.addValue(params["lang_code"]!, forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        if success != 200{
                        
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            postCompleted(true, "Sucess")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    //===================================
    //MARK: - call for Rating
    func postForRate(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[ContentForRate],_ showrating:Int) -> ()) {
        self.titlesForRate = [ContentForRate]()
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue("lastupload", forHTTPHeaderField: "orderby")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error",[ContentForRate](), 1)
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure",self.titlesForRate, 1)
                        }
                        else
                        {
                            self.showrating = parseJSON["showrating"] as? Int ?? 1
                            let myBoard: NSArray = parseJSON["rating"] as! NSArray
                            
                            for index:Int in 0  ..< myBoard.count {
                                
                                let json = myBoard[index] as! NSDictionary
                                
                                var displayname = ""
                                var createddate = ""
                                var rating = ""
                                var review = ""
                                let statusForCMSPart = json["status"] as? String ?? ""
                                
                                if(statusForCMSPart != "0"){
                                    if json["display_name"] as? String == nil
                                    {
                                        displayname = "Unknown User"
                                    }else{
                                        displayname = json["display_name"] as? String ?? ""
                                    }
                                    createddate = json["created_date"] as? String ?? ""
                                    rating = json["rating"] as? String ?? ""
                                    review = json["review"] as? String ?? ""
                                    let movie:ContentForRate = ContentForRate(display_name: displayname, created_date: createddate, rating: rating, review: review, statusForCMSPart:statusForCMSPart)
                                    self.titlesForRate.append(movie)
                                }
                            }
                            postCompleted(true, "Data Received",self.titlesForRate,self.showrating)
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error",self.titlesForRate,1)
                }
            }
            catch {
                // report error
            }
        })
        task.resume()
        //        }
    }
    
    //MARK: - getSectionName for getAppHomePage
    func getSectionName( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        print("Called feature content")
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        let isEqual = (success == 448)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            self.appD.mySectionId = [String]()
                            self.appD.mySectionList = [String]()
                            let myBoard: NSArray = parseJSON["SectionName"] as! NSArray
                            for index:Int in 0  ..< myBoard.count {
                                
                                let lojson = myBoard[index] as! NSDictionary
                                self.appD.mySectionList.append(lojson ["title"] as! String)
                                self.appD.mySectionId.append(lojson ["section_id"] as! String)
                            }
                            postCompleted(true, "Please check your email for password reset.")
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    //MARK: - BufferLogAPI
    var log_id:String = "0"
    var log_unique_id:String = "0"
    var request_data:String = ""
    
    func BufferLogAPI(_ params:Dictionary<String, String>,_ url:String, postcompletd:@escaping (_ success:Bool,_ msg:String) -> ())
    {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        let task = session.dataTask(with: request, completionHandler: {data,response, error -> Void in
            
            var json:NSDictionary!
            guard let data = data else {
                postcompletd(false, "")
                return
            }
            do
            {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                let code = json["code"] as! Int
                if code == 200
                {
                    self.request_data = json["request_data"] as? String ?? ""
                    self.log_unique_id = json["log_unique_id"] as? String ?? ""
                    self.log_id = json["log_id"] as? String ?? ""
                    postcompletd(true, "")
                }else
                {
                    postcompletd(false, "")
                }
            }
            catch
            {
                postcompletd(false, "")
            }
        })
        task.resume()
    }
    
    //code by dipya for new watch history episode listing
    
    func getListWatchHistoryEpisode( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool,  _ msg: String, _ data:[EpisodeDetails],_ itemCount:Int) -> ()) {
        
        
        self.episodeTiles = [EpisodeDetails]()
        
        let item_count:Int = 0
        
        //itemCount: item_count!
        
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        
        request.httpMethod = "POST"
        
        var _: NSError?
        
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.setValue("NL", forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                
                print("no data found: \(String(describing: error))")
                
                postCompleted(false, "Error",[EpisodeDetails](),item_count)
                
                return
                
            }
            let _: NSError? = nil
            
            var json:NSDictionary!
            
            do {
                
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                _ = "No message"
                
                if let parseJSON = json {
                    
                    NSLog("1")
                    
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    
                    if let success = parseJSON["code"] as? NSNumber {
                        
                        
                        
                        if success == 200{
                            
                            
                            
                            if let  ppvPricingTable: NSDictionary = parseJSON["data"] as? NSDictionary{
                                
                                var name: String
                                
                                var itemCount:Int
                                
                                var is_pp:Bool = false
                                
                                var is_ad:Bool = false
                                
                                if let stringNumber = parseJSON["item_count"] as? Int
                                    
                                {
                                    
                                    itemCount = stringNumber
                                    
                                }
                                    
                                else{
                                    
                                    itemCount = 0
                                    
                                }
                                
                                if let namecheck = parseJSON["name"] as? String
                                    
                                {
                                    
                                    name = namecheck
                                    
                                }
                                    
                                else
                                    
                                {
                                    
                                    name = ""
                                    
                                }
                                
                                if let is_ppv = parseJSON["is_ppv"] as? Int
                                    
                                {
                                    if is_ppv == 1
                                        
                                    {
                                        
                                        is_pp = true
                                        
                                    }
                                        
                                    else
                                        
                                    {
                                        
                                        is_pp = false
                                        
                                    }
                                    
                                }
                                
                                if let is_adv = parseJSON["is_ppv"] as? Int
                                    
                                {
                                    
                                    if is_adv == 1
                                        
                                    {
                                        
                                        is_ad = true
                                        
                                    }
                                        
                                    else{
                                        
                                        is_ad = false
                                        
                                    }
                                    
                                }
                                if let muvi_uniq_id = parseJSON["muvi_uniq_id"] as? String
                                    
                                {
                                    
                                    self.muvi_uniq_id = muvi_uniq_id
                                    
                                }
                                else{
                                    
                                    self.muvi_uniq_id = ""
                                    
                                }
                                let myBoard: NSArray = ppvPricingTable["episode"] as! NSArray
                                
                                for index:Int in 0  ..< myBoard.count {
                                    
                                    let json = myBoard[index] as! NSDictionary
                                    
                                    if let movie_stream_uniq_id = json["movie_stream_uniq_id"] as? String
                                        
                                    {
                                        
                                        self.movie_stream_uniq_id = movie_stream_uniq_id
                                        
                                    }
                                    else{
                                        
                                        self.movie_stream_uniq_id = ""
                                        
                                    }
                                    if let movie_stream_id = json["id"] as? String
                                        
                                    {
                                        
                                        self.movie_stream_id = movie_stream_id
                                        
                                    }
                                        
                                    else
                                        
                                    {
                                        
                                        self.movie_stream_id = ""
                                        
                                    }
                                    //////
                                    
                                    if let series_number = json["series_number"] as? String
                                        
                                    {
                                        self.series_number = series_number
                                        
                                    }
                                        
                                        
                                    else if let series_number = json["series_number"] as? Int
                                        
                                    {
                                        self.series_number = String(series_number)
                                        
                                        
                                    }
                                    else{
                                        self.series_number = ""
                                    }
                                    if let con = json["episode_number"] as? String
                                        
                                    {
                                        
                                        self.episode_number = con
                                        
                                    }
                                    else if let con = json["episode_number"] as? Int
                                        
                                    {
                                        
                                        self.episode_number = String(con)
                                        
                                    }
                                    else
                                        
                                    {
                                        
                                        self.episode_number = ""
                                        
                                    }
                                    
                                    if let full_movie = json["full_movie"] as? String
                                        
                                    {
                                        
                                        self.full_movie = full_movie
                                        
                                    }
                                        
                                    else
                                        
                                    {
                                        
                                        self.full_movie = ""
                                        
                                    }
                                    
                                    if let episode_title = json["episode_title"] as? String
                                        
                                    {
                                        
                                        self.episode_title = episode_title
                                        
                                    }
                                        
                                    else
                                        
                                    {
                                        
                                        self.episode_title = ""
                                        
                                    }
                                    
                                    if let episode_date = json["episode_date"] as? String
                                        
                                    {
                                        
                                        self.episode_date = episode_date
                                        
                                    }
                                        
                                    else
                                        
                                    {
                                        
                                        self.episode_date = ""
                                        
                                    }
                                    
                                    if let episode_story = json["episode_story"] as? String
                                        
                                    {
                                        
                                        self.episode_story = episode_story
                                        
                                    }
                                        
                                    else
                                        
                                    {
                                        
                                        self.episode_story = ""
                                        
                                    }
                                    
                                    if let video_url = json["video_url"] as? String{
                                        
                                        self.video_url = video_url
                                        
                                    }
                                    else{
                                        
                                        self.video_url = ""
                                        
                                    }
                                    
                                    let is_media_published = json["is_media_published"] as? Int ?? 1
                                    if let video_duration = json["video_duration"] as? String
                                        
                                    {
                                        
                                        self.video_duration = video_duration
                                        
                                    }
                                        
                                    else{
                                        
                                        self.video_duration = ""
                                        
                                    }
                                    
                                    if let embeddedUrl = json["embeddedUrl"] as? String
                                        
                                    {
                                        
                                        self.embeddedUrl = embeddedUrl
                                        
                                    }
                                        
                                    else{
                                        
                                        self.embeddedUrl = ""
                                        
                                    }
                                    
                                    if let poster_url = json["poster_url"] as? String
                                        
                                    {
                                        
                                        self.poster_url = poster_url
                                        
                                    }
                                    else{
                                        
                                        self.poster_url = ""
                                        
                                    }
                                    
                                    
                                    self.appD.ppvPlanPriceList = [String]()
                                    
                                    
                                    
                                    if let  ppvPricingTable: NSDictionary = parseJSON["ppv_pricing"] as? NSDictionary{
                                        
                                        if let showppvPricing = ppvPricingTable["show_unsubscribed"] as? String
                                            
                                        {
                                            
                                            self.appD.ppvPlanPriceList.append(showppvPricing)
                                            
                                        }
                                        
                                        if let seasonppvPricing = ppvPricingTable["season_unsubscribed"] as? String
                                            
                                        {
                                            self.appD.ppvPlanPriceList.append(seasonppvPricing)
                                            
                                        }
                                        
                                        
                                        if let episodeppvPricing = ppvPricingTable["episode_unsubscribed"] as? String{
                                            
                                            self.appD.ppvPlanPriceList.append(episodeppvPricing)
                                            
                                        }
                                    }
                                    
                                    let episodeArrayModel:EpisodeDetails = EpisodeDetails(name: name, permalink: "", full_movie: self.full_movie, episode_title: self.episode_title, episode_date: self.episode_date, episode_story: self.episode_story, video_url: self.video_url, video_duration: self.video_duration, poster_url: self.poster_url,movie_stream_uniq_id:self.movie_stream_uniq_id, movie_stream_id : self.movie_stream_id,is_ppv:is_pp,is_adv:is_ad,series_number:self.series_number,episode_number:self.episode_number,is_free:self.isFreeContent,download_status:0,is_converted:"1",is_media_published: is_media_published )
                                    
                                    
                                    
                                    self.episodeTiles.append(episodeArrayModel)
                                    
                                }
                                
                                postCompleted(true, "Data Received",self.episodeTiles,itemCount)
                                
                                
                                
                                self.episodeTiles.removeAll()
                                
                            }
                            
                        }
                            
                        else{
                            
                            NSLog("3")
                            
                            postCompleted(false, "Authentication Failure",[EpisodeDetails](),item_count)
                            
                        }
                        
                    }
                    
                    return
                    
                }
                    
                else {
                    postCompleted(false, "Error",[EpisodeDetails](),item_count)
                }
            }
                
            catch {
                
                postCompleted(false, "Error",[EpisodeDetails](),item_count)
                
            }
        })
        task.resume()
        
    }
    
    func clearWatchHistoryWebService( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue((UserDefaults.standard.string(forKey: "LangChoose") ?? "en"), forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    if let success = parseJSON["code"] as? Int {
                        
                        if success != 200{
                            postCompleted(false, "")
                        }
                        else
                        {
                            postCompleted(true, (parseJSON["msg"] as? String ?? UserDefaults.standard.string(forKey: "watch_history_cleared")!))
                        }
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    
    func noticount( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["device_id"], forHTTPHeaderField: "device_id")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["status"] as? String {
                        if success == "Success"{
                            let defaults = UserDefaults.standard
                            //self.count = parseJSON["count"] as? Int
                            defaults.set(parseJSON["count"] as! String, forKey: "countt") //Int
                            
                            let con = UserDefaults.standard.integer(forKey: "countt")
                            //count = count + con
                            
                            if con == 0{
                                let notify = "Notification"
                                defaults.setValue(notify, forKey: "notify")
                            }else{
                                let notify = "Notification (\(con))"
                                defaults.setValue(notify, forKey: "notify")
                            }
                            defaults.synchronize()
                            postCompleted(true, "Data Received")
                            return
                        }else{
                            postCompleted(false, "Data Received")
                            return
                        }
                        
                    }
                    return
                }
                else {
                    
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        task.resume()
    }
    func getUniqueDeviceIdentifierAsString() -> String {
        let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        var strApplicationUUID = ""
        if let c = SAMKeychain.password(forService: appName, account: "incoding")
        {
            strApplicationUUID = c
            return strApplicationUUID
            
        }
        else{
            strApplicationUUID = (UIDevice.current.identifierForVendor?.uuidString)!
            SAMKeychain.setPassword(strApplicationUUID, forService: appName, account: "incoding")
        }
        return strApplicationUUID
    }
    
    func getFav(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["movie_uniq_id"], forHTTPHeaderField: "movie_uniq_id")
        request.setValue(params["content_type"], forHTTPHeaderField: "content_type")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        print("Add to fav request: \(params)")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        print("Succes: \(success)")
                        
                        if success == 200{
                            postCompleted(true, "successful")
                            
                        }
                        else if success == 448 {
                            postCompleted(true, "alreadyAdded")
                        }
                            
                        else{
                            postCompleted(false, "Please check your Internet Connection.")
                        }
                        
                    }
                    return
                }
                else {
                    
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
            
        })
        
        task.resume()
        
    }
    
    
    //MARK: - MyUploads list used in UploadsVIewController
    func getUploadCOntent(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String,_ data:[ContentY],_ itemCount:Int) -> ()) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd hh:mm:ss a"
        // self.titles = [Content]()
        let item_count:Int = 0
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["category"], forHTTPHeaderField: "category")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        var userId:String = ""
        
        if let con = UserDefaults.standard.string(forKey: "id")
        {
            userId = con
        }
        request.setValue(userId, forHTTPHeaderField: "user_id")
        request.setValue(params["uploaded_content_type"], forHTTPHeaderField: "uploaded_content_type")
        
        
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error",[ContentY](),item_count)
                return
            }
            do {
                //json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                let parseJSON = try JSONDecoder().decode(UploadContentListData.self, from: data)
                print(parseJSON)
                if let con = parseJSON.status
                {
                    if con == 200 {
                        
                        //Dynamically store json data from response
                        Storage.addObject(data, to: .caches, as: "data.json", withExpireTime: .seconds(50))
                        
                        _ = 0//Int(parseJSON.item_count!) ?? 0
                        guard let myBoard = parseJSON.movieList else {
                            return
                        }
                        
                        var titles: [ContentY] = [ContentY]()
                        for index:Int in 0  ..< myBoard.count {
                            
                            var json = myBoard[index]
                            json.content_category_id = json.content_category_id ?? ""
                            json.muvi_uniq_id = json.muvi_uniq_id ?? ""
                            json.name = json.name ?? ""
                            json.movie_stream_uniq_id = json.movie_stream_uniq_id ?? ""
                            json.movie_id = json.movie_id ?? ""
                            json.poster_url = json.poster_url ?? ""
                            json.banner_url = json.banner_url ?? ""
                            json.story = json.story  ?? ""
                            json.permalink = json.permalink ?? ""
                            json.embeddedUrl = json.embeddedUrl ?? ""
                            json.movie_stream_id = json.movie_stream_id ?? ""
                            json.ppv_plan_id = json.ppv_plan_id ?? ""
                            json.full_movie = json.full_movie ?? ""
                            json.release_date = json.release_date ?? ""
                            json.content_types_id = json.content_types_id ?? ""
                            json.is_converted = json.is_converted ?? "0"
                            json.is_ppv = json.is_ppv ?? 0
                            json.video_duration = json.video_duration ?? ""
                            json.content_publish_status = json.content_publish_status ?? 0
                            json.lang_code = json.lang_code ?? "en"
                            json.language = json.language ?? "English"
                            titles.append(json)
                        }
                        print(myBoard.count)
                        
                        postCompleted(true, "Data Received",titles,myBoard.count)//itemCount
                        
                        titles.removeAll()
                    }
                    else {
                        postCompleted(false, "Authentication Failure", [ContentY](),item_count)
                    }
                }
            }
            catch let error{
                print(error)
            }
        })
        task.resume()
    }
    
    
    // Category List
    func getCategoryListWebService( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String, _ data:[CategoryListModel]) -> ()) {
        print("Called feature content")
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(params["content_flag"],forHTTPHeaderField: "content_flag")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error",[CategoryListModel]())
                return
            }
            var json:NSDictionary!
            do {
                
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "Error", [CategoryListModel]())
                            
                        }
                        else
                        {
                            let myBoard: NSArray = parseJSON["category_list"] as! NSArray
                            
                            var CategoryList = [CategoryListModel]()
                            
                            for index:Int in 0  ..< myBoard.count {
                                
                                let json = myBoard[index] as? NSDictionary ?? NSDictionary()
                                
                                let name: String = json["category_name"] as? String ?? ""
                                let permalink: String = json["permalink"] as? String ?? ""
                                let image: String = json["category_img_url"] as? String ?? ""
                                let categoryId: String = json["category_id"] as? String ?? ""
                                
                                
                                let category = CategoryListModel(permalink: permalink, categoryName: name, categoryImage: image, categoryId: categoryId)
                                CategoryList.append(category)
                                
                            }
                            postCompleted(true, "Data Recieved", CategoryList)
                        }
                        
                    }
                    return
                }
            }
            catch {
                postCompleted(false, "Error",[CategoryListModel]())
            }
        })
        task.resume()
    }
    
    // Category List
    func changeVideoAPI( params : Dictionary<String, String>, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String, _ data:String) -> ()) {
        print("Called feature content")
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error","")
                return
            }
            var json:NSDictionary!
            do {
                
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "Error", "")
                            
                        }
                        else
                        {
                            //change_video_path
                            print(parseJSON["change_video_path"] as? String ?? "")
                            postCompleted(true, "Data Recieved", parseJSON["change_video_path"] as? String ?? "")
                        }
                        
                    }
                    return
                }
            }
            catch {
                postCompleted(false, "Error","")
            }
        })
        task.resume()
    }
    
    // Upload Metadata from upload content UGC
    func assignBroadCastToContent( params : Dictionary<String, String>,posterImage: UIImage, bannerImage: UIImage, url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String, _ data:[UploadMetadataOutputModel]) -> ()) {
        print("Called feature content")
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        
        let boundary = generateBoundaryString()
        
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = self.createRequestBodyWith(filePathKeyPoster: "poster_image", filePathKeyBanner: "banner_image", boundary: boundary, imageForPoster: posterImage, imageForBanner: bannerImage, parameters: params)
        //
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error",[UploadMetadataOutputModel]())
                return
            }
            var json:NSDictionary!
            do {
                
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "Error", [UploadMetadataOutputModel]())
                            
                        }
                        else
                        {
                            
                            var assignBroadCast = [UploadMetadataOutputModel]()
                            
                            let feed_url: String = parseJSON["feed_url"] as? String ?? ""
                            let stream_url: String = json["stream_url"] as? String ?? ""
                            let stream_key: String = json["stream_key"] as? String ?? ""
                            let movie_id: String = json["movie_id"] as? String ?? ""
                            let uniq_id: String = json["uniq_id"] as? String ?? ""
                            let movie_stream_uniq_id: String = json["movie_stream_uniq_id"] as? String ?? ""
                            let upload_video_path: String = json["upload_video_path"] as? String ?? ""
                            
                            
                            let outPut = UploadMetadataOutputModel(feedUrl: feed_url, streamUrl: stream_url, streamKey: stream_key, movieId: movie_id, uniqId: uniq_id, movieStreamUniqId: movie_stream_uniq_id, uploadVideoPath: upload_video_path)
                            assignBroadCast.append(outPut)
                            
                            
                            postCompleted(true, "Data Recieved", assignBroadCast)
                        }
                        
                    }
                    return
                }
            }
            catch {
                postCompleted(false, "Error",[UploadMetadataOutputModel]())
            }
        })
        task.resume()
    }
    
    
    // Update Metadata from upload content UGC
    func updateContent( params : Dictionary<String, String>,posterImage: UIImage, bannerImage: UIImage,url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        let boundary = generateBoundaryString()
        
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = self.createRequestBodyWith(filePathKeyPoster: "poster_image", filePathKeyBanner: "banner_image", boundary: boundary, imageForPoster: posterImage, imageForBanner: bannerImage, parameters: params)
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                /*
                 
                 */
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success == 200)
                        if isEqual == true{
                            //message
                            postCompleted(true, parseJSON["msg"] as? String ?? "")
                            
                        }
                        else
                        {
                            
                            postCompleted(false, parseJSON["msg"] as? String ?? "")
                            
                        }
                        
                    }
                    return
                }
            }
            catch let error{
                print(error.localizedDescription)
                postCompleted(false, "error")
            }
        })
        task.resume()
    }
    
    
    
    
    func generateBoundaryString() -> String {
        
        return "Boundary-\(NSUUID().uuidString)"
        
    }
    
    
    func createRequestBodyWith(filePathKeyPoster:String, filePathKeyBanner:String, boundary:String, imageForPoster: UIImage, imageForBanner: UIImage, parameters:[String : Any]) -> Data{
        
        
        
        var body = Data()
        
        
        for (key, value) in parameters {
            
            body.append("--\(boundary)\r\n")
            
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            
            body.append("\(value)\r\n")
            
        }
        body.append("--\(boundary)\r\n")
        
        let mimetype = "image/jpg"
        var imageData = [Data]()
        var fileName = [String]()
        if UserDefaults.standard.imageForKey(key: "imageDefaultsPoster") == nil{
            imageData.append(Data())
            
        }
        else {
            let imageDataForPoster = imageForPoster.jpegData(compressionQuality: 0) //UIImage.jpegData(imageForPoster.fixOrientation(),0)//UIImageJPEGRepresentation(imageForPoster.fixOrientation(), 0)
            imageData.append(imageDataForPoster ?? Data())
            
            let imageDataForBanner = imageForBanner.jpegData(compressionQuality: 0)
            //UIImageJPEGRepresentation(imageForBanner.fixOrientation(), 0)
            
            imageData.append(imageDataForBanner ?? Data())
            
            fileName = [filePathKeyPoster, filePathKeyBanner]
        }
        
        
        for (imageD, file) in zip(imageData, fileName) {
            
            body.append("--\(boundary)\r\n")
            
            body.append("Content-Disposition: form-data; name=\"\(file)\"; filename=\"\(Date().timeIntervalSince1970).jpg\"\r\n")
            
            body.append("Content-Type: \(mimetype)\r\n\r\n")
            
            body.append(imageD)
            body.append("\r\n")
        }
        
        print(parameters)
        body.append("--\(boundary)\r\n")
        
        return body as Data
        
    }
    ///MARK:- API for follow and Unfollow
    // Add Follow
    func addFollow( params : Dictionary<String, String>,url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                /*
                 
                 */
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success == 200)
                        if isEqual == true{
                            //message
                            postCompleted(true, parseJSON["msg"] as? String ?? "")
                            
                        }
                        else
                        {
                            
                            postCompleted(false, parseJSON["msg"] as? String ?? "")
                            
                        }
                        
                    }
                    return
                }
            }
            catch let error{
                print(error.localizedDescription)
                postCompleted(false, "error")
            }
        })
        task.resume()
    }
    //  UnFollow
    func unFollow( params : Dictionary<String, String>,url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String) -> ()) {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            var json:NSDictionary!
            do {
                
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                /*
                 
                 */
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success == 200)
                        if isEqual == true{
                            //message
                            postCompleted(true, parseJSON["msg"] as? String ?? "")
                            
                        }
                        else
                        {
                            
                            postCompleted(false, parseJSON["msg"] as? String ?? "")
                            
                        }
                        
                    }
                    return
                }
            }
            catch let error{
                print(error.localizedDescription)
                postCompleted(false, "error")
            }
        })
        task.resume()
    }
    func getFollowstatus(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ code: Int) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, 0)
                return
            }
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        print("Succes: \(success)")
                        
                        if success == 200{
                            postCompleted(true, parseJSON["code"] as? Int ?? 0)
                            
                        }
                        else if success == 682 {
                            postCompleted(true, parseJSON["code"] as? Int ?? 0)
                        }
                        else if success == 803 {
                            postCompleted(true, parseJSON["code"] as? Int ?? 0)
                        }
                        else
                        {
                            
                            postCompleted(false, 0)
                        }
                        
                    }
                    return
                }
                else {
                    
                    postCompleted(false, 0)
                }
            }
            catch {
                postCompleted(false, 0)
            }
            
        })
        
        task.resume()
        
    }
    
    func getFollowList( params : Dictionary<String, String>,url : String, postCompleted : @escaping ( _ succeeded: Bool, _ msg: String,_ data:[FollowListModel],_ itemCount:Int) -> ()) {
        print("Called feature content")
        var request = URLRequest(url: URL(string: url)!)
        let item_count:Int = 0
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        for index:Int in 0  ..< params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            
            guard let data = data else {
                postCompleted(false, "Error",[FollowListModel](),item_count)
                return
            }
            var json:NSDictionary!
            do {
                
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    
                    if let success = parseJSON["code"] as? Int {
                        
                        let isEqual = (success != 200)
                        if isEqual == true{
                            
                            postCompleted(false, "Error", [FollowListModel](),item_count)
                            
                        }
                        else
                        {
                            let myBoard: NSArray = parseJSON["follow_list"] as! NSArray
                            var followLists = [FollowListModel]()
                            if myBoard.count > 0{
                                
                                
                                for index:Int in 0  ..< myBoard.count {
                                    
                                    let followList = myBoard[index] as? NSDictionary ?? NSDictionary()
                                    
                                    let id: String = followList["unique_id"] as? String ?? ""
                                    let poster: String = followList["poster"] as? String ?? ""
                                    let title: String = followList["title"] as? String ?? ""
                                    var  no_of_followings = ""
                                    no_of_followings = followList["no_of_followings"] as? String ?? ""
                                    if no_of_followings == ""{
                                        no_of_followings = String(followList["no_of_followings"] as? Int ?? 0)
                                        no_of_followings = no_of_followings == "0" ? "" : no_of_followings
                                    }
                                    let is_followed = followList["is_followed"] as? String ?? ""
                                    
                                    
                                    let list = FollowListModel(id: id, poster: poster, title: title, no_of_followings: no_of_followings,is_followed:is_followed)
                                    followLists.append(list)
                                    
                                }
                                postCompleted(true, "Data Recieved", followLists,myBoard.count)
                            }
                            else{
                                postCompleted(true, "Data Not Recieved", [FollowListModel](),0)
                            }
                            
                            
                        }
                        
                    }
                    return
                }
            }
            catch {
                postCompleted(false, "Error",[FollowListModel](),0)
            }
        })
        task.resume()
    }
    /// isSubscribed : function for getting information about user subscription
    /// - Parameter _params: Allows Dictionary
    /// - Parameter url: Allows String
    /// - Parameter postCompleted: Returns Succeeded and Msg
    /// - Returns: Void
    func isSubscribed(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["email"], forHTTPHeaderField: "email")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue( "IN", forHTTPHeaderField: "country")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            
            do {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            let defaults = UserDefaults.standard
                            
                            if((parseJSON["isSubscribed"] as! Int) == 1){
                                defaults.set("true", forKey: "subscribed")
                                postCompleted(true, "Data Received")
                            }else if((parseJSON["isFree"] as! String) == "1"){
                                postCompleted(true, "Data Received")
                            }
                            else if((parseJSON["isFree"] as? String ?? "0") == "1"){
                                postCompleted(true, "Data Received")
                            }
                            else{
                                defaults.set("false", forKey: "subscribed")
                                postCompleted(false, "Data Received")
                            }
                            
                            //postCompleted(true, "Data Received")
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
            
        })
        
        task.resume()
        
    }
    func getStudioPlanList(params:Dictionary<String, String>, url:String, postcompletd:@escaping (_ success:Bool,_ msg:String) -> ())
    {
        
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        
        request.httpMethod = "POST"
        
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(self.appD.country, forHTTPHeaderField: "country")
        request.setValue(UserDefaults.standard.string(forKey: "LangChoose"), forHTTPHeaderField: "lang_code")
        
        
        let task = session.dataTask(with: request, completionHandler: {Data,response, error -> Void in
            
            
            guard Data != nil else {
                
                postcompletd(false, "")
                return
            }
            do
            {
                let json = try JSONSerialization.jsonObject(with: Data!, options: .mutableLeaves) as! NSDictionary
                
                let code = json["code"] as? Int ?? 0
                self.appD.paymentErrorMessage = json["msg"] as? String ?? ""
                if code == 200
                {
                    let myPriceLists: NSArray = json["plans"] as? NSArray ?? NSArray()
                    self.appD.price_array = [String]()
                    self.appD.name_array = [String]()
                    self.appD.description_array = [String]()
                    self.appD.planId_array = [String]()
                    self.appD.currency_array = [String]()
                    self.appD.trial_array = [String]()
                    self.appD.subscriptionPlans.removeAll()
                    for i in 0..<myPriceLists.count {
                        let myResolutions = myPriceLists.object(at: i) as! NSDictionary
                        if (myResolutions["price"] as? String) != nil{
                            
                            let currency = myResolutions["currency"] as? NSDictionary ?? NSDictionary()
                            self.appD.price_array.append((myResolutions["price"] as? String)!)
                            self.appD.name_array.append((myResolutions["name"] as? String)!)
                            self.appD.description_array.append((myResolutions["short_desc"]
                                as? String)!)
                            self.appD.planId_array.append((myResolutions["unique_id"] as? String)!)
                            self.appD.duration_array.append((myResolutions["frequency"] as? String)! + " " + (myResolutions["recurrence"] as? String)!)
                            let currentPlan = PlanListModel(id: myResolutions["id"] as? String ?? "",price: myResolutions["price"] as? String ?? "", name: myResolutions["name"] as? String ?? "", short_desc: myResolutions["short_desc"] as? String ?? "", unique_id: myResolutions["unique_id"] as? String ?? "", frequency: (myResolutions["frequency"] as? String ?? ""), recurrence: (myResolutions["recurrence"] as? String ?? ""), symbol: (currency["symbol"] as? String ?? ""), trial_recurrence: (myResolutions["trial_recurrence"] as? String ?? ""), trial_period: (myResolutions["trial_period"] as? String ?? ""), isSelected: (myResolutions["id"] as? String ?? "" == myResolutions["default_plan"] as? String ?? ""),externalProductId:myResolutions["external_product_id"] as? String ?? "",currency_id:(currency["id"] as? String ?? ""))
                            self.appD.subscriptionPlans.append(currentPlan)
                        }
                        else{
                            
                            
                        }
                        
                    }
                    postcompletd(true, json["msg"] as? String ?? "")
                    return
                }else
                {
                    postcompletd(false, json["msg"] as? String ?? "")
                    return
                }
            }
            catch
            {
                postcompletd(false, "")
                return
            }
            
            
            
        })
        task.resume()
    }
    /// API call for download pdf in Purchase Histoet
    /// postForPdf : post pdf file
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: post data as _succeeded and "_msg
    func postForPdf(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String, _ urlpdf: String ) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["id"], forHTTPHeaderField: "id")
        request.setValue(params["user_id"], forHTTPHeaderField: "user_id")
        request.setValue(params["device_type"], forHTTPHeaderField: "device_type")
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error","")
                return
            }
            
            
            var json:NSDictionary!
            
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, "Authentication Failure","")
                        }
                        else
                        {
                            let urlpdf = parseJSON["section"] as? String ?? ""
                            
                            postCompleted(true, "Data Received",urlpdf)
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error","")
                }
            }
            catch {
                postCompleted(false, "Error","")
            }
        })
        
        task.resume()
        
    }
    /// postForDeletPdf : for delete function
    ///
    /// - Parameters:
    ///   - params: Dictionary
    ///   - url: String
    ///   - postCompleted: post data as _succeeded and _msg
    func postForDeletPdf(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        
        
        request.setValue(UserDefaults.standard.object(forKey: "countryRestrictionValue")! as? String, forHTTPHeaderField: "country")
        request.setValue(self.appD.authToken, forHTTPHeaderField: "authToken")
        request.setValue(params["filepath"], forHTTPHeaderField: "filepath")
        
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            do {
                json =  try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    NSLog("1")
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        NSLog("2")
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            NSLog("3")
                            postCompleted(false, "Authentication Failure")
                        }
                        else
                        {
                            //self.urlpdf = parseJSON["section"] as? String
                            
                            postCompleted(true, "Data Received")
                        }
                        
                    }
                    return
                }
                else {
                    
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
        })
        
        task.resume()
        
    }
    ///API Name : addGuestUser
    //-Used for : add a user as a guestUser
    func addGuestUser(_ params : Dictionary<String, String>, url : String, postCompleted : @escaping (_ succeeded: Bool, _ msg: String) -> ()) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["email"], forHTTPHeaderField: "email")
        request.setValue(params["name"], forHTTPHeaderField: "name")
        request.setValue(UserDefaults.standard.string(forKey: "LangChoose"), forHTTPHeaderField: "lang_code")
        
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = session.dataTask(with: request, completionHandler: {data, response, error -> Void in
            guard let data = data else {
                postCompleted(false, "Error")
                return
            }
            
            var json:NSDictionary!
            
            do {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                
                if let parseJSON = json {
                    // Okay, the parsedJSON is here, let's get the value for 'success' out of it
                    if let success = parseJSON["code"] as? Int {
                        //println("Succes: \(success)")
                        let isEqual = (success != 200)
                        if isEqual == true{
                            postCompleted(false, parseJSON["msg"] as? String ?? "Error")
                        }
                        else
                        {
                            let defaults = UserDefaults.standard
                            let user_id = parseJSON["user_id"] as? String ?? ""
                            defaults.set(user_id, forKey: "UserIdForGuest")
                            postCompleted(true, parseJSON["msg"] as? String ?? "Success")
                        }
                        
                    }
                    return
                }
                else {
                    postCompleted(false, "Error")
                }
            }
            catch {
                postCompleted(false, "Error")
            }
            
        })
        
        task.resume()
        
    }
    
}

extension NSMutableData {
    
    func appendString(string: String) {
        let data = string.data(using: String.Encoding.utf8, allowLossyConversion: true)
        append(data!)
    }
}
extension Data
{
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8){
            append(data)
        }
    }
}

extension String {
    var ns: NSString {
        return self as NSString
    }
    var pathExtension: String? {
        return ns.pathExtension
    }
    var lastPathComponent: String? {
        return ns.lastPathComponent
    }
}

