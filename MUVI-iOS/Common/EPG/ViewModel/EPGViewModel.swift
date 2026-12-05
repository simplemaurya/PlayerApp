//
//  EPGViewModel.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 22/11/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import Foundation
import Muvi6APISDK

class EPGViewModel {
    
    static let shared = EPGViewModel()
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    //Channel List Array
    var channelListArray: [ChannelModel] = [ChannelModel]()
    var dataAarray: [ContentList] = [ContentList]()
    
    var noInternetView: ((Bool) -> ())?
    var noInternet : ((Bool)-> ())?
    var showActivityIndicator: ((Bool)-> ())?
    var showShimmerEffict: ((Bool)-> ())?
    
    
    //Get the EPG Details
  func getEpgChannelDetails(content: ContentList,epgUrlJson: String, completion: @escaping (ChannelModel?) -> Void) {
        guard !epgUrlJson.isEmpty else {
            print("No EPG JSON URL found for content.")
            completion(nil)
            return
        }
        self.showShimmerEffict?(true)
        let channelModel = ChannelModel(content: content)
        
        fetchChannelData(from: epgUrlJson) { result in
            switch result {
            case .success(let responseModel):
                channelModel.channelData = responseModel.data
                if let channelData = responseModel.data?.channel, let schedule = channelData.first?.schedule {
                    channelModel.schedule = schedule
                    let splitSchedule = self.processPrograms(schedule)
                    channelModel.groupedSchedule = self.sortAndGroupSchedule(splitSchedule)
                    print("Grouped Schedule for Channel: \(channelModel.channelName) :: \(channelModel.groupedSchedule)")
                }
                completion(channelModel)
            case .failure(let error):
                print("Failed to fetch EPG data for content: \(error.localizedDescription)")
                self.showShimmerEffict?(false)
                completion(nil)
            }
        }
    }
    
    func getCategoryWiseChannelList(completion: @escaping (Bool) -> Void){
        
        guard Reachability.isConnectedToNetwork() else {
            self.showActivityIndicator?(false)
            self.noInternet?(true)
            completion(false)
            return
        }
        
        self.showActivityIndicator?(true)
        
        let token = UserDefaults.standard.string(forKey: "jwtToken") ?? ""
        guard let liveTvUUID = UserDefaults.standard.string(forKey: "live_tv") else {
            self.showActivityIndicator?(false)
            completion(false)
            return
        }
        
        let apiName = "\(CacheOperation.cacheAPIName.categoryWiseContentList.value + "/id=" + liveTvUUID)"
        
        //Check if any Cache Data Found ::: ======>
        if CacheData.hasCacheData(with: apiName) {
            if let contentListResponse = CacheController.shared.getChannelContentListCacheData(categoryUuid: liveTvUUID) {
                self.processChannelResponse(contentListResponse) { success in
                    completion(success)
                }
            }
        }
        
        ApiGateway.shared.getEPGChannelContentList(categoryUuid: liveTvUUID) { output, response, error in
            DispatchQueue.main.async {
                if let output = output, let response = response {
                    //Save Data to Cache ::: (Intially Time)
                    CacheData.saveCacheData(with: apiName, cacheJson: response)
                    
                    // Process API response
                    self.processChannelResponse(output) { success in
                        completion(success)
                    }
                    
                } else if let error = error {
                    self.showActivityIndicator?(false)
                    completion(false)
                }
            }
        }
    }
    
    // MARK: - Process Channel Response
    private func processChannelResponse(_ response: EPGChannelOutputResponse?, completion: @escaping (Bool) -> Void) {
        guard let response = response,
              let categories = response.data?.categoryContentList?.categories,
              let channelContent = categories.first?.categoryContentList?.contentList else {
            print("No content available in the response.")
            completion(false)
            return
        }
        
        self.channelListArray = channelContent.compactMap { content in
            guard let epgUrlJson = content.contentEpgDetails?.epgUrlJson, !epgUrlJson.isEmpty else {
                return nil
            }
            return ChannelModel(content: content)
        }
        
        if self.channelListArray.isEmpty {
            print("No channels with valid EPG data found.")
            completion(false)
            return
        }
        
        self.fetchChannelDataSmoothly(completion: completion)
    }
    
    // MARK: - Fetch Channel Data Smoothly
    func fetchChannelDataSmoothly(completion: @escaping (Bool) -> Void) {
        guard !channelListArray.isEmpty else {
            print("Channel list is empty.")
            completion(false)
            return
        }
        
        let dispatchGroup = DispatchGroup()
        let updateQueue = DispatchQueue(label: "com.example.updateQueue", attributes: .concurrent)
        let mainQueue = DispatchQueue.main
        var isSuccess = true
        
        self.showActivityIndicator?(true)
        
        for (index, channel) in channelListArray.enumerated() {
            guard !channel.epgJsonUrl.isEmpty else {
                print("No EPG JSON URL for channel: \(channel.channelName)")
                isSuccess = false
                continue
            }
            
            dispatchGroup.enter()
            
            fetchChannelData(from: channel.epgJsonUrl) { [weak self] result in
                guard let self = self else {
                    dispatchGroup.leave()
                    return
                }
                
                switch result {
                case .success(let responseModel):
                    var updatedChannel = channel
                    updatedChannel.channelData = responseModel.data
                    
                    if let channelData = responseModel.data?.channel, let schedule = channelData.first?.schedule {
                        updatedChannel.schedule = schedule
                        // Split and group schedule
                        let splitSchedule = self.processPrograms(schedule)
                        updatedChannel.groupedSchedule = self.sortAndGroupSchedule(splitSchedule)
                        
                        print("Split Schedule :::: index:: \(index) for Channel::: \(splitSchedule)")
                    }
                    
                    // Safely update channelListArray
                    updateQueue.async(flags: .barrier) {
                        if index < self.channelListArray.count {
                            self.channelListArray[index] = updatedChannel
                        } else {
                            print("Index \(index) out of bounds for channelListArray.")
                            isSuccess = false
                        }
                    }
                    
                case .failure(let error):
                    print("Failed to fetch data for channel \(channel.channelName): \(error.localizedDescription)")
                    isSuccess = false
                }
                
                dispatchGroup.leave()
            }
        }
        
        dispatchGroup.notify(queue: mainQueue) {
            if isSuccess {
                print("All API calls succeeded.")
            } else {
                print("Some API calls failed.")
            }
            completion(isSuccess)
        }
    }
   
    // MARK: - Split Program to Local Days
    ///Converts UTC times to local time and processes the program schedule.
    private func processPrograms(_ schedule: [Program]) -> [Program] {
        var updatedSchedule: [Program] = []
        let utcFormatter = DateFormatter()
        utcFormatter.dateFormat = "yyyyMMddHHmmss"
        utcFormatter.timeZone = TimeZone(identifier: "UTC")

        let localFormatter = DateFormatter()
        localFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        localFormatter.timeZone = TimeZone.current
        
        let localTimeStringFormatter = DateFormatter()
        localTimeStringFormatter.dateFormat = "yyyyMMddHHmmss"
        localTimeStringFormatter.timeZone = TimeZone.current

        var calendar = Calendar.current
        calendar.timeZone = TimeZone.current
        
        var localPrograms: [Program] = []
        for program in schedule {
            guard let startDateTime = program.startDateTime,
                  let endDateTime = program.endDateTime,
                  let utcStartDate = utcFormatter.date(from: startDateTime),
                  let utcEndDate = utcFormatter.date(from: endDateTime) else {
                continue
            }

            var localProgram = program
            localProgram.start = localFormatter.string(from: utcStartDate)
            localProgram.end = localFormatter.string(from: utcEndDate)
            localProgram.startDateTime = localTimeStringFormatter.string(from: utcStartDate)
            localProgram.endDateTime = localTimeStringFormatter.string(from: utcEndDate)
            localPrograms.append(localProgram)
        }

        //Sort by local start time
        localPrograms.sort { $0.startDateTime ?? "" < $1.startDateTime ?? "" }
        
        let startOfDay = calendar.startOfDay(for: Date())
        if let firstProgram = localPrograms.first, let firstProgramStart = localFormatter.date(from: firstProgram.start ?? "") {
            if firstProgramStart > startOfDay {
                var dummyProgram = Program()
                dummyProgram.title = "No programs"
                dummyProgram.start = localFormatter.string(from: startOfDay)
                dummyProgram.end = localFormatter.string(from: calendar.date(byAdding: .second, value: -1, to: firstProgramStart)!)
                dummyProgram.startDateTime = localTimeStringFormatter.string(from: startOfDay)
                dummyProgram.endDateTime = localTimeStringFormatter.string(from: calendar.date(byAdding: .second, value: -1, to: firstProgramStart)!)
                updatedSchedule.append(dummyProgram)
            }
        } else {
            // If there are no programs, fill the entire day with "No programs"
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!.addingTimeInterval(-1)
            var dummyProgram = Program()
            dummyProgram.title = "No programs"
            dummyProgram.start = localFormatter.string(from: startOfDay)
            dummyProgram.end = localFormatter.string(from: endOfDay)
            dummyProgram.startDateTime = localTimeStringFormatter.string(from: startOfDay)
            dummyProgram.endDateTime = localTimeStringFormatter.string(from: endOfDay)
            updatedSchedule.append(dummyProgram)
            return updatedSchedule
        }
        
        for program in localPrograms {
            guard let programStart = localFormatter.date(from: program.start ?? ""),
                  let programEnd = localFormatter.date(from: program.end ?? "") else {
                continue
            }
            
            /* OLD
            // Check if the program spans multiple days
            if calendar.isDate(programStart, inSameDayAs: programEnd) == false {
                let endOfDay = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: programStart)!
                var splitProgram1 = program
                splitProgram1.end = localFormatter.string(from: endOfDay)
                splitProgram1.endDateTime = localTimeStringFormatter.string(from: endOfDay)
                updatedSchedule.append(splitProgram1)
                
                let startOfNextDay = calendar.date(byAdding: .second, value: 1, to: endOfDay)!
                
                var splitProgram2 = program
                splitProgram2.start = localFormatter.string(from: startOfNextDay)
                splitProgram2.startDateTime = localTimeStringFormatter.string(from: startOfNextDay)
                splitProgram2.end = program.end
                splitProgram2.endDateTime = program.endDateTime
                updatedSchedule.append(splitProgram2)
            } else {
                updatedSchedule.append(program)
            }
            */
            
            var currentStart = programStart

            while currentStart <= programEnd {
                let endOfCurrentDay = calendar.date(
                    bySettingHour: 23,
                    minute: 59,
                    second: 59,
                    of: currentStart
                )!

                let currentEnd = min(endOfCurrentDay, programEnd)
                var dayProgram = program
                dayProgram.start = localFormatter.string(from: currentStart)
                dayProgram.end = localFormatter.string(from: currentEnd)
                dayProgram.startDateTime = localTimeStringFormatter.string(from: currentStart)
                dayProgram.endDateTime = localTimeStringFormatter.string(from: currentEnd)
                updatedSchedule.append(dayProgram)

                if currentEnd >= programEnd {
                    break
                }

                currentStart = calendar.date(byAdding: .second, value: 1, to: currentEnd)!
            }
        }
        
        // Remove "No programs" if a real program exists with the same start time
        let scheduleCopy = updatedSchedule

        updatedSchedule.removeAll { noProgram in
            guard noProgram.title == "No programs", let noProgramStart = noProgram.start else {
                return false
            }

            return scheduleCopy.contains {
                $0.title != "No programs" &&
                $0.start == noProgramStart
            }
        }
              
        // Merge consecutive programs with the same title on the same day
        var mergedSchedule: [Program] = []

        for program in updatedSchedule {
            guard let currentStart = localFormatter.date(from: program.start ?? ""),
                  let currentEnd = localFormatter.date(from: program.end ?? "") else {
                continue
            }

            if var last = mergedSchedule.last,
               let lastStart = localFormatter.date(from: last.start ?? ""),
               let lastEnd = localFormatter.date(from: last.end ?? ""),
               last.title == program.title,
               calendar.isDate(lastStart, inSameDayAs: currentStart),
               calendar.date(byAdding: .second, value: 1, to: lastEnd) == currentStart {

                // Extend previous program
                last.end = program.end
                last.endDateTime = program.endDateTime
                mergedSchedule[mergedSchedule.count - 1] = last

            } else {
                mergedSchedule.append(program)
            }
        }

        updatedSchedule = mergedSchedule
        
        return updatedSchedule
    }

    // MARK: - Sort and Group Schedule
    private func sortAndGroupSchedule(_ schedule: [Program]) -> [String: [Program]] {
        var groupedSchedule: [String: [Program]] = [:]

        let calendar = Calendar.current
        let currentDate = calendar.startOfDay(for: Date())

        // Initialize keys for 7 days of the week
        for dayIndex in 0...6 {
            groupedSchedule["\(dayIndex)"] = []
        }

        for program in schedule {
            guard let startDateTime = program.startDateTime else { continue }
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyyMMddHHmmss"
            dateFormatter.timeZone = TimeZone.current
            
            guard let startDate = dateFormatter.date(from: startDateTime) else { continue }
            
            // Calculate the day difference from the current date
            let programStartDate = calendar.startOfDay(for: startDate)
            if let dayDifference = calendar.dateComponents([.day], from: currentDate, to: programStartDate).day,
               dayDifference >= 0, dayDifference <= 6 {
                // Add the program to the correct day index
                let dayKey = "\(dayDifference)"
                groupedSchedule[dayKey]?.append(program)
            }
        }

        // Sort each day's schedule by start time
        for day in groupedSchedule.keys {
            groupedSchedule[day]?.sort { $0.startDateTime ?? "" < $1.startDateTime ?? "" }
        }

        return groupedSchedule
    }
    
    // MARK: - Fetch Channel Data
    private func fetchChannelData(from urlString: String, completion: @escaping (Swift.Result<ChannelResponseModel, Error>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(NSError(domain: "InvalidURL", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "NoData", code: -2, userInfo: [NSLocalizedDescriptionKey: "No data received"])))
                return
            }
            
            do {
                let decoder = JSONDecoder()
                let decodedResponse = try decoder.decode(ChannelResponseModel.self, from: data)
                completion(.success(decodedResponse))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    //MARK: - Get Content Details
    func getChannelDetails(permalink: String, completion: @escaping (Bool) -> Void){
        guard Reachability.isConnectedToNetwork() else {
            self.showActivityIndicator?(false)
            self.noInternet?(true)
            completion(false)
            return
        }
        
        self.showShimmerEffict?(true)
        let userId = UserDefaults.standard.string(forKey: "id") ?? ""
        let apiName = "\(CacheOperation.cacheAPIName.ContentDetails.value + permalink)"
        
        if CacheData.hasCacheData(with: apiName),
           let cachedResponse = CacheController.shared.getContentDetailsCacheData(permalink) {
            handleChannelDetailsResponse(response: cachedResponse, isShimmerEnabled: false, isActivityEnabled: false, completion: completion)
        }
        
        // Fetch data from the API
        self.showActivityIndicator?(true)
        ApiGateway.shared.getContentDetails(permalink) {(output, error) in
            self.showShimmerEffict?(false)
            self.showActivityIndicator?(false)
            
            if let output = output {
                self.handleChannelDetailsResponse(response: output, isShimmerEnabled: false, isActivityEnabled: false, completion: completion)
            } else {
                completion(false)
            }
        }
    }

    
    private func handleChannelDetailsResponse(response: ContentListOutputResponse, isShimmerEnabled: Bool, isActivityEnabled: Bool, completion: @escaping (Bool) -> Void) {
        // Update UI states
        self.showShimmerEffict?(isShimmerEnabled)
        self.showActivityIndicator?(isActivityEnabled)
        
        // Update data array
        self.dataAarray = response.contentList?.contentList ?? []
        completion(true)
    }
}

//MARK: - EPG CHANGES
extension EPGViewModel {
    
    // Api call - Fetch channel list
    func epgChannelListApi(templateUuid: String, completion: @escaping (Bool) -> Void) {
        guard Reachability.isConnectedToNetwork() else {
            self.showActivityIndicator?(false)
            self.noInternet?(true)
            completion(false)
            return
        }
        
        self.showActivityIndicator?(true)
        
        let channelListCache = "\(CacheOperation.cacheAPIName.channelList.value + "/id=" + templateUuid)"
        if CacheData.hasCacheData(with: channelListCache) {
            if let contentListData = CacheController.shared.getChannelListCacheData(templateUuid: templateUuid) {
                self.processChannelListResponse(contentListData) { success in
                    completion(success)
                }
            }
        }
        
        ApiGateway.shared.getEPGChannelList(templateUuid: templateUuid) { output, error in
            guard error == nil else {
                self.showActivityIndicator?(false)
                guard !ApiGateway.shared.isInvalidSessionError(error) else { return }
                completion(false)
                return
            }
            
            self.processChannelListResponse(output) { success in
                completion(success)
                return
            }
        }
    }
    
    // Append channel list in self.channelListArray
    func processChannelListResponse(_ response: EPGChannelListOutput?, completion: @escaping (Bool) -> Void) {
        guard let response = response,
              let data = response.data,
              let contentListArr = data.contentList?.contentList,
              contentListArr.count > 0 else {
           
            completion(false)
            return
        }
        
        // Filter channels having custom_field_name = "JSON" and custom_field_value not empty
        let filteredChannels = contentListArr.filter { channel in channel.customFieldData?.contains(where: { field in
                field.customFieldName?.lowercased() == "json" && !(field.customFieldValue?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
            }) ?? false
        }
        
        self.channelListArray.removeAll()
        self.channelListArray = filteredChannels.compactMap {
            ChannelModel(content: $0)
        }
        
        if self.channelListArray.isEmpty {
            completion(false)
            return
        }
        
        self.fetchChannelListData(completion: completion)
    }
    
    func fetchChannelListData(completion: @escaping (Bool) -> Void) {
        guard !channelListArray.isEmpty else {
            completion(false)
            return
        }
        
        let dispatchGroup = DispatchGroup()
        let updateQueue = DispatchQueue(label: "com.example.updateQueue", attributes: .concurrent)
        let mainQueue = DispatchQueue.main
        var isSuccess = true
        
        self.showActivityIndicator?(true)
        
        for (index, channel) in channelListArray.enumerated() {
            guard !channel.epgJsonUrl.isEmpty else {
                isSuccess = false
                continue
            }
            
            dispatchGroup.enter()
            
            fetchChannelData(from: channel.epgJsonUrl) { [weak self] result in
                guard let self = self else {
                    dispatchGroup.leave()
                    return
                }
                
                switch result {
                case .success(let responseModel):
                    let updatedChannel = channel
                    updatedChannel.channelData = responseModel.data
                    
                    if let channelData = responseModel.data?.channel, let schedule = channelData.first?.schedule {
                        updatedChannel.schedule = schedule
                       
                        // Split and group schedule
                        let splitSchedule = self.processPrograms(schedule)
                        updatedChannel.groupedSchedule = self.sortAndGroupSchedule(splitSchedule)
                    }
                    
                    updateQueue.async(flags: .barrier) {
                        if index < self.channelListArray.count {
                            self.channelListArray[index] = updatedChannel
                        } else {
                            isSuccess = false
                        }
                    }
                    
                case .failure(_):
                    isSuccess = false
                }
                
                dispatchGroup.leave()
            }
        }
        
        dispatchGroup.notify(queue: mainQueue) {
            completion(isSuccess)
        }
    }
}
