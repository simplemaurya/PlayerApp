//
//  ApiGateway.swift
//  MUVI-iOS
//
//  Created by Abdul Jaafar on 28/07/26.
//  Copyright © 2021 Muvi. All rights reserved.
//

import Muvi6APISDK
import UIKit

class ApiGateway: NSObject {
    // MARK: - Shared Instance
    
    static let shared = ApiGateway()
    
    // MARK: - User Context
    
    var userId: String {  getUserUuidFromDefaults() }
    var jwtToken: String { getAccessTokenFromDefaults() }
    var languageCode: String { LanguageTranslation.shared.getLangCode() }
    
    // MARK: - Application Context
    
    var appD = UIApplication.shared.delegate as? AppDelegate

    // MARK: - Response Handling

    private var isHandlingNotAcceptableResponse = false
    
    // MARK: - Location Context
    lazy var countryCode: String = { return getCountryCode() }()
    lazy var countryName: String = { return getCountryName() }()
    lazy var ipAddress: String = { return getIPAddress() }()

    // MARK: - API Debug Logging

    /// Prints a standardized success message for an API request in debug builds.
    ///
    /// - Parameter endpoint: Relative or absolute endpoint used by the request.
    private func logAPISuccess(endpoint: String) {
        #if DEBUG
        let message = """
        [ApiGateway]
        Endpoint: \(apiURL(for: endpoint))
        Status: Success
        Message: Successfully fetched from API.
        """
        print("\n\(message)\n")
        #endif
    }

    /// Handles and logs a standardized API failure.
    ///
    /// - Parameters:
    ///   - endpoint: Relative or absolute endpoint used by the request.
    ///   - error: Error returned by the request.
    private func logAPIFailure(endpoint: String, error: MSError?) {
        if let error = error {
            handleStatusCode(error.errorCode)
        }

        #if DEBUG
        let message = """
        [ApiGateway]
        Endpoint: \(apiURL(for: endpoint))
        Status: Failure
        Message: Error fetching from the API.
        Error Code: \(error?.errorCode ?? 0)
        Error: \(error?.errorDescription ?? "")
        """
        print("\n\(message)\n")
        #endif
    }

    /// Builds the complete URL displayed by API debug logs.
    ///
    /// - Parameter endpoint: Relative or absolute endpoint used by the request.
    /// - Returns: A normalized absolute API URL.
    private func apiURL(for endpoint: String) -> String {
        if endpoint.hasPrefix("http://") || endpoint.hasPrefix("https://") {
            return endpoint
        }

        let baseURL = Utility.shared.baseUrl.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpointPath = endpoint.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return "\(baseURL)/\(endpointPath)"
    }

    /// Handles status codes returned by requests created directly in ApiGateway.
    ///
    /// - Parameter response: URL response returned by the request.
    private func handleHTTPResponse(_ response: URLResponse?) {
        guard let statusCode = (response as? HTTPURLResponse)?.statusCode else { return }
        handleStatusCode(statusCode)
    }

    /// Logs out the current user when an API reports an invalid user session.
    ///
    /// - Parameter statusCode: HTTP status code returned by the API.
    private func handleStatusCode(_ statusCode: Int) {
        guard statusCode == 406 || statusCode == 513 else { return }

        DispatchQueue.main.async { [weak self] in
            guard let self = self,
                  !self.isHandlingNotAcceptableResponse,
                  !UDConstant.getStringFromDefaults(key: UDKey.KEYLOGIN).isEmpty else {
                return
            }

            self.isHandlingNotAcceptableResponse = true

            let profileViewModel = ProfileViewModel()
            var didCompleteLogout = false
            let completeLogout: (Bool) -> Void = { [weak self] _ in
                guard !didCompleteLogout else { return }
                didCompleteLogout = true
                self?.reloadPublicApplicationData {
                    self?.goToHomePage()
                    self?.isHandlingNotAcceptableResponse = false
                }
            }
            profileViewModel.goToHomePage = completeLogout
            // `logoutSuccess` is emitted before the guest token request completes.
            // Waiting for `goToHomePage` keeps the replacement screens from loading
            // banner, menu, and rating APIs with an empty token.
            profileViewModel.logoutAction(isLogout: false)
        }
    }

    /// Returns whether an API error represents a session invalidated by an
    /// account change on another device. Callers use this to avoid presenting
    /// stale empty-state or API-error messages while the shared logout flow is
    /// replacing the authenticated UI.
    func isInvalidSessionError(_ error: MSError?) -> Bool {
        guard let statusCode = error?.errorCode else { return false }
        return statusCode == 406 || statusCode == 513
    }

    /// Reloads guest-visible configuration that may have failed with the invalid
    /// user token during app startup. Navigation waits for every request so
    /// the new home and details screens are built with complete shared state.
    private func reloadPublicApplicationData(completion: @escaping () -> Void) {
        let dispatchGroup = DispatchGroup()
        let splashViewModel = SplashScreenViewModel()

        dispatchGroup.enter()
        splashViewModel.callAPIForMobileVD(loadSupportingConfiguration: false) { _ in
            dispatchGroup.leave()
        }

        dispatchGroup.enter()
        splashViewModel.checkForlogin { _ in
            dispatchGroup.leave()
        }

        dispatchGroup.enter()
        getLevelConfig { [weak self] output, response, _ in
            if let output = output {
                CacheData.saveCacheData(
                    with: CacheOperation.cacheAPIName.levelConfig.value,
                    cacheJson: response ?? [:]
                )
                let settings = output.data?.contentSettings
                self?.appD?.favouriteContentEnabled = settings?
                    .contentFavouriteSettings?.isEnabled ?? false
                self?.appD?.isPlaylistEnable = settings?.playlistSettings?.isEnabled ?? false
                self?.appD?.isRatingEnabled = settings?
                    .contentLikeAndReviewSettings?.isRatingEnabled ?? false
                self?.appD?.isReviewEnabled = settings?
                    .contentLikeAndReviewSettings?.isCommentEnabled ?? false
            }
            dispatchGroup.leave()
        }

        dispatchGroup.notify(queue: .main, execute: completion)
    }

    /// Presents the application's profile selector or Home tab after logout.
    private func goToHomePage() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self,
                  let presentingViewController = self.appD?.topViewController() else {
                return
            }

            if UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1"
                && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PROFILE, bundle: nil)
                let viewController = storyboard.instantiateViewController(
                    withIdentifier: Storyboard.PHOENIX_MULTI_PROFILE_VC) as! MultiProfileViewController
                let navigationController = UINavigationController(rootViewController: viewController)
                navigationController.modalPresentationStyle = .fullScreen
                presentingViewController.present(navigationController, animated: false)
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_MAIN, bundle: nil)
                let viewController = storyboard.instantiateViewController(
                    withIdentifier: StoryboardRaiden.RAIDEN_MAIN_TABBAR) as! RaidenTabbarViewController
                viewController.selectedIndex = 0
                viewController.modalPresentationStyle = .fullScreen
                presentingViewController.present(viewController, animated: false)
            } else {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_MAIN, bundle: nil)
                let viewController = storyboard.instantiateViewController(
                    withIdentifier: Storyboard.PHOENIX_TABBAR_VIEW_CONTROLLER) as! PhoenixTabbarViewController
                viewController.selectedIndex = 0
                viewController.modalPresentationStyle = .fullScreen
                presentingViewController.present(viewController, animated: false)
            }
        }
    }
    
    private override init() {}
}

// MARK: - Content Discovery

extension ApiGateway {
    
    /// Fetches cast information for the specified cast.
    ///
    /// - Parameters:
    ///   - castUuid: Unique identifier of the cast member.
    ///   - postCompleted: Returns cast details on success or an error on failure.
    func getCastDetails(_ castUuid: String, postCompleted: @escaping (CastDetailsOutputResponse?, MSError?) -> Void) {
        let castDetailsInput = CastDetailsInput.init(
            castUuid: castUuid, userUuid: userId, languageCode: languageCode,
            countryCode: countryCode, outputString: DataModel.getCastDetails)
        MuviAPISDK.controller.getCastDetailsDataTask(castDetailsInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    CacheData.saveCacheData(
                        with: CacheOperation.cacheAPIName.castDetails.value + castDetailsInput.castUuid,
                        cacheJson: response)
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches detailed metadata for the specified content.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the content.
    ///   - postCompleted: Returns content details on success or an error on failure.
    func getContentDetails(
        _ contentUuid: String, postCompleted: @escaping (ContentListOutputResponse?, MSError?) -> Void
    ) {
        let contentDetailsInput = ContentDetailsInput(
            userUuid: userId, contentUuid: contentUuid, languageCode: languageCode,
            countryCode: countryCode, outputString: DataModel.contentDetails)
        MuviAPISDK.controller.getContentDetailsDataTask(contentDetailsInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    CacheData.saveCacheData(
                        with: CacheOperation.cacheAPIName.ContentDetails.value + contentUuid, cacheJson: response)
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches add-on details for the specified content.
    ///
    /// - Parameters:
    ///   - contentuuid: Unique identifier of the content.
    ///   - postCompleted: Returns add-on details on success or an error on failure.
    func getAddOnDetails(_ contentuuid: String, postCompleted: @escaping (AddOnOutputData?, MSError?) -> Void) {
        let addOnInput = AddOnInput(page: 1, perPage: 100, contentUuid: contentuuid)
        MuviAPISDK.controller.getAddOnDetailTask(addOnInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches a paginated list of featured content sections.
    ///
    /// - Parameters:
    ///   - page: Page number to fetch.
    ///   - perPage: Maximum number of sections to return per page.
    ///   - postCompleted: Returns the featured sections, current page, and any request error.
  func getFeatureContentsList(isMiniFeature:Int = 0,
        page: Int, perPage: Int, postCompleted: @escaping (FeatureContentsListOutputResponse?, Int, MSError?) -> Void
    ) {
//        var isMiniFeature = 2
//        if UserDefaults.standard.value(forKey: "mini_status") != nil
//            && UserDefaults.standard.string(forKey: "require_registration") == "1"
//        {
//            if UserDefaults.standard.value(forKey: "mini_status") as! String == "1" { isMiniFeature = 2 }
//        }
        var featureContentList = FeatureContentsListInput(
            page: page, perPage: perPage, languageCode: languageCode,
            countryCode: countryCode, isMiniFeature: isMiniFeature, outputString: DataModel.FeatureContentsList)
        featureContentList.pageContent = 1
        if self.appD?.targetName == "YOADREANNE!" {
            featureContentList.perPageContent = 15
        } else if self.appD?.targetName == "Dambe Warriors" {
            featureContentList.perPageContent = 10
        } else {
            featureContentList.perPageContent = 10
        }
        MuviAPISDK.controller.getFeatureContentsListDataTask(featureContentList, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    if currentPage == 1 {
                      if isMiniFeature == 1{
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.ShortsFeatureContentsList.value, cacheJson: response)
                      }else{
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.FeatureContentsList.value, cacheJson: response)
                      }
                    }
                    postCompleted(output, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, featureContentList.page, error)
                    break
                }
            }
        }
    }
    /// Fetches paginated content for a specified featured section.
    ///
    /// - Parameters:
    ///   - isMiniFeature: Value indicating whether mini-feature content should be requested.
    ///   - featureSectionUuid: Unique identifier of the featured section.
    ///   - userUuid: Unique identifier of the user.
    ///   - page: Section page number to fetch.
    ///   - perPage: Maximum number of sections to return per page.
    ///   - contentCurrentPage: Content page number within the featured section.
    ///   - postCompleted: Returns featured content, the current content page, and any request error.
    func getFeatureContents(
        isMiniFeature: Int = 0, featureSectionUuid: String, userUuid: String, page: Int, perPage: Int,
        contentCurrentPage: Int, contentMetaType:Int? = nil, ugcContentType:Int? = nil, postCompleted: @escaping (FeatureContentsListOutputResponse?, Int, MSError?) -> Void
    ) {
        var featureContentInput = FeatureContentsInput.init(
            userUuid: userUuid, featureSectionUuid: featureSectionUuid, page: page, perPage: perPage,
            languageCode: languageCode, countryCode: countryCode,
            isMiniFeature: isMiniFeature, outputString: DataModel.FeatureContentsList)
        featureContentInput.pageContent = contentCurrentPage
        featureContentInput.perPageContent = Utility.shared.perPageContent
        featureContentInput.contentMetaType = contentMetaType
        featureContentInput.ugcContentType = ugcContentType
        MuviAPISDK.controller.getFeatureContentsDataTask(featureContentInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    if currentPage == 1 {
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.FeatureContentsList.value + featureSectionUuid,
                            cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, featureContentInput.pageContent, error)
                    break
                }
            }
        }
    }
    /// Fetches the category list using the provided category request parameters.
    ///
    /// - Parameters:
    ///   - input: Input parameters required to fetch the category list.
    ///   - postCompleted: Returns the category list response on success
    ///     or an error on failure.
    func getCategoryList(
        isMini: Bool = false,
        postCompleted: @escaping (AllCategoryListOutput?, MSError?) -> Void
    ) {
      let categoryListInput = CategoryListInput(page: 1, perPage: 100, languageCode: languageCode, countryCode: countryCode, isMini: isMini)
      
        MuviAPISDK.controller.getCategoryListDataTask(
            categoryListInput,
            token: jwtToken
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    postCompleted(output, nil)
                    
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches content belonging to the specified category.
    ///
    /// - Parameters:
    ///   - contentCategoryUuid: Unique identifier of the content category.
    ///   - order: Sort order applied to the content list.
    ///   - page: Page number to fetch.
    ///   - onlyParent: Indicates whether only parent content should be returned.
    ///   - postCompleted: Returns category content, the current page, and any request error.
    func getContentListByCategory(
        contentCategoryUuid: String, order: String, page: Int, onlyParent: Bool,
        postCompleted: @escaping (ContentListOutputResponse?, Int, MSError?) -> Void
    ) {
        let contentListInput = ContentListInput.init(
            userUuid: userId, page: page, order: order, contentCategoryUuid: contentCategoryUuid,
            onlyParent: onlyParent, perPage: Utility.shared.perPageContent,
            languageCode: languageCode, countryCode: countryCode,
            outputString: DataModel.contentList, isPlaylist: 2)
        MuviAPISDK.controller.getContentCategoryListDataTask(contentListInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    if page == 1 {
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.ContentList.value + contentCategoryUuid,
                            cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, contentListInput.page, error)
                    break
                }
            }
        }
    }
    /// Fetches policy rules matching the specified search and pagination values.
    ///
    /// - Parameters:
    ///   - search: Optional text used to filter policy rules.
    ///   - page: Page number to fetch.
    ///   - pageSize: Maximum number of policy rules to return per page.
    ///   - postCompleted: Returns policy rules on success or an error on failure.
    func getPolicyRules(
        search: String = "", page: Int = 0, pageSize: Int = 20,
        postCompleted: @escaping (PolicyRulesOutput?, MSError?) -> Void
    ) {
        let policyRulesInput = PolicyRulesInput.init(userUuid: userId, search: search, page: page, pageSize: pageSize)
        MuviAPISDK.controller.getPolicyRules(policyRulesInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success(((let output, _))): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "billing", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the available content categories.
    ///
    /// - Parameters:
    ///   - page: Limit value supplied to the categories request.
    ///   - perPage: Offset value supplied to the categories request.
    ///   - postCompleted: Returns categories on success or an error on failure.
    func getCategoryList(
        page: Int, perPage: Int, postCompleted: @escaping (CategoriesListOutputResponse?, MSError?) -> Void
    ) {
        let categoriesListInput = CategoriesListInput.init(
            limit: page, offset: perPage, languageCode: languageCode,
            outputString: DataModel.categoriesList)
        MuviAPISDK.controller.getCategoriesListDatatask(categoriesListInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches paginated content for the specified category.
    ///
    /// - Parameters:
    ///   - page: Category page number to fetch.
    ///   - perPage: Maximum number of categories to return per page.
    ///   - categoryUuid: Unique identifier of the category.
    ///   - pageContent: Content page number within the category.
    ///   - perPageContent: Maximum number of content items to return per page.
    ///   - postCompleted: Returns category content on success or an error on failure.
    func getCategoryWiseContentList(
      page: Int, perPage: Int, categoryUuid: String, pageContent: Int, perPageContent: Int,contentMetaType:Int? = nil,
        postCompleted: @escaping (CategoryContentListOutputResponse?, MSError?) -> Void
    ) {
        var categoriesWiseListInput = CategoriesContentList(
            categoryUuid: categoryUuid, page: page, perPage: perPage, pageContent: pageContent,
            perPageContent: perPageContent, languageCode: languageCode, sortBy: "", appName: "",
            outputString: DataModel.categoriesWiseContent)
        categoriesWiseListInput.contentMetaType = contentMetaType
        MuviAPISDK.controller.getCategoriesWiseContentListDatatask(
            categoriesWiseListInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    self.logAPISuccess(endpoint: "content")
                    if pageContent == 1 {
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.categoryWiseContentList.value + "/id=" + categoryUuid,
                            cacheJson: response)
                    }
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches child content for the specified parent content.
    ///
    /// - Parameters:
    ///   - parentUuid: Unique identifier of the parent content.
    ///   - page: Page number to fetch.
    ///   - perPage: Maximum number of child items to return per page.
    ///   - postCompleted: Returns child content, response, current page, and any request error.
    func getAllChildContentList(
        parentUuid: String, page: Int, perPage: Int = 50,
        postCompleted: @escaping (ChildListOutputResponse?, NSDictionary?, Int, MSError?) -> Void
    ) {
        let allChildInput = AllchildInput(
            parentUuid: parentUuid, page: page, perPage: perPage,
            languageCode: languageCode, outputString: DataModel.childList)
        MuviAPISDK.controller.getAllChildContentListDataTask(allChildInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    self.logAPISuccess(endpoint: "content")
                    if currentPage == 1 {
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.childList.value + parentUuid, cacheJson: response)
                    }
                    postCompleted(output, response, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, nil, allChildInput.page, error)
                    break
                }
            }
        }
    }
    /// Fetches content related to the specified content.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the source content.
    ///   - page: Page number to fetch.
    ///   - perPage: Maximum number of related items to return per page.
    ///   - postCompleted: Returns related content, the current page, and any request error.
    func getRelatedContentList(
        _ contentUuid: String, page: Int, perPage: Int,
        postCompleted: @escaping (RelatedContentOutputResponse?, Int, MSError?) -> Void
    ) {
        let relatedContentInput = RelatedContentInput(
            parentUuid: contentUuid, page: page, perPage: perPage,
            languageCode: languageCode)
        MuviAPISDK.controller.getRelatedContentDataTask(relatedContentInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    if currentPage == 1 {
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.relatedContent.value + contentUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, relatedContentInput.page, error)
                    break
                }
            }
        }
    }
    /// Fetches video playback details and sorts subtitles by language.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the video content.
    ///   - postCompleted: Returns video details on success or an error on failure.
    func getVideoMediaDetails(
        _ contentUuid: String, postCompleted: @escaping (MediaVideoDetailsOutputResponse?, MSError?) -> Void
    ) {
        let mediaDetailsInput = MediaVideoDetailsInput(
            contentUuid: contentUuid, languageCode: languageCode, countryCode: countryCode,
            outputString: DataModel.mediaVideoDetails)
        // Ad Macros
        let adMacros = AdMacros.shared.getAdMacrosParams()
        let adMacrosInput = AdmacroInput(
            playerWidth: adMacros.playerWidth, playerHeight: adMacros.playerHeight,
            deviceUniqueId: adMacros.deviceUniqueId, appBundle: adMacros.appBundle, appStoreURL: adMacros.appStoreURL,
            appName: adMacros.appName, appDomain: adMacros.appDomain, deviceMake: adMacros.deviceMake,
            deviceModel: adMacros.deviceModel, deviceOS: adMacros.deviceOS, userAgent: adMacros.userAgent,
            ipAddress: adMacros.ipAddress)
        MuviAPISDK.controller.getVideoMediaDetailsDataTask(
            mediaDetailsInput, adMacrosInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                print("media output", result)
                switch result {
                case .success((var output, _)):
                    output.data?.mediaDetails?.videoDetails?.subtitle?.sort { (subtitle1, subtitle2) -> Bool in
                        if let name1 = subtitle1.languageType, let name2 = subtitle2.languageType {
                            return name1 < name2
                        }
                        return false
                    }
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "player", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches trailer playback details and sorts subtitles by language.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the trailer content.
    ///   - postCompleted: Returns trailer details on success or an error on failure.
    func getTrailerMediaDetails(
        _ contentUuid: String, postCompleted: @escaping (MediaTrailerDetailsOutputResponse?, MSError?) -> Void
    ) {
        let mediaDetailsInput = MediaTrailerDetailsInput(
            contentUuid: contentUuid, languageCode: languageCode, countryCode: countryCode,
            outputString: DataModel.mediaTrailerDetails)
        MuviAPISDK.controller.getTrailerMediaDetailsDataTask(mediaDetailsInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((var output, _)):
                    output.data?.mediaDetails?.trailerDetails?.subtitle?.sort { (subtitle1, subtitle2) -> Bool in
                        if let name1 = subtitle1.languageType, let name2 = subtitle2.languageType {
                            return name1 < name2
                        }
                        return false
                    }
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "player", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches static page details for the specified permalink.
    ///
    /// - Parameters:
    ///   - permalink: Permalink of the static page.
    ///   - postCompleted: Returns static page details on success or an error on failure.
    func getStaticPageDetails(
        permalink: String,
        postCompleted: @escaping (StaticPagedetailsOutputResponse?, MSError?) -> Void
    ) {
        let staticInputData = StaticPageDetailsInput.init(
            permalink: permalink,
            languageCode: languageCode,
            countryCode: countryCode,
            outputString: ""
        )
        
        MuviAPISDK.controller.getStaticPageDetailsDataTask(
            staticInputData, token: jwtToken
        ) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "static-page")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "static-page", error: error)
                postCompleted(nil, error)
            }
        }
    }
}

// MARK: - User Management

extension ApiGateway {
    /// Clears the user's watch history.
    ///
    /// - Parameter postCompleted: Returns the clear watch history response on success or an error on failure.
    func clearWatchHistory(
        postCompleted: @escaping (ClearWatchHistoryOutputResponse?, MSError?) -> Void
    ) {
        let clearWatchHistory = ClearWatchHistoryInput(
            languageCode: languageCode
        )
        
        MuviAPISDK.controller.clearWatchHistoryDataTask(clearWatchHistory, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "player/media-history/clear")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "player/media-history/clear", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Adds or removes the specified content from the user's favourites.
    ///
    /// - Parameters:
    ///   - isFavourite: Favourite action value.
    ///   - contentUuid: Unique identifier of the content.
    ///   - postCompleted: Returns favourite details on success or an error on failure.
    func addAndRemoveFromFavourite(
        isFavourite: String, contentUuid: String,
        postCompleted: @escaping (AddAndRemoveFavouriteOutputResponse?, MSError?) -> Void
    ) {
        let favActionInput = AddAndRemoveFavouriteInput(
            isFavourite: isFavourite, endUserUuid: ":me", contentUuid: contentUuid
        )
        
        MuviAPISDK.controller.addAndRemoveFromFavouriteDataTask(favActionInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content/favourite/save")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content/favourite/save", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the current user's library contents.
    ///
    /// - Parameters:
    ///   - page: Page number to fetch.
    ///   - perPage: Number of contents per page.
    ///   - postCompleted: Returns library contents on success or an error on failure.
    func getAllMyLibraryContentsList(
        page: Int, perPage: Int,
        postCompleted: @escaping (MyLibraryOutputResponse?, MSError?) -> Void
    ) {
        let viewFavourites = MyLibraryInput(
            userUuid: userId, page: page, perPage: perPage,
            languageCode: languageCode
        )
        
        MuviAPISDK.controller.getAllMyLibraryContentsListDataTask(viewFavourites, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the current user's favourite contents.
    ///
    /// - Parameters:
    ///   - page: Page number to fetch.
    ///   - perPage: Number of contents per page.
    ///   - postCompleted: Returns favourite contents on success or an error on failure.
    func getAllFavouritesContentsList(
        page: Int, perPage: Int,ugcContentType:Int? = nil,
        postCompleted: @escaping (ViewFavouritesOutputResponse?, MSError?) -> Void
    ) {
        var viewFavourites = ViewFavouritesInput(
            userUuid: userId, page: page, perPage: perPage,
            languageCode: languageCode
        )
       viewFavourites.ugcContentType = ugcContentType
        MuviAPISDK.controller.getAllFavouritesContentsListDataTask(viewFavourites, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches details for the currently authenticated user.
    ///
    /// - Parameter postCompleted: Returns user details on success or an error on failure.
    func getUserDetails(postCompleted: @escaping (UserDetailsOutputResponse?, MSError?) -> Void) {
        let userDetailsInput = UserDetailsInput.init(
            languageCode: languageCode, countryCode: countryCode)
        MuviAPISDK.controller.getUserDetailsDataTask(userDetailsInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Updates the current user's profile information.
    ///
    /// - Parameters:
    ///   - userName: Updated display name.
    ///   - address: Updated address.
    ///   - mobileNo: Updated mobile number.
    ///   - accountType: Account type associated with the profile.
    ///   - profilePicUrl: URL of the updated profile image.
    ///   - postCompleted: Returns the updated profile on success or an error on failure.
    func updateUserProfile(
        userName: String, address: String, mobileNo: String, accountType: Int = 0, profilePicUrl: String = "",
        postCompleted: @escaping (UpdateProfileOutput?, MSError?) -> Void
    ) {
        let updateProfileInput = UpdateProfileInput.init(
            mobile: mobileNo, userName: userName, address: address, accountType: 0, profilePicUrl: profilePicUrl)
        MuviAPISDK.controller.updateProfileDataTask(updateProfileInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "update-profile", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Changes the current user's password.
    ///
    /// - Parameters:
    ///   - currentPassword: User's existing password.
    ///   - newPassword: New password to apply.
    ///   - confirmPassword: Confirmation of the new password.
    ///   - postCompleted: Returns the password-change response on success or an error on failure.
    func changePasswordWith(
        currentPassword: String, newPassword: String, confirmPassword: String,
        postCompleted: @escaping (ChangePasswordOutputResponse?, MSError?) -> Void
    ) {
        let changepasswordInput = ChangePasswordInput.init(
            password: currentPassword, newPassword: newPassword, cnfPassword: confirmPassword)
        MuviAPISDK.controller.changePasswordDataTask(changepasswordInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "change-password", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
}

// MARK: - Monetization

extension ApiGateway {
    
    /// Fetches monetization information for the specified content.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the content.
    ///   - postCompleted: Returns monetization details on success or an error on failure.
    func getMonetizationDetails(
        _ contentUuid: String, postCompleted: @escaping (MonetizationDetailsOutputResponse?, MSError?) -> Void
    ) {
        let moneTizationDetailsInput = MonetizationDetailsInput(
            contentUuid: contentUuid, languageCode: languageCode, countryCode: countryCode,
            outputString: DataModel.monetizationDetails)
        MuviAPISDK.controller.getMonetizationDetailsDataTask(
            moneTizationDetailsInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "monetization/details")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "monetization/details", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches the available PPV plans.
    ///
    /// - Parameters:
    ///   - input: Input parameters required to fetch the PPV plans.
    ///   - postCompleted: Returns the PPV plans on success or an error on failure.
    func getPPVPlans(
        input: PpvPlanListInput,
        postCompleted: @escaping (PpvPlanListOutputResponse?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.getppvPlansDataTask(input, token: token) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "billing")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "billing", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Checks whether subscription is enabled for the user.
    ///
    /// - Parameter postCompleted: Returns subscription status details on success or an error on failure.
    func getIsSubscriptionEnabled(
        postCompleted: @escaping (SubscriptionEnabledOutputResponse?,NSDictionary?, MSError?) -> Void
    ) {
        let isSubscriptionEnableInput = SubscriptionEnabledInput.init(userUuid: userId,
                                                                      languageCode: languageCode,
                                                                      countryCode: countryCode,
                                                                      outputString: DataModel.isSubscriptionEnabled)
        
        MuviAPISDK.controller.getIsSubscriptionEnabledDataTask(isSubscriptionEnableInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    self.logAPISuccess(endpoint: "billing")
                    postCompleted(output, response, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "billing", error: error)
                    postCompleted(nil,nil, error)
                }
            }
        }
    }
    /// Fetches monetization data using the application's stored credentials.
    ///
    /// - Parameter postCompleted: Returns monetization data when the request succeeds.
    func getMonetizationData(postCompleted: @escaping (MonetizationDetailsResponse?) -> Void) {
        ProgressIndicator.shared.show()
        let appToken = UserDefaults.standard.string(forKey: "app_token") ?? ""
        let productKey = UserDefaults.standard.string(forKey: "product_key") ?? ""
        let storeKey = UserDefaults.standard.string(forKey: "store_key") ?? ""
        let token = UserDefaults.standard.string(forKey: "jwtToken") ?? ""
        let moneTizationDetailsInput = MonetizationDetailsInput(
            appToken: appToken, productKey: productKey, storeKey: storeKey)
        MuviAPISDK.controller.getMonetizationDataTask(moneTizationDetailsInput, token: token) { (result) in
            ProgressIndicator.shared.hide()
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "monetization/details")
                postCompleted(output)
            case .failure(let error):
                self.logAPIFailure(endpoint: "monetization/details", error: error)
                postCompleted(nil)
            }
        }
    }
    /// Checks whether a user is authorized to access specified content.
    ///
    /// - Parameters:
    ///   - userUuid: Unique identifier of the user.
    ///   - contentUuid: Unique identifier of the content.
    ///   - postCompleted: Returns authorization details on success or an error on failure.
    func isContentAuthorized(
        userUuid: String, contentUuid: String, languageCode: String = LanguageTranslation.shared.getLangCode(), countryCode: String? = nil,
        postCompleted: @escaping (ContentAuthorizationOutputResponse?, MSError?) -> Void
    ) {
        let countryCode = countryCode ?? self.countryCode
        
        let contentAuthorizationInput = ContentAuthorizationInput.init(
            userUuid: userUuid, contentUuid: contentUuid, languageCode: languageCode,
            countryCode: countryCode)
        print("$$$ auth payload", contentAuthorizationInput)
        MuviAPISDK.controller.getIsContentAuthorizedDataTask(
            contentAuthorizationInput, token: jwtToken
        ) { (result) in
            print("$$$ auth result", result)
            
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }    /// Activates the user's subscription.
    ///
    /// - Parameters:
    ///   - input: Input parameters required for subscription activation.
    ///   - postCompleted: Returns the subscription activation response on success or an error on failure.
    func setSubscriptionActivation(
        input: SetSubscriptionActivationInput,
        postCompleted: @escaping (SetSubscriptionActivationOutput?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.setSubscriptionActivationDataTask(input, token: token) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "accounts/activate-user-for-inapp")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "accounts/activate-user-for-inapp", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Verifies the App Store receipt.
    ///
    /// - Parameters:
    ///   - receiptData: Receipt data received from the App Store.
    ///   - postCompleted: Returns receipt verification details on success or an error on failure.
    func verifyReceipt(
        receiptData: String,
        postCompleted: @escaping (VerifyReceiptOutput?, MSError?) -> Void
    ) {
        let verifyInput = VerifyRecieptInput.init(
            receiptData: receiptData,
            password: "52992fdbd29e49659cc92c55e0cdfc8d"
        )
        
        MuviAPISDK.controller.verifyReceiptDataTask(verifyInput, token: getAccessTokenFromDefaults()) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "https://sandbox.itunes.apple.com/verifyReceipt")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "https://sandbox.itunes.apple.com/verifyReceipt", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches subscription plans available in the current country.
    ///
    /// - Parameters:
    ///   - page: Requested page number.
    ///   - perPage: Requested number of plans per page.
    ///   - postCompleted: Returns subscription plans on success or an error on failure.
    func getSubScriptionPlans(
        page: Int = 1, perPage: Int = 100, accountType:Int = 3,contentUuid: String = "", deviceType:Int = 3, postCompleted: @escaping (SubscriptionPlansOutputResponse?, MSError?) -> Void
    ) {
        let planListInput = SubscriptionPlansInput(
            page: page, perPage: perPage, account_type: accountType, device_type: deviceType, contentUuid: contentUuid, countryCode: countryCode,
            outputString: DataModel.subscriptionPlans)
        MuviAPISDK.controller.getSubScriptionPlansDataTask(planListInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "billing")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "billing", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Confirms the checkout process using the generated SST token.
    ///
    /// - Parameters:
    ///   - sstToken: SST token generated for the selected subscription plan.
    ///   - postCompleted: Returns the checkout response on success or an error on failure.
    func confirmCheckout(sstToken: String, postCompleted: @escaping (ConfirmCheckoutOutput?, MSError?) -> Void) {
        let input = ConfirmCheckoutInput(token: jwtToken, sstToken: sstToken)
        MuviAPISDK.controller.confirmCheckout(input) { result in
            switch result {
            case .success((let output, _)): postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "payment/confirm-checkout", error: error)
                postCompleted(nil, error)
            }
        }
    }
    /// Generates an SST token for the selected subscription plan and pricing.
    ///
    /// - Parameters:
    ///   - planUUID: Unique identifier of the selected subscription plan.
    ///   - pricingUUID: Unique identifier of the selected pricing option.
    ///   - postCompleted: Returns the generated SST response on success or an error on failure.
    func generateSST(
        planUUID: String, pricingUUID: String, postCompleted: @escaping (GenerateSSTOutput?, MSError?) -> Void
    ) {
        let input = GenerateSSTInput(token: jwtToken, planUUID: planUUID, pricingUUID: pricingUUID)
        MuviAPISDK.controller.generateSSTToken(input) { result in
            switch result {
            case .success((let output, _)): postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "transactions/generate-sst", error: error)
                postCompleted(nil, error)
            }
        }
    }
    /// Cancels an active subscription using the provided subscription UUID.
    ///
    /// - Parameters:
    ///   - subscriptionUUID: Unique identifier of the subscription to be cancelled.
    ///   - postCompleted: Returns the cancellation response on success or an error on failure.
    func cancelSubscription(
        subscriptionUUID: String = "", postCompleted: @escaping (CancelSubscriptionOutput?, MSError?) -> Void
    ) {
        let input = CancelPlanInput(
            token: jwtToken, subscriptionUUID: subscriptionUUID, cancelReasonUUID: "8")
        MuviAPISDK.controller.CancelSubscriptionDataTask(input) { result in
            switch result {
            case .success((let output, _)): postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "subscriptions/cancel", error: error)
                postCompleted(nil, error)
            }
        }
    }
    /// Fetches plans associated with the current user.
    ///
    /// - Parameters:
    ///   - page: Requested page number.
    ///   - perPage: Requested number of plans per page.
    ///   - postCompleted: Returns user plans on success or an error on failure.
    func getPlanLists(page: Int = 1, perPage: Int = 50, postCompleted: @escaping (MyPlansOutputResponse?, MSError?) -> Void) {
        let myplansInput = MyPlansInput(userUuid: userId, page: page, perPage: perPage, deviceType: 3)
        MuviAPISDK.controller.getMyPlansDataTask(myplansInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "billing")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "billing", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches payment history for the current user.
    ///
    /// - Parameter postCompleted: Returns payment history on success or an error on failure.
    func paymentHistory(postCompleted: @escaping (PaymentHistoryOutputResponse?, MSError?) -> Void) {
        let paymentHistoryInput = PaymentHistoryInput(
            page: 1, perPage: 50, userUuid: userId, languageCode: languageCode,
            countryCode: countryCode, outputString: DataModel.paymentHistory)
        MuviAPISDK.controller.getPaymentHistoryDataTask(paymentHistoryInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "billing", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
}

// MARK: - Search

extension ApiGateway {
    
    /// Searches content and returns the matching page of results.
    ///
    /// - Parameters:
    ///   - query: Text used to search content.
    ///   - page: Page number to fetch.
    ///   - searchType: Asset type used to filter search results.
    ///   - isPlaylistSearch: Indicates whether the request searches playlists.
    ///   - postCompleted: Returns search results, the current page, and any request error.
    func getSearchData(
        query: String, page: Int, ugcContentType:Int? = nil, searchType: Int = 0, isPlaylistSearch: Bool = false,contentMetaType:Int = 3,
        postCompleted: @escaping (SearchDataOutputResponse?, Int, MSError?) -> Void
    ) {
        var searchInput = SearchDataInput.init(
            page: page, perPageOffset: Utility.shared.perPageContent, q: query,
            languageCode: languageCode, countryCode: countryCode,
            contentAssetType: String(searchType), contentMetaType: contentMetaType, asset_uploaded: 1,
            isNormalSearch: isPlaylistSearch ? false : true)
        searchInput.ugcContentType = ugcContentType ?? 0
        MuviAPISDK.controller.getSearchDataTask(searchInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _, let currentPage)): postCompleted(output, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, page, error)
                    break
                }
            }
        }
    }
}

// MARK: - Application Configuration

extension ApiGateway {
    
    /// Fetches the application menu.
    ///
    /// - Parameters:
    ///   - input: Input parameters required to fetch the application menu.
    ///   - postCompleted: Returns the app menu response on success or an error on failure.
    func getAppMenu(
        input: AppMenuInput,
        postCompleted: @escaping (AppMenuOutputResponse?, MSError?) -> Void
    ) {
        MuviAPISDK.controller.getAppMenuDataTask(input, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "frontend/app-menu")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "frontend/app-menu", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches and caches the application's level configuration.
    ///
    /// - Parameter postCompleted: Returns level configuration on success or an error on failure.
    func getLevelConfig(postCompleted: @escaping (LevelConfigOutputResponse?, NSDictionary?, MSError?) -> Void) {
        let levelConfigDataInput = LevelConfigInput(outputString: DataModel.levelConfig)
        MuviAPISDK.controller.getLevelConfigDataTask(levelConfigDataInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    self.logAPISuccess(endpoint: "content")
                    CacheData.saveCacheData(with: CacheOperation.cacheAPIName.levelConfig.value, cacheJson: response)
                    postCompleted(output, response, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil,nil, error)
                    break
                }
            }
        }
    }
    /// Fetches the mobile application configuration.
    ///
    /// - Parameter postCompleted: Returns mobile configuration on success or an error on failure.
    func getMobileConfig(
        postCompleted: @escaping (MobileConfigOutput?, MSError?) -> Void
    ) {
        let mobileConfigInput = MobileConfigInput()
        
        MuviAPISDK.controller.getMobileConfigDataTask(mobileConfigInput, jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "mobile-apps/get-mobile-config")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "mobile-apps/get-mobile-config", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Updates the mobile application configuration.
    ///
    /// - Parameter postCompleted: Returns the configuration update response on success or an error on failure.
    func manageMobileConfig(
        postCompleted: @escaping (MobileConfigOutput?, MSError?) -> Void
    ) {
        let mobileConfigInput = MobileConfigInput(
            receiptVerificationUrl: URLForVerifyReceipt.sandbox.rawValue,
            deviceType: 3,
            appKey: Utility.shared.appKey,
            additionalParams: "iOS",
            status: 1
        )
        
        MuviAPISDK.controller.manageMobileConfigDataTask(mobileConfigInput, jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "mobile-apps/manage-mobile-config")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "mobile-apps/manage-mobile-config", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the complete application configuration.
    ///
    /// - Parameter postCompleted: Returns application configuration on success or an error on failure.
    func getAllConfig(postCompleted: @escaping (AllConfigDataOutputResponse?, MSError?) -> Void) {
        let getAllconfigData = AllConfigDataInput.init(languageCode: languageCode)
        MuviAPISDK.controller.getAllConfigDataTask(getAllconfigData, token: jwtToken) { (result) in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "getconfig")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "getconfig", error: error)
                postCompleted(nil, error)
                break
            }
        }
    }
    /// Fetches the base URL and related application configuration.
    ///
    /// - Parameters:
    ///   - appId: Unique identifier of the application.
    ///   - postCompleted: Returns status, base URL, App Store URL, and Meet domain.
    func getBaseURL(
        appId: String,
        postCompleted: @escaping (Bool, String, String, String) -> Void
    ) {
        MuviAPISDK.controller.getBaseURL(appId: appId) { status, baseurl, appstoreurl, meetDomain in
            if status {
                self.logAPISuccess(endpoint: "https://appsassets.muvi.com/\(appId).json")
            } else {
                #if DEBUG
                
                let error = MSError.decodingError(code: 0, message: "Unable to fetch base URL configuration.")
                self.logAPIFailure(endpoint: "https://appsassets.muvi.com/\(appId).json", error: error)
                #endif
            }
            postCompleted(status, baseurl, appstoreurl, meetDomain)
        }
    }
    /// Fetches the available template list.
    ///
    /// - Parameters:
    ///   - input: Input parameters required to fetch the template list.
    ///   - postCompleted: Returns the template list response on success or an error on failure.
    func getTemplateList(
        input: TemplateListInput,
        postCompleted: @escaping (TemplateListOutput?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.getTemplateListDataTask(
            input,
            token: token
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                    
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the root parent ID for the specified content.
    ///
    /// - Parameters:
    ///   - input: Input parameters containing the content UUID.
    ///   - postCompleted: Returns the root parent details on success or an error on failure.
    func getRootParentId(
        input: ParentUuidInput,
        postCompleted: @escaping (ParentUuidOutput?, MSError?) -> Void
    ) {
        MuviAPISDK.controller.getRootParentIdDataTask(input, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content/getRootParentId")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content/getRootParentId", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches Visual Designer configuration.
    ///
    /// - Parameter postCompleted: Returns Visual Designer output, app pages data, or an error on failure.
    func getVDData(
        postCompleted: @escaping (VDOutputModel?, NSDictionary?, MSError?) -> Void
    ) {
        MuviAPISDK.controller.vdAPIDataTask(jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _, let apppagesData)):
                    self.logAPISuccess(endpoint: "frontend/get-store-app-theme-details")
                    postCompleted(output, apppagesData, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "frontend/get-store-app-theme-details", error: error)
                    postCompleted(nil, nil, error)
                }
            }
        }
    }
  
  /// Fetches Shorts Visual Designer configuration.
  ///
  /// - Parameter postCompleted: Returns Shorts Visual Designer output, app pages data, or an error on failure.
  func getShortsVDData(
      postCompleted: @escaping (ShortsVDOutputModel?, NSDictionary?, MSError?) -> Void
  ) {
      MuviAPISDK.controller.shortsVDApiTask(jwtToken) { result in
          DispatchQueue.main.async {
              switch result {
              case .success((let output, _, let apppagesData)):
                  self.logAPISuccess(endpoint: "frontend/get-store-app-shorts-details")
                  postCompleted(output, apppagesData, nil)
              case .failure(let error):
                  self.logAPIFailure(endpoint: "frontend/get-store-app-shorts-details", error: error)
                  postCompleted(nil, nil, error)
              }
          }
      }
  }
}

// MARK: - Device Management

extension ApiGateway {
    /// Adds or registers a device for the user.
    ///
    /// - Parameters:
    ///   - input: Input parameters containing the device details.
    ///   - postCompleted: Returns device details on success or an error on failure.
    func addDevice(
        input: AddDeviceInput,
        postCompleted: @escaping (AddDeviceOutput?, MSError?) -> Void
    ) {
        MuviAPISDK.controller.addDeviceDataTask(input, token: jwtToken) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "device/add")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "device/add", error: error)
                postCompleted(nil, error)
            }
        }
    }
    /// Deletes the specified device from the user's registered devices.
    ///
    /// - Parameters:
    ///   - deviceUuid: Unique identifier of the device to be removed.
    ///   - postCompleted: Returns the delete device response on success or an error on failure.
    func deleteDevice(
        deviceUuid: String,
        postCompleted: @escaping (DeleteDeviceOutputResponse?, MSError?) -> Void
    ) {
        let deleteDeviceInput = DeleteDeviceInput.init(
            token: ":app_token",
            deviceUuid: deviceUuid,
            languageCode: languageCode
        )
        
        MuviAPISDK.controller.deleteDeviceDataTask(deleteDeviceInput, token: getAccessTokenFromDefaults()) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "device/delete")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "device/delete", error: error)
                postCompleted(nil, error)
            }
        }
    }
    
    /// Fetches data for the current device.
    ///
    /// - Parameter postCompleted: Returns device data on success or an error on failure.
    func getDeviceData(
        postCompleted: @escaping (GetDeviceDataOutput?, MSError?) -> Void
    ) {
        var is_subscribed = false
        if UserDefaults.standard.value(forKey: "subscribed") is String {
            is_subscribed = true
        }
        
        let inputParameters = GetDeviceDataInput(
            deviceId: PushNotification.shared.deviceUUID ?? "",
            is_subscribed: is_subscribed
        )
        
        MuviAPISDK.controller.getDeviceDataTask(inputParameters, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "user/device/get-device-data")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/device/get-device-data", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the registered devices for the user.
    ///
    /// - Parameters:
    ///   - page: Page number to fetch.
    ///   - perPage: Number of devices to fetch per page.
    ///   - postCompleted: Returns the device list on success or an error on failure.
    func getDevices(
        page: Int = 1, perPage: Int = 10,
        postCompleted: @escaping (DeviceOutputResponse?, MSError?) -> Void
    ) {
        let deviceListInput = DevicesInput.init(
            perPage: perPage, page: page, userUuid: userId,
            languageCode: languageCode,
            countryCode: countryCode
        )
        
        MuviAPISDK.controller.getDevicesDataTask(deviceListInput, token: getAccessTokenFromDefaults()) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "device")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "device", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    
}
// MARK: - Location Services

extension ApiGateway {
    
    /// Checks geographic availability for the current IP address.
    ///
    /// - Parameter postCompleted: Returns true when content is geographically available, otherwise false.
    func checkGeoBlock(
        postCompleted: @escaping (Bool) -> Void
    ) {
        let geoBlockInput = CheckGeoBlockInput(ipAddress: ":ip")
        
        MuviAPISDK.controller.checkGeoBlockDataTask(input: geoBlockInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "geo-block/check-geo-block")
                    let geoBlockOutput = output.data
                    if geoBlockOutput?.available ?? true {
                        let _ = result.map({ tt in
                            let data = tt.1.object(forKey: "data") as? NSDictionary
                            let location_details = data?.value(forKey: "location_details") as? NSDictionary
                            let country_code = location_details?.value(forKey: "country_code") ?? ""
                            let country_name = location_details?.value(forKey: "country_name") ?? ""
                            UserDefaults.standard.setValue(country_code, forKey: "country_code")
                            UserDefaults.standard.setValue(country_name, forKey: "country_name")
                            UserDefaults.standard.synchronize()
                        })
                        postCompleted(true)
                    }
                    else {
                        self.appD?.isGeoBlockRestricted = false
                        self.appD?.geoBlockErrorMsg = output.message ?? "This app is not available in your country."
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "showGeoBlockRestriction"), object: nil)
                        postCompleted(false)
                    }
                case .failure(let error):
                    self.logAPIFailure(endpoint: "geo-block/check-geo-block", error: error)
                    postCompleted(false)
                }
            }
        }
    }
    /// Fetches the current IP address.
    ///
    /// - Parameter postCompleted: Returns the IP address on success or an error on failure.
    func getIPAddress(
        postCompleted: @escaping (String?, MSError?) -> Void
    ) {
        MuviAPISDK.controller.getIPAddress() { result in
            switch result {
            case .success(let (output, _)):
                self.logAPISuccess(endpoint: "https://ip2loc.muvi.com/get-ip")
                postCompleted(output.ip, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "https://ip2loc.muvi.com/get-ip", error: error)
                postCompleted(nil, error)
            }
        }
    }
}

// MARK: - Authentication

extension ApiGateway {
    
    /// Registers a user and stores the returned session and profile details.
    ///
    /// - Parameters:
    ///   - fullName: Full name of the user.
    ///   - email: Email address of the user.
    ///   - mobile: Mobile number of the user.
    ///   - password: Password used to create the account.
    ///   - referralCode: Optional referral code associated with registration.
    ///   - postCompleted: Returns registration details on success or an error on failure.
    func registerUser(
        fullName: String, email: String, mobile: String, password: String, referralCode: String,
        postCompleted: @escaping (RegisterUserOutputResponse?, MSError?) -> Void
    ) {
        let deviceID = self.getUniqueDeviceIdentifierAsString()
        let registerUserInput = RegisterUserInput.init(
            token: ":app_token", fullName: fullName, mobile: mobile, email: email, password: password,
            deviceId: deviceID, referralCode: referralCode, marketingConsent: "")
        MuviAPISDK.controller.registerUserDataTask(registerUserInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                    UserDefaults.standard.set("YES", forKey: "Keylogin")
                    UserDefaults.standard.set(output.data?.userUuid, forKey: "id")
                    UserDefaults.standard.set(output.data?.email, forKey: "registeredemail")
                    UserDefaults.standard.set(password, forKey: UDKey.PASSWORD)
                    UserDefaults.standard.set(
                        output.data?.mobile != nil ? output.data?.mobile : mobile, forKey: UDKey.MOBILE_NO)
                    UserDefaults.standard.set(output.data?.name, forKey: UDKey.DISPLAY_NAME)
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: output.data?.name ?? "")
                    UDConstant.setStringFromDefaults(
                        key: UDKey.CHAT_GUEST_EMAILADDRESS, value: output.data?.email ?? "")
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.set(0, forKey: "logOutStatus")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "registration", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Authenticates a user and stores the returned session and profile details.
    ///
    /// - Parameters:
    ///   - email: Email address used for authentication.
    ///   - password: Password used for authentication.
    ///   - mobileNo: Mobile number used for authentication when applicable.
    ///   - deviceId: Unique identifier of the device.
    ///   - fcmToken: Firebase Cloud Messaging token for push notifications.
    ///   - postCompleted: Returns login details on success or an error on failure.
    func loginUser(
        email: String, password: String, mobileNo: String, deviceId: String, fcmToken: String,
        postCompleted: @escaping (LoginUserOutputResponse?, MSError?) -> Void
    ) {
        let loginInput = LoginUserInput(
            email: email, password: password, mobileNo: mobileNo, deviceInfo: "iPhone", deviceId: deviceId,
            osVersion: "", fcmToken: fcmToken)
        MuviAPISDK.controller.loginUserDataTask(loginInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                    UserDefaults.standard.set("YES", forKey: "Keylogin")
                    UserDefaults.standard.set(output.data?.userUuid, forKey: "id")
                    UserDefaults.standard.set(output.data?.email, forKey: "registeredemail")
                    UserDefaults.standard.set(password, forKey: UDKey.PASSWORD)
                    UserDefaults.standard.set(
                        output.data?.mobile != nil ? output.data?.mobile : mobileNo, forKey: UDKey.MOBILE_NO)
                    UserDefaults.standard.set(output.data?.name, forKey: UDKey.DISPLAY_NAME)
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: output.data?.name ?? "")
                    UDConstant.setStringFromDefaults(
                        key: UDKey.CHAT_GUEST_EMAILADDRESS, value: output.data?.email ?? "")
                    UDConstant.setStringFromDefaults(key: UDKey.PROFILE_IMAGE_URL, value: "")
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.set(0, forKey: "logOutStatus")
                    UserDefaults.standard.set(1, forKey: "searchUserLogin")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "login", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Logout enduser and invalidate token.
    ///
    func logoutUser(postCompleted: @escaping (Bool, MSError?) -> Void) {
        MuviAPISDK.controller.logOutUserDataTask(jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    postCompleted(true, nil)

                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/end-user-logout", error: error)
                    postCompleted(false, error)
                }
            }
        }
    }
    /// Authenticates a user through the configured single sign-on provider.
    ///
    /// - Parameters:
    ///   - email: Email address supplied by the identity provider.
    ///   - mobileNo: Mobile number supplied by the identity provider.
    ///   - name: Display name supplied by the identity provider.
    ///   - sso: Single sign-on provider identifier.
    ///   - deviceId: Unique identifier of the device.
    ///   - fcmToken: Firebase Cloud Messaging token for push notifications.
    ///   - postCompleted: Returns login details on success or an error on failure.
    func loginUsingSSO(
        email: String, mobileNo: String, name: String, sso: String, deviceId: String, fcmToken: String,
        postCompleted: @escaping (LoginUserOutputResponse?, MSError?) -> Void
    ) {
        let deviceID = self.getUniqueDeviceIdentifierAsString()
        let input = RegisterUserInput(
            token: ":app_token", fullName: name, mobile: mobileNo, email: email, password: "", deviceId: deviceID,
            referralCode: "", marketingConsent: "")
        MuviAPISDK.controller.loginUserWithSSOCredentials(input, SSO: sso, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    UserDefaults.standard.removeObject(forKey: "UserIdForGuest")
                    UserDefaults.standard.set("YES", forKey: "Keylogin")
                    UserDefaults.standard.set(output.data?.userUuid, forKey: "id")
                    UserDefaults.standard.set(output.data?.email, forKey: "registeredemail")
                    UserDefaults.standard.set(
                        output.data?.mobile != nil ? output.data?.mobile : mobileNo, forKey: UDKey.MOBILE_NO)
                    UserDefaults.standard.set(output.data?.name, forKey: UDKey.DISPLAY_NAME)
                    UDConstant.setStringFromDefaults(key: UDKey.CHAT_GUEST_NAME, value: output.data?.name ?? "")
                    UDConstant.setStringFromDefaults(
                        key: UDKey.CHAT_GUEST_EMAILADDRESS, value: output.data?.email ?? "")
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.set(0, forKey: "logOutStatus")
                    UserDefaults.standard.set(1, forKey: "searchUserLogin")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/sso/social-login", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Requests password recovery for the specified email address.
    ///
    /// - Parameters:
    ///   - email: Email address associated with the account.
    ///   - postCompleted: Returns password-recovery details and a status message.
    func forgotPassword(email: String, postCompleted: @escaping (ForgotPasswordOutputResponse?, String?) -> Void) {
        let appToken = UserDefaults.standard.value(forKey: "app_token") as? String
        let forgotpasswordInput = ForgotPasswordInput.init(
            token: appToken ?? "", email: email, generatePwd: true,
            languageCode: languageCode)
        MuviAPISDK.controller.forgotPasswordDataTask(forgotpasswordInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, output.message)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "forgot-password", error: error)
                    postCompleted(nil, "\(error.errorDescription)")
                    break
                }
            }
        }
    }
    /// Deletes the current user account.
    ///
    /// - Parameter postCompleted: Returns the delete user response on success or an error on failure.
    func deleteUser(
        postCompleted: @escaping (DeleteUserOutputResponse?, MSError?) -> Void
    ) {
        let deleteUserInput = DeleteUserInput(userUuid: userId)
        
        MuviAPISDK.controller.deleteUserDataTask(deleteUserInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "end-user/delete")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "end-user/delete", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Sends a one-time password to the specified contact destination.
    ///
    /// - Parameters:
    ///   - emailId: Email address that receives the one-time password.
    ///   - username: User name associated with the verification request.
    ///   - mobileNumber: Mobile number that receives the one-time password.
    ///   - requestEventType: Event type associated with the verification request.
    ///   - postCompleted: Returns OTP request details on success or an error on failure.
    func sendOtp(
        emailId: String = "", username: String = "", mobileNumber: String, requestEventType: String,
        postCompleted: @escaping (SendOtpOutput?, MSError?) -> Void
    ) {
        let sendOtpInput = SendOtpInput(
            otp_request_event_type: requestEventType, otp_request_mobile: mobileNumber, otp_request_email: emailId,
            username: username)
        MuviAPISDK.controller.sendOtpDataTask(sendOtpInput, jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/send-otp", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Resends a one-time password for the specified verification request.
    ///
    /// - Parameters:
    ///   - mobileNumber: Mobile number that receives the one-time password.
    ///   - requestEventType: Event type associated with the verification request.
    ///   - emailId: Email address that receives the one-time password.
    ///   - username: User name associated with the verification request.
    ///   - postCompleted: Returns OTP resend details on success or an error on failure.
    func resendOtp(
        mobileNumber: String, requestEventType: String, emailId: String, username: String,
        postCompleted: @escaping (ResendOtpOutput?, MSError?) -> Void
    ) {
        let resendOtpInput = ResendOtpInput(
            otp_request_event_type: requestEventType, otp_request_mobile: mobileNumber, resend_otp_request: true,
            otp_request_email: emailId, username: username)
        MuviAPISDK.controller.reSendOtpDataTask(resendOtpInput, jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/send-otp", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Validates a one-time password for the specified verification request.
    ///
    /// - Parameters:
    ///   - mobileNumber: Mobile number associated with the verification request.
    ///   - emailId: Email address associated with the verification request.
    ///   - username: User name associated with the verification request.
    ///   - otp: One-time password to validate.
    ///   - requestEventType: Event type associated with the verification request.
    ///   - postCompleted: Returns OTP validation details on success or an error on failure.
    func validateOtp(
        mobileNumber: String, emailId: String, username: String, otp: String, requestEventType: String,
        postCompleted: @escaping (ValidateOtpOutput?, MSError?) -> Void
    ) {
        let validateOtpInput = ValidateOtpInput(
            otp_request_event_type: requestEventType, otp_request_mobile: mobileNumber, otp_value: otp,
            otp_request_email: emailId, username: username)
        MuviAPISDK.controller.validateOtpDataTask(validateOtpInput, jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/validate-otp", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
}

// MARK: - Session Management

extension ApiGateway {
    
    /// Requests and stores access and refresh tokens for the configured application.
    ///
    /// - Parameter postCompleted: Returns whether tokens were stored successfully and any request error.
    func getTokenDetails(postCompleted: @escaping (UserTokenDetailsFromRefreshTokenOutput?, NSDictionary?, MSError?) -> Void) {
        let userTokenDetails = UserTokenDetailsInput.init(
            appID: Utility.shared.appID, secretKey: Utility.shared.secretKey)
        MuviAPISDK.controller.getUserTokenDetailsDataTask(userTokenDetails) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    self.logAPISuccess(endpoint: "get-user-token-details")
                    UserDefaults.standard.set(output.response?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.response?.refreshToken, forKey: "refreshToken")
                    UserDefaults.standard.synchronize()
                    postCompleted(output, response, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "get-user-token-details", error: error)
                    postCompleted(nil, nil, error)
                }
            }
        }
    }
    /// Refreshes and stores the current authentication tokens.
    ///
    /// - Parameter postCompleted: Returns whether token refresh succeeded and any request error.
    func refreshToken(postCompleted: @escaping (UserTokenDetailsOutput?, MSError?) -> Void) {
        let token = UserDefaults.standard.string(forKey: "refreshToken")!
        MuviAPISDK.controller.refreshTokenDataTask(token: token) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "get-user-access-token")
                    UserDefaults.standard.set(output.response?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.response?.refreshToken, forKey: "refreshToken")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "get-user-access-token", error: error)
                    self.appD?.isrefreshTokenPass = false
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Validates the current JWT token.
    ///
    /// - Parameter postCompleted: Returns token validation details on success or an error on failure.
    func validateToken(
        postCompleted: @escaping (ValidateTokenOutput?, MSError?) -> Void
    ) {
        let validateTokenInput = ValidateTokenInput.init()
        
        MuviAPISDK.controller.validateTokenDataTask(validateTokenInput, token: jwtToken) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "validateToken")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "validateToken", error: error)
                postCompleted(nil, error)
            }
        }
    }
}

// MARK: - Support

extension ApiGateway {
    /// Submits a contact request to the configured store support address.
    ///
    /// - Parameters:
    ///   - email: Email address of the person making the request.
    ///   - firstname: First name of the person making the request.
    ///   - lastname: Last name of the person making the request.
    ///   - message: Support message to submit.
    ///   - postCompleted: Returns the server response on success or an error on failure.
    func contactUsCall(
        email: String, firstname: String, lastname: String, message: String,
        postCompleted: @escaping (NSDictionary?, MSError?) -> Void
    ) {
        let storeEmail: String = UserDefaults.standard.value(forKey: "store_email") as? String ?? ""
        let contactusInput = ContactUsInput(
            firstname: firstname, lastname: lastname, email: email, phone: "", reason: "Others", message: message,
            storeemail: storeEmail)
        let token = jwtToken
        MuviAPISDK.controller.contactUsDataTask(contactusInput, token: token) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((_, let response)): postCompleted(response, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "contactus", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches application form data and stores the privacy policy URL.
    func getPrivacyPolicyURL() {
        let appFormDatainput = AppFormDataInput(outputString: DataModel.appFormData)
        MuviAPISDK.controller.getAppFormDataTask(appFormDatainput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "getappform")
                    for i in (0..<(output.data?.section?[0].code!.count)!) {
                        let nodelabel = output.data?.section?[0].code?[i].nodeLabel ?? ""
                        if nodelabel == "Privacy Policy URL" {
                            UserDefaults.standard.set(output.data?.section?[0].code?[i].nodeValue, forKey: "nodeValue")
                        } else {
                        }
                    }
                case .failure(let error):
                    self.logAPIFailure(endpoint: "getappform", error: error)
                    self.appD?.isrefreshTokenPass = false
                }
            }
        }
    }
}

// MARK: - Language Translation

extension ApiGateway {
    /// Fetches language translations for the specified language code.
    ///
    /// - Parameters:
    ///   - languageCode: Language code used to fetch translations.
    ///   - postCompleted: Returns translation response on success or an error on failure.
    func getLanguageTranslation(
        languageCode: String,
        postCompleted: @escaping (NSDictionary?, MSError?) -> Void
    ) {
        let inputParameters = LanguageTranslationListInput(lang_code: languageCode, clearcache: "false")
        
        MuviAPISDK.controller.getLanguageTranslationDataTask(inputParameters, jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((_, let response)):
                    self.logAPISuccess(endpoint: "translation")
                    postCompleted(response, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "translation", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches all available languages for the specified country.
    ///
    /// - Parameters:
    ///   - countryCode: Country code used to fetch the language list.
    ///   - postCompleted: Returns language details, response data, or an error on failure.
    func getAllLanguageList(
        countryCode: String,
        postCompleted: @escaping (AllLanguageOutput?, NSDictionary?, MSError?) -> Void
    ) {
        let inputParameters = AllLanguageInput(country_Code: countryCode)
        
        MuviAPISDK.controller.getAllLanguageListDataTask(inputParameters, jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    self.logAPISuccess(endpoint: "util/language-listing")
                    postCompleted(output, response, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "util/language-listing", error: error)
                    postCompleted(nil, nil, error)
                }
            }
        }
    }
    /// Adds default language translations.
    ///
    /// - Parameters:
    ///   - keywords: Translation keywords.
    ///   - category: Translation category.
    ///   - subCategory: Translation sub-category.
    ///   - tag: Translation tag.
    ///   - postCompleted: Returns translation response on success or an error on failure.
    func addDefaultLanguageTranslation(
        keywords: [String], category: String, subCategory: String, tag: String,
        postCompleted: @escaping (AddLanguageTranslationOutput?, MSError?) -> Void
    ) {
        let inputParameter = AddLanguageTranslationInput(
            keywords: keywords, category: category, sub_category: subCategory, tag: tag
        )
        
        MuviAPISDK.controller.addDefaultLanguageTranslationDataTask(inputParameter, jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "translation/add-default-translation")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "translation/add-default-translation", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the available language list.
    ///
    /// - Parameter postCompleted: Returns language list details on success or an error on failure.
    func getLanguageList(
        postCompleted: @escaping (LangugeOutputResponse?, MSError?) -> Void
    ) {
        let languageListInput = LanguageListInput(
            languageCode: languageCode, countryCode: countryCode
        )
        
        MuviAPISDK.controller.getLanguageListDataTask(languageListInput, token: jwtToken) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "get-language-list")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "get-language-list", error: error)
                postCompleted(nil, error)
            }
        }
    }
}
// MARK: - Media Activity and Offline Playback

extension ApiGateway {
    
    /// Fetches the playback queue for specified content or a playlist.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the content.
    ///   - playlistUuid: Optional unique identifier of the playlist.
    ///   - isEnduserPlaylist: Value indicating whether the playlist belongs to an end user.
    ///   - postCompleted: Returns request status, a message, queue details, and any request error.
    func getMediaQueue(
        _ contentUuid: String, playlistUuid: String = "", isEnduserPlaylist: Int = 0,
        postCompleted: @escaping (Bool, String, MediaQueueOutputResponse?, MSError?) -> Void
    ) {
        let mediaQueueInput = MediaQueueInput(
            contentUuid: contentUuid, playlistUuid: playlistUuid,
            languageCode: languageCode, countryCode: countryCode,
            isEnduserPlaylist: isEnduserPlaylist)
        MuviAPISDK.controller.getMediaQueueDataTask(mediaQueueInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(true, output.message ?? "", output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "player", error: error)
                    postCompleted(true, error.localizedDescription, nil, error)
                }
            }
        }
    }
    /// Records media playback progress using normalized time values.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the played content.
    ///   - seasonUUID: Unique identifier of the content season.
    ///   - playedLength: Amount of content already played, expressed as a string.
    ///   - contentType: Type of content being played.
    ///   - mediaType: Type of media being played.
    ///   - resumeTime: Playback position used to resume the content.
    ///   - watchStatus: Current watch status.
    ///   - contentParentUuid: Unique identifier of the parent content.
    ///   - isPlaylist: Value indicating whether playback belongs to a playlist.
    ///   - isDrm: Value indicating whether the content uses DRM.
    ///   - mediaDuration: Total duration of the media.
    ///   - timeStamp: Timestamp associated with the media log.
    ///   - maturityRating: Optional maturity rating of the content.
    ///   - customData: Additional data attached to the media log.
    /// - Note: A `mediaType` of `1` represents VOD and `2` represents AOD.
    func callMediaLog(
        contentUuid: String, seasonUUID: String, playedLength: String, contentType: String, mediaType: String,
        resumeTime: String, watchStatus: String, contentParentUuid: String, isPlaylist: Int, isDrm: Int = 0,
        mediaDuration: Double, timeStamp: String, maturityRating: Int = 0, ugcContentType: Int? = nil, customData: MediaLogCustomData
    ) {
        var mediaLogInput = MediaLogInput()
        mediaLogInput.contentUuid = contentUuid
        mediaLogInput.deviceType = "3"
        mediaLogInput.ipAddress = ipAddress
        mediaLogInput.country = countryName
        mediaLogInput.countryCode = countryCode
        mediaLogInput.contentType = contentType
        mediaLogInput.mediaType = mediaType
        if seasonUUID != contentParentUuid { mediaLogInput.contentSeasonUuid = seasonUUID }
        // 1. 1. Played length and resume time will be round off
        // 2. media duration will be in decimal
        // Converting the playedLength and resumeTime to Double, round off, and then convert back to String
        if let playedLengthDouble = Double(playedLength), let resumeTimeDouble = Double(resumeTime) {
            if playedLengthDouble.isNaN || playedLengthDouble.isInfinite {
                mediaLogInput.playedLength = "0.0"
            } else {
                mediaLogInput.playedLength = String(Int(playedLengthDouble.rounded()))
            }
            if resumeTimeDouble.isNaN || resumeTimeDouble.isInfinite {
                mediaLogInput.resumeTime = "0.0"
            } else {
                mediaLogInput.resumeTime = String(Int(resumeTimeDouble.rounded()))
            }
        } else {
            mediaLogInput.playedLength = "0.0"
            mediaLogInput.resumeTime = "0.0"
        }
        mediaLogInput.watchStatus = watchStatus
        mediaLogInput.languageCode = languageCode
        mediaLogInput.contentParentUuid = contentParentUuid
        mediaLogInput.isPlaylist = isPlaylist
        mediaLogInput.isDrm = isDrm
        mediaLogInput.customData = customData
        mediaLogInput.mediaDuration = mediaDuration
        mediaLogInput.ugcContentType = ugcContentType
        mediaLogInput.profileUuid =
        (UDConstant.getStringFromDefaults(key: UDKey.MULTIPLE_PROFILE) == "1")
        && UserDefaults.standard.string(forKey: UDKey.KEYLOGIN) != nil
        ? UDConstant.getStringFromDefaults(key: UDKey.PROFILE_UUID) : ""
        if maturityRating != 0 { mediaLogInput.contentMaturityRating = maturityRating }
        guard let token = UserDefaults.standard.string(forKey: "jwtToken") else { return }
        MuviAPISDK.controller.mediaLogDataTask(mediaLogInput, timeStamp: timeStamp, token: token) { (result) in
            switch result {
            case .success((_, _)): break
            case .failure(let error):
                self.logAPIFailure(endpoint: "player/media-log", error: error)
                break
            }
        }
    }
    /// Fetches the user's media played history.
    ///
    /// - Parameters:
    ///   - postCompleted: Returns media played history on success or an error on failure.
    func getMediaPlayedHistory( page:Int = 1, perPage:Int = 10,ugcContentType:Int? = nil,
                                postCompleted: @escaping (MediaPlayedHistoryOutput?, MSError?) -> Void
    ) {
        var input = MediaPlayedHistoryInput.init(userUuid: userId, perPage: perPage, page: page, languageCode: languageCode, countryCode: countryCode)
        input.ugcContentType = ugcContentType
        MuviAPISDK.controller.getMediaPlayedHistoryDataTask(input, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "player")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "player", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the remaining offline-view window and download metadata.
    ///
    /// - Parameters:
    ///   - params: Header values required by the offline-view request.
    ///   - url: URL of the offline-view endpoint.
    ///   - postCompleted: Returns request status, message, expiry time, creation date, and download message.
    func getOfflineViewRemainingTime(
        _ params: [String: String], url: String,
        postCompleted:
        @escaping (
            _ succeeded: Bool, _ msg: String, _ accessExpiryTime: Int, _ createdDate: Int,
            _ downloadCompleteMsg: String
        ) -> Void
    ) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "GET"
        for index: Int in 0..<params.keys.count {
            request.setValue(params[Array(params.keys)[index]], forHTTPHeaderField: Array(params.keys)[index])
        }
        request.setValue(UserDefaults.standard.string(forKey: "LangChoose") ?? "en", forHTTPHeaderField: "lang_code")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(with: request) { (data, response, error) in
            self.handleHTTPResponse(response)
            guard let data = data else {
                self.logAPIFailure(endpoint: url, error: nil)
                return
            }
            var json: NSDictionary!
            do {
                json = try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                if let parseJson = json {
                    if let success = parseJson["code"] as? Int {
                        if success == 200 {
                            var accessExpiryTime = 0
                            if let accessTime = json["access_expiry_time"] as? Int {
                                accessExpiryTime = accessTime
                            } else if let accessTime = json["access_expiry_time"] as? String {
                                accessExpiryTime = Int(accessTime) ?? 0
                            } else {
                                accessExpiryTime = 0
                            }
                            let createdDate = json["created_date"] as? Int ?? 0
                            let downloadCompleteMsg = json["download_complete_msg"] as? String ?? ""
                            postCompleted(
                                true, json["msg"] as? String ?? "", accessExpiryTime, createdDate, downloadCompleteMsg)
                        } else {
                            let message = json["msg"] as? String ?? ""
                            let apiError = MSError.invalidResponseError(code: success, message: message)
                            self.logAPIFailure(endpoint: url, error: apiError)
                            postCompleted(false, json["msg"] as? String ?? "", 0, 0, "")
                        }
                    }
                    return
                } else {
                    postCompleted(false, json["msg"] as? String ?? "", 0, 0, "")
                }
            } catch {
                let apiError = MSError.decodingError(code: 0, message: error.localizedDescription)
                self.logAPIFailure(endpoint: url, error: apiError)
                postCompleted(false, "Error", 0, 0, "")
            }
        }
        task.resume()
    }
    /// Fetches a PallyCon offline license token.
    ///
    /// - Parameters:
    ///   - params: Header values required by the offline-license request.
    ///   - url: URL of the offline-license endpoint.
    ///   - postCompleted: Returns request status, message, and offline-license token data.
    func getOfflineLicenseTokenWebService(
        _ params: [String: String], url: String,
        postCompleted: @escaping (_ succeeded: Bool, _ msg: String, _ data: OfflineLicenseTokenModel) -> Void
    ) {
        var request = URLRequest(url: URL(string: url)!)
        let session = URLSession.shared
        request.httpMethod = "POST"
        request.setValue(params["authToken"], forHTTPHeaderField: "authToken")
        request.setValue(params["stream_uniq_id"], forHTTPHeaderField: "stream_uniq_id")
        request.setValue("2", forHTTPHeaderField: "license_type")
        request.setValue("2", forHTTPHeaderField: "drm_provider")
        request.setValue(UserDefaults.standard.string(forKey: "countryRestrictionValue"), forHTTPHeaderField: "country")
        request.setValue(
            (UserDefaults.standard.string(forKey: "InternetSpeed") ?? "1.0"), forHTTPHeaderField: "internet_speed")
        request.setValue(params["lang_code"], forHTTPHeaderField: "lang_code")
        request.setValue(UserDefaults.standard.string(forKey: "id") ?? "", forHTTPHeaderField: "user_id")
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let task = session.dataTask(
            with: request,
            completionHandler: { data, response, error -> Void in
                self.handleHTTPResponse(response)
                guard let data = data else {
                    self.logAPIFailure(endpoint: url, error: nil)
                    postCompleted(false, "Error", OfflineLicenseTokenModel())
                    return
                }
                do {
                    let json =
                    try JSONSerialization.jsonObject(with: data, options: .mutableLeaves) as? NSDictionary
                    ?? NSDictionary()
                    if (json["code"] as? Int ?? 0) == 200 {
                        var offlineLicenseToken = OfflineLicenseTokenModel()
                        offlineLicenseToken.offlineLicenseUrl = json["offline_license_url"] as? String ?? ""
                        offlineLicenseToken.offlineLicenseToken = json["offline_license_token"] as? String ?? ""
                        postCompleted(true, json["msg"] as? String ?? "", offlineLicenseToken)
                    } else {
                        let statusCode = json["code"] as? Int ?? 0
                        let message = json["msg"] as? String ?? "Error"
                        let apiError = MSError.invalidResponseError(code: statusCode, message: message)
                        self.logAPIFailure(endpoint: url, error: apiError)
                        postCompleted(false, "Error", OfflineLicenseTokenModel())
                    }
                } catch {
                    let apiError = MSError.decodingError(code: 0, message: error.localizedDescription)
                    self.logAPIFailure(endpoint: url, error: apiError)
                    postCompleted(false, "Error", OfflineLicenseTokenModel())
                }
            })
        task.resume()
    }
    /// Records a content download event.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the downloaded content.
    ///   - contentName: Name of the downloaded content.
    ///   - contentParentUuid: Unique identifier of the parent content.
    ///   - contentType: Type of downloaded content.
    ///   - mediaType: Media type of the downloaded content.
    ///   - uploadedUserType: Type of user who uploaded the content.
    ///   - contentCreatedby: Identifier of the content creator.
    ///   - postCompleted: Returns the logging response on success or an error on failure.
    func loggerForDownload(
        contentUuid: String, contentName: String, contentParentUuid: String, contentType: Int, mediaType: Int,
        uploadedUserType: String, contentCreatedby: String, postCompleted: @escaping (NSDictionary?, MSError?) -> Void
    ) {
        let loggerDataInput = DownloadInsertDataInput(
            contentUuid: contentUuid, contentName: contentName, contentParentUuid: contentParentUuid,
            contentType: contentType, mediaType: mediaType, uploadedUserType: uploadedUserType,
            contentCreatedBy: contentCreatedby)
        MuviAPISDK.controller.loggerForDownloadDataTask(loggerDataInput, token: jwtToken) {
            result in
            switch result {
            case .success((let response)): postCompleted(response, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "analytics/secure-producer/", error: error)
                postCompleted(nil, error)
                break
            }
        }
    }

    /// Set stream status
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the streaming content.
    ///   - contentType: Type of streaming content.
    ///   - mediaType: Media type of the streaming content.
    ///   - contentCreatedby: Identifier of the content creator.
    ///   - isSessionEnded: Whether stream is going on or end
    ///     0: stream started, 1: stream ended
    func streamRestriction(contentUuid: String,
                           contentType: Int,
                           isSessionEnded: Int,
                           mediaType: Int,
                           postCompleted: @escaping (StreamRestrictionOutput?, MSError?) -> Void) {
        
        let loggerDataInput = StreamRestrictionInput(contentType: contentType,
                                                     deviceType: 3,
                                                     isSessionEnded: isSessionEnded,
                                                     mediaType: mediaType,
                                                     playedFrom: 1,
                                                     deviceUniqueId: AdMacros.shared.getDeviceID(),
                                                     languageCode: languageCode,
                                                     contentUuid: contentUuid)

        MuviAPISDK.controller.setStreamRestrictionDataTask(loggerDataInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
}

// MARK: - Partner Content

extension ApiGateway {
    
    /// Fetches partner content using the specified user and ownership filters.
    ///
    /// - Parameters:
    ///   - userUuid: Unique identifier of the partner user.
    ///   - page: Page number to fetch.
    ///   - perPage: Maximum number of content items to return per page.
    ///   - caller: Caller value supplied to the partner-content request.
    ///   - contentUuid: Unique identifier used to filter partner content.
    ///   - userType: Type of user requesting partner content.
    ///   - onlyParent: Indicates whether only parent content should be returned.
    ///   - ugcContentType: User-generated content type used to filter results.
    ///   - postCompleted: Returns partner content, the current page, and any request error.
    func getPartnerContentsList(
        userUuid: String, page: Int, perPage: Int, caller: String, contentUuid: String, userType: String,
        onlyParent: Bool, ugcContentType: Int,
        postCompleted: @escaping (PartnerContentListOutputResponse?, Int, MSError?) -> Void
    ) {
        let partnerContentList = PartnerContentListInput(
            userUuid: userUuid, page: page, perPage: perPage, caller: caller, contentUuid: contentUuid,
            userType: userType, onlyParent: onlyParent, ugcContentType: ugcContentType)
        MuviAPISDK.controller.partnerContentListDataTask(partnerContentList, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    if currentPage == 1 {
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.ContentList.value + userUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, partnerContentList.page, error)
                    break
                }
            }
        }
    }
    /// Fetches content partner details.
    ///
    /// - Parameter postCompleted: Returns content partner details, response data, or an error on failure.
    func getContentPartners(
        postCompleted: @escaping (ContentPartnerOutputResponse?, NSDictionary?, MSError?) -> Void
    ) {
        let getPartnerData = ContentPartnerInput.init()
        
        MuviAPISDK.controller.contentPartnerDataTask(getPartnerData, token: jwtToken) { result in
            switch result {
            case .success((let output, let response)):
                self.logAPISuccess(endpoint: "user")
                postCompleted(output, response, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "user", error: error)
                postCompleted(nil, nil, error)
            }
        }
    }
}

// MARK: - Reviews

extension ApiGateway {
    
    /// Submits a rating and review for specified content.
    ///
    /// - Parameters:
    ///   - userUuid: Unique identifier of the reviewing user.
    ///   - contentUuid: Unique identifier of the reviewed content.
    ///   - rating: Numeric rating assigned to the content.
    ///   - comment: Review text supplied by the user.
    ///   - isDisabled: Indicates whether the review should be disabled.
    ///   - postCompleted: Returns review details on success or an error on failure.
    func postReview(
        userUuid: String, contentUuid: String, rating: Int, comment: String, isDisabled: Bool = false,
        postCompleted: @escaping (ReviewRatingOutput?, MSError?) -> Void
    ) {
        let reviewRatingInput = ReviewRatingInput(
            userUuid: userUuid, contentUuid: contentUuid, rating: rating, comment: comment, isdisabled: isDisabled)
        MuviAPISDK.controller.addReviewandRatingDataTask(reviewRatingInput, jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content/reviews/save", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches paginated reviews for specified content.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the content.
    ///   - contentName: Name of the content.
    ///   - page: Page number to fetch.
    ///   - perPage: Maximum number of reviews to return per page.
    ///   - postCompleted: Returns reviews, any request error, and the current page.
    func reviewListing(
        contentUuid: String, contentName: String, page: Int, perPage: Int,
        postCompleted: @escaping (ReviewListingOutput?, MSError?, Int) -> Void
    ) {
        let reviewListingInput = ReviewListingInput(contentUuid: contentUuid, page: page, perPage: perPage)
        MuviAPISDK.controller.reviewandRatingListingDataTask(reviewListingInput, jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _, let currentPage)): postCompleted(output, nil, currentPage)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error, reviewListingInput.page)
                    break
                }
            }
        }
    }
}

// MARK: - Push Notifications

extension ApiGateway {
    
    /// Registers a device and its push-notification token for a user.
    ///
    /// - Parameters:
    ///   - appToken: Application token used by the device request.
    ///   - deviceUUID: Unique identifier of the device.
    ///   - fcmToken: Firebase Cloud Messaging token for push notifications.
    ///   - userUuid: Unique identifier of the user.
    ///   - postCompleted: Returns registration status and an optional error message.
    func saveDeviceDetails(
        appToken: String, deviceUUID: String, fcmToken: String, userUuid: String,
        postCompleted: @escaping (Bool?, String?) -> Void
    ) {
        let inputParameters: SaveDeviceDataInput = SaveDeviceDataInput(
            appToken: appToken, deviceId: deviceUUID, fcmToken: fcmToken, userUuid: userUuid, deviceType: 3)
        let token = UserDefaults.standard.string(forKey: "jwtToken") ?? ""
        MuviAPISDK.controller.saveDeviceDataTask(inputParameters, token) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    if output.code == 200 {
                        postCompleted(true, nil)
                        return
                    }
                    postCompleted(false, nil)
                    return
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/device/save-device-data", error: error)
                    postCompleted(false, error.localizedDescription)
                    break
                }
            }
        }
    }
    /// Fetches paginated push notifications for the registered device.
    ///
    /// - Parameters:
    ///   - page: Page number to fetch.
    ///   - perPage: Maximum number of notifications to return per page.
    ///   - postCompleted: Returns notifications, a status message, and whether the request succeeded.
    func getAllNotificationList(
        page: Int, perPage: Int, postCompleted: @escaping (NotificationDataListOutput?, String, Bool) -> Void
    ) {
        let inputParameters = NotificationDataListInput(
            appToken: ":app_token", productKey: ":product_key", subscriber: ":notification_subscriber",
            subscriberAppToken: ":muvi_app_token", searchKey: "", page: page, perPage: perPage, deviceType: "ios")
        let token = UserDefaults.standard.string(forKey: "jwtToken") ?? ""
        MuviAPISDK.controller.getAllNotificationListDataTask(inputParameters, token: token) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    if output.code == 200 {
                        postCompleted(output, "", true)
                        return
                    }
                    postCompleted(nil, output.message ?? "", false)
                    return
                case .failure(let error):
                    self.logAPIFailure(endpoint: "notification/get-push-notifications-list", error: error)
                    postCompleted(nil, error.localizedDescription, false)
                    break
                }
            }
        }
    }
    /// Updates the read status of one or all push notifications.
    ///
    /// - Parameters:
    ///   - pushnotificationuuid: Unique identifier of the push notification.
    ///   - status: Updated notification status.
    ///   - readall: Indicates whether all notifications should be updated.
    ///   - postCompleted: Returns a status message and whether the update succeeded.
    func getNotificationStatus(
        pushnotificationuuid: String, status: Int, readall: Bool, postCompleted: @escaping (String, Bool) -> Void
    ) {
        let inputParameters = NotificationStatusInput(
            pushNotificationUuid: pushnotificationuuid, status: status, readAll: readall)
        let token = UserDefaults.standard.string(forKey: "jwtToken") ?? ""
        MuviAPISDK.controller.getNotificationStatusDataTask(inputParameters, token: token) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    if output.code == 200 {
                        postCompleted(
                            output.message
                            ?? LanguageTranslation.shared.getLangString(
                                key: LanguageKey.STATUS_UPDATED_SUCCESSFULLY), true)
                        return
                    }
                    postCompleted(
                        output.message
                        ?? LanguageTranslation.shared.getLangString(
                            key: LanguageKey.UNABLE_TO_UPDATE_NOTIFICATION_STATUS), false)
                    return
                case .failure(let error):
                    self.logAPIFailure(endpoint: "notification/notification-status", error: error)
                    if error.errorCode == 204 {
                        postCompleted(LanguageTranslation.shared.getLangString(key: LanguageKey.NO_DATA_FOUND), false)
                        break
                    }
                    postCompleted(error.localizedDescription, false)
                    break
                }
            }
        }
    }
    /// Fetches the unread notification count.
    ///
    /// - Parameter postCompleted: Returns unread notification details on success or an error on failure.
    func getUnreadNotification(
        postCompleted: @escaping (UnreadNotificationOutputResponse?, MSError?) -> Void
    ) {
        let noofUnreadNotification = UnreadNotificationCountInput.init()
        
        MuviAPISDK.controller.getUnreadNotificationDataTask(noofUnreadNotification, token: jwtToken) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "notification")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "notification", error: error)
                postCompleted(nil, error)
            }
        }
    }
}

// MARK: - Profiles

extension ApiGateway {
    
    /// Fetches profiles associated with the current user.
    ///
    /// - Parameter postCompleted: Returns profiles on success or an error on failure.
    func getProfileList(postCompleted: @escaping (ProfileListOutput?, MSError?) -> Void) {
        let profileListInput = ProfileListInput()
        MuviAPISDK.controller.getProfileListTask(profileListInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Adds a profile with the selected avatar and maturity settings.
    ///
    /// - Parameters:
    ///   - profileName: Display name of the new profile.
    ///   - avatarUuid: Unique identifier of the selected avatar.
    ///   - enduserMaturityRatingUuid: Unique identifier of the selected maturity rating.
    ///   - enduserMaturityRatingMinAge: Minimum age associated with the selected rating.
    ///   - postCompleted: Returns the created profile on success or an error on failure.
    func addProfile(
        profileName: String, avatarUuid: String, enduserMaturityRatingUuid: String, enduserMaturityRatingMinAge: String,
        postCompleted: @escaping (AddProfileOutput?, MSError?) -> Void
    ) {
        let addProfileInput = AddProfileInput(
            profileName: profileName, avatarUuid: avatarUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid,
            enduserMaturityRatingMinAge: enduserMaturityRatingMinAge)
        MuviAPISDK.controller.addProfileDataTask(addProfileInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/profile/add", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Updates a profile's name, avatar, and maturity settings.
    ///
    /// - Parameters:
    ///   - profileName: Updated display name of the profile.
    ///   - avatarUuid: Unique identifier of the selected avatar.
    ///   - enduserMaturityRatingUuid: Unique identifier of the selected maturity rating.
    ///   - enduserProfileUuid: Unique identifier of the profile to update.
    ///   - enduserMaturityRatingMinAge: Minimum age associated with the selected rating.
    ///   - postCompleted: Returns the updated profile on success or an error on failure.
    func updateProfile(
        profileName: String, avatarUuid: String, enduserMaturityRatingUuid: String, enduserProfileUuid: String,
        enduserMaturityRatingMinAge: Int, postCompleted: @escaping (UpdateProfileOutput?, MSError?) -> Void
    ) {
        let updateProfileInput = UpdateMultiProfileInput(
            profileName: profileName, avatarUuid: avatarUuid, enduserProfileUuid: enduserProfileUuid,
            enduserMaturityRatingUuid: enduserMaturityRatingUuid,
            enduserMaturityRatingMinAge: enduserMaturityRatingMinAge)
        MuviAPISDK.controller.updateMultiProfileDataTask(updateProfileInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/profile/update", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Deletes the specified end-user profile.
    ///
    /// - Parameters:
    ///   - enduserProfileUuid: Unique identifier of the profile to delete.
    ///   - postCompleted: Returns deletion details on success or an error on failure.
    func deleteProfile(enduserProfileUuid: String, postCompleted: @escaping (DeleteProfileOutput?, MSError?) -> Void) {
        let deleteProfileInput = DeleteProfileInput(enduserProfileUuid: enduserProfileUuid)
        MuviAPISDK.controller.deleteProfileDataTask(deleteProfileInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/profile/delete", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches available avatar profile images for the user.
    ///
    /// - Parameter postCompleted: Completion handler that returns the profile image
    ///   data on success or an error if the request fails.
    func getProfileImage(postCompleted: @escaping (ProfileImageOutputData?, MSError?) -> Void) {
        MuviAPISDK.controller.getProfileImageTask(
            token: jwtToken,
            postCompleted: { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success((let output, _)): postCompleted(output, nil)
                    case .failure(let error):
                        self.logAPIFailure(endpoint: "user/profile/get-profile-image", error: error)
                        postCompleted(nil, error)
                    }
                }
            })
    }
    /// Fetches and stores session tokens for the selected profile.
    ///
    /// - Parameters:
    ///   - enduserProfileUuid: Unique identifier of the selected profile.
    ///   - enduserMaturityRatingUuid: Unique identifier of the profile's maturity rating.
    ///   - enduserMaturityRatingMinAge: Minimum age associated with the maturity rating.
    ///   - postCompleted: Returns profile token details on success or an error on failure.
    func getProfileTokenDetail(
        enduserProfileUuid: String, enduserMaturityRatingUuid: String, enduserMaturityRatingMinAge: Int,
        postCompleted: @escaping (GetProfileTokenDetailOutput?, MSError?) -> Void
    ) {
        let profileTokenDetailInput = ProfileTokenDetailInput(
            enduserProfileUuid: enduserProfileUuid, enduserMaturityRatingUuid: enduserMaturityRatingUuid,
            enduserMaturityRatingMinAge: enduserMaturityRatingMinAge)
        MuviAPISDK.controller.getProfileTokenDetailTask(profileTokenDetailInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    UserDefaults.standard.set(output.data?.accessToken, forKey: "jwtToken")
                    UserDefaults.standard.set(output.data?.refreshToken, forKey: "refreshToken")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/profile/get-profile-token-detail", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches available content maturity levels.
    ///
    /// - Parameter postCompleted: Returns maturity levels on success or an error on failure.
    func getContentMaturityList(postCompleted: @escaping (ContentMaturityListOutput?, MSError?) -> Void) {
        let input = ContentMaturityListInput(languageCode: languageCode)
        MuviAPISDK.controller.getContentMaturityDataTask(input, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Verifies a TV sign-in code for the current account.
    ///
    /// - Parameters:
    ///   - tvCode: Sign-in code displayed on the TV.
    ///   - postCompleted: Returns verification details on success or an error on failure.
    func verifySignInCode(tvCode: String, postCompleted: @escaping (VerifySigninCodeOutput?, MSError?) -> Void) {
        let input = VerifySignInCodeInput(signinCode: tvCode)
        MuviAPISDK.controller.verifySignInCode(input, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "user/code-based-login/verify-sign-in-code", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
}

// MARK: - Playlists

extension ApiGateway {
    
    /// Fetches the current user's playlists and their paginated content.
    ///
    /// - Parameters:
    ///   - accountType: Account type used to filter playlists.
    ///   - playlistContentPerPage: Maximum number of playlist items to return per page.
    ///   - playlistContentPage: Playlist-content page number to fetch.
    ///   - perPage: Maximum number of playlists to return per page.
    ///   - page: Playlist page number to fetch.
    ///   - contentAssetType: Asset type used to filter playlist content.
    ///   - postCompleted: Returns playlists on success or an error on failure.
    func getPlaylistLists(
        accountType: Int, playlistContentPerPage: Int, playlistContentPage: Int, perPage: Int, page: Int,
        contentAssetType: String, postCompleted: @escaping (UserPlaylistListsOutputResponse?, MSError?) -> Void
    ) {
        let playlistInput = UserPlaylistListsInput(
            page: page, perPage: perPage, playlistContentPage: playlistContentPage,
            playlistContentPerPage: playlistContentPerPage, outputString: DataModel.PlaylistListsData, userUuid: ":me",
            userType: ":user_type", accountType: accountType, contentAssetType: contentAssetType,
            languageCode: languageCode)
        MuviAPISDK.controller.getPlaylistListsDataTask(input: playlistInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Creates a user playlist and optionally maps initial content items.
    ///
    /// - Parameters:
    ///   - playlistName: Name of the playlist.
    ///   - playlistType: Type of playlist to create.
    ///   - accountType: Account type associated with the playlist.
    ///   - playlistItems: Content identifiers initially added to the playlist.
    ///   - postCompleted: Returns the created playlist on success or an error on failure.
    func createUserPlaylist(
        playlistName: String, playlistType: Int, accountType: String, playlistItems: [String],
        postCompleted: @escaping (CreatePlaylistsOutputResponse?, MSError?) -> Void
    ) {
        // Determine if playlist items exist
        let isPlaylistItems = !playlistItems.isEmpty
        let playlistCreateInput = CreatePlaylistListsInput(
            playlistName: playlistName, playlistType: playlistType, accountType: accountType,
            playlistItems: playlistItems, isPlaylistItems: isPlaylistItems,
            languageCode: languageCode)
        MuviAPISDK.controller.createPlaylistListDataTask(
            input: playlistCreateInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "playlist/add", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Deletes the specified end-user playlist.
    ///
    /// - Parameters:
    ///   - playlistUuid: Unique identifier of the playlist to delete.
    ///   - postCompleted: Returns deletion details on success or an error on failure.
    func deleteEndUserPlaylist(
        playlistUuid: String, postCompleted: @escaping (DeleteUserPlaylistOutputResponse?, MSError?) -> Void
    ) {
        let deletePlaylistInput = DeleteUserPlaylistInput(
            playlist_uuid: playlistUuid, languageCode: languageCode)
        MuviAPISDK.controller.deletePlaylistListDataTask(
            input: deletePlaylistInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "playlist/delete", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Updates the specified end-user playlist.
    ///
    /// - Parameters:
    ///   - playlistUuid: Unique identifier of the playlist to update.
    ///   - playlistName: Updated playlist name.
    ///   - playlistType: Updated playlist type.
    ///   - accountType: Account type associated with the playlist.
    ///   - postCompleted: Returns the updated playlist on success or an error on failure.
    func editEndUserPlaylist(
        playlistUuid: String, playlistName: String, playlistType: Int, accountType: String,
        postCompleted: @escaping (EditUserPlaylistOutputResponse?, MSError?) -> Void
    ) {
        let editPlaylistInput = EditUserPlaylistInput(
            playlist_uuid: playlistUuid, playlistName: playlistName, playlistType: playlistType,
            accountType: accountType, languageCode: languageCode)
        MuviAPISDK.controller.updatePlaylistListDataTask(input: editPlaylistInput, token: jwtToken)
        { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "playlist/edit", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Maps specified content to a playlist.
    ///
    /// - Parameters:
    ///   - playlistUuid: Unique identifier of the destination playlist.
    ///   - contentUuid: Unique identifier of the content to map.
    ///   - postCompleted: Returns mapping details on success or an error on failure.
    func mappedPlaylistContent(
        playlistUuid: String, contentUuid: String,
        postCompleted: @escaping (MappedPlaylistContentOutputResponse?, MSError?) -> Void
    ) {
        let mappedPlaylistInput = MappedPlaylistContentInput(
            playlist_content_uuid: contentUuid, playlist_parent_uuid: playlistUuid,
            languageCode: languageCode)
        MuviAPISDK.controller.mappedContentToPlaylistListDataTask(
            input: mappedPlaylistInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "playlist/mapped", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Fetches contents for the specified admin-generated playlist.
    ///
    /// - Parameters:
    ///   - playListUuid: Unique identifier of the playlist.
    ///   - page: Page number to fetch.
    ///   - perPage: Number of contents per page.
    ///   - accountType: Account type used to fetch playlist contents.
    ///   - postCompleted: Returns playlist content details on success or an error on failure.
    func getPlayListContentsList(
        playListUuid: String, page: Int, perPage: Int, accountType: Int = 0,
        postCompleted: @escaping (PlayListContentOutputResponse?, MSError?) -> Void
    ) {
        let contentDetailsInput = AdminGeneratedPlayListContentInput(
            playListUuid: playListUuid, page: page, perPage: perPage,
            languageCode: languageCode, accountType: accountType
        )
        
        MuviAPISDK.controller.getPlayListContentsListDataTask(contentDetailsInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Removes specified content items from a playlist.
    ///
    /// - Parameters:
    ///   - playlistUuid: Unique identifier of the playlist.
    ///   - contentItems: Content identifiers to remove.
    ///   - postCompleted: Returns removal details on success or an error on failure.
    func removedPlaylistContent(
        playlistUuid: String, contentItems: [String],
        postCompleted: @escaping (RemovedPlaylistContentOutputResponse?, MSError?) -> Void
    ) {
        let removedPlaylistInput = RemovedPlaylistContentInput(
            playlist_uuid: playlistUuid, playlist_items: contentItems,
            languageCode: languageCode)
        MuviAPISDK.controller.removedContentToPlaylistListDataTask(
            input: removedPlaylistInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "playlist/remove", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Maps specified content to multiple playlists.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the content to map.
    ///   - playlistUuid: Playlist identifiers supplied to the mapping request.
    ///   - postCompleted: Returns mapping details on success or an error on failure.
    func mappedMultiplePlaylistsContent(
        contentUuid: String, playlistUuid: String,
        postCompleted: @escaping (MappedMultiplePlaylistOutputResponse?, MSError?) -> Void
    ) {
        let multiplePlaylistInput = MappedMultiplePlaylistInput(
            playlist_content_uuid: contentUuid, playlist_parent_uuid: playlistUuid,
            languageCode: languageCode)
        MuviAPISDK.controller.mappedContentToMultiplePlaylistsDataTask(
            input: multiplePlaylistInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "playlist/mapped", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
}

// MARK: - Notification Preferences

extension ApiGateway {
    
    /// Updates the notification preference for the specified profile and device.
    ///
    /// - Parameters:
    ///   - notificationPrefrence: Notification preference value to apply.
    ///   - deviceID: Unique identifier of the device.
    ///   - endUserUUid: Unique identifier of the end-user profile.
    ///   - postCompleted: Returns whether the update succeeded and any request error.
    func changeNotificationPrefrence(
        notificationPrefrence: Int, deviceID: String, endUserUUid: String,
        postCompleted: @escaping (Bool, MSError?) -> Void
    ) {
        let input = NotificationSettingsInput(
            enduserProfileUuid: endUserUUid, deviceId: deviceID, notificationPrefrence: notificationPrefrence)
        MuviAPISDK.controller.changeNotificationSettingDataTask(input, token: jwtToken) {
            (success, error) in
            DispatchQueue.main.async { if success { postCompleted(true, error) } else { postCompleted(false, error) } }
        }
    }
    /// Fetches the notification preference for the specified profile and device.
    ///
    /// - Parameters:
    ///   - notificationPrefrence: Notification preference value supplied to the request.
    ///   - deviceID: Unique identifier of the device.
    ///   - endUserUUid: Unique identifier of the end-user profile.
    ///   - postCompleted: Returns request status, the preference value, and any request error.
    func fetchNotificationPrefrence(
        notificationPrefrence: Int, deviceID: String, endUserUUid: String,
        postCompleted: @escaping (Bool, Int, MSError?) -> Void
    ) {
        let input = NotificationSettingsInput(
            enduserProfileUuid: endUserUUid, deviceId: deviceID, notificationPrefrence: notificationPrefrence)
        MuviAPISDK.controller.fetchNotificationSettingDataTask(input, token: jwtToken) {
            (success, prefrence, error) in
            DispatchQueue.main.async {
                if success { postCompleted(true, prefrence, nil) } else { postCompleted(false, prefrence, error) }
            }
        }
    }
}

// MARK: - Minis and Poll

extension ApiGateway {
    /// Saves the Minis content information.
    ///
    /// - Parameters:
    ///   - input: Input parameters containing the Minis content details.
    ///   - postCompleted: Returns the saved content response on success or an error on failure.
    func saveMiniContentInfo(
        input: SaveMiniContentInfoInput,
        postCompleted: @escaping (SaveMiniContentInfoOutput?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.saveMiniContentInfoDataTask(
            input,
            token: token
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content/save")
                    postCompleted(output, nil)
                    
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content/save", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Updates the existing Minis content information.
    ///
    /// - Parameters:
    ///   - input: Input parameters containing the updated Minis content details.
    ///   - postCompleted: Returns the updated content response on success or an error on failure.
    func updateMiniContentInfo(
        input: UpdateMiniInput,
        postCompleted: @escaping (UpdateMiniOutput?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.updateMiniContentInfoDataTask(
            input,
            token: token
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content/edit")
                    postCompleted(output, nil)
                    
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content/edit", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the Minis content list.
    ///
    /// - Parameters:
    ///   - input: Input parameters required to fetch the Minis content list.
    ///   - postCompleted: Returns the Minis content list on success or an error on failure.
    func getMinisContentList(
        input: MinisListInput,
        postCompleted: @escaping (MinisListOutput?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.getMinisContentListDataTask(
            input,
            token: token
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                    
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Deletes the specified Minis content.
    ///
    /// - Parameters:
    ///   - input: Input parameters containing the Minis content details to be deleted.
    ///   - postCompleted: Returns the deletion response on success or an error on failure.
    func deleteMiniContent(
        input: DeleteMiniInput,
        postCompleted: @escaping (DeleteMiniOutput?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.deleteMiniContentDataTask(
            input,
            token: token
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content/delete")
                    postCompleted(output, nil)
                    
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content/delete", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Fetches the Minis media queue.
    ///
    /// - Parameters:
    ///   - input: Input parameters required to fetch the Minis media queue.
    ///   - postCompleted: Returns the Minis media queue response on success or an error on failure.
    func getMiniQueue(
        input: MiniQueueInput,
        postCompleted: @escaping (MiniQueueOutput?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.getMiniQueueDataTask(input, token: token) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
    /// Updates the like or unlike status for Minis content.
    ///
    /// - Parameters:
    ///   - input: Input parameters containing the Minis like details.
    ///   - postCompleted: Returns the response on success or an error on failure.
    func likeMinis(
        input: LikeMinisInput,
        postCompleted: @escaping (LikeMinisOutputResponse?, MSError?) -> Void
    ) {
        let token = jwtToken
        
        MuviAPISDK.controller.likeMinisDataTask(input, token: token) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "content/likes/save")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "content/likes/save", error: error)
                postCompleted(nil, error)
            }
        }
    }
    /// Fetches polls associated with the specified content and categories.
    ///
    /// - Parameters:
    ///   - content: Content identifier used to find polls.
    ///   - category: Category identifiers used to find polls.
    ///   - postCompleted: Returns polls on success or an error on failure.
    func getPollsDataForContent(
        content: String, category: [String], postCompleted: @escaping (GetPollsOutputResponse?, MSError?) -> Void
    ) {
        let getPollsInput = GetPollsInput(content: content, category: category)
        MuviAPISDK.controller.getPollsDetailsForContentDataTask(
            input: getPollsInput, token: jwtToken
        ) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "elearning/get-poll", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
    /// Submits a selected option for a content poll.
    ///
    /// - Parameters:
    ///   - poll_uuid: Unique identifier of the poll.
    ///   - option_uuid: Unique identifier of the selected option.
    ///   - contentUUID: Optional unique identifier of the related content.
    ///   - categories: Optional category identifiers related to the poll.
    ///   - postCompleted: Returns poll-submission details on success or an error on failure.
    func submitPollsDataForContent(
        poll_uuid: String, option_uuid: String, contentUUID: String = "", categories: [String] = [],
        postCompleted: @escaping (SubmitPollsResponseOutputResponse?, MSError?) -> Void
    ) {
        let submitPollsInput = SubmitPollsResponseInput(
            poll_uuid: poll_uuid, option_uuid: option_uuid, content_uuid: contentUUID, categories: categories)
        MuviAPISDK.controller.submitPollsResponsetDataTask(input: submitPollsInput, token: jwtToken)
        { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "elearning/submit-poll-response", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
}

// MARK: - Playback

extension ApiGateway {
    
    /// Saves the user's preferred subtitle language for video playback.
    ///
    /// - Parameters:
    ///   - languageCode: Language code of the selected subtitle.
    ///   - postCompleted: Completion handler called after the subtitle preference
    ///     request is completed.
    func saveSubtitlePreference(
        languageCode: String,
        postCompleted: @escaping () -> Void = {}
    ) {
        let input = SaveSubtitlePreferenceInput(
            languageCode: languageCode
        )
        
        MuviAPISDK.controller.saveSubtitlePreference(input) {
            self.logAPISuccess(endpoint: "subtitle/remember")
            postCompleted()
        }
    }
    /// Fetches the saved playback position for content or playlist playback.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the child content.
    ///   - contentParentUUID: Unique identifier of the parent content.
    ///   - isParent: Value indicating whether the request is for parent content.
    ///   - isPlaylist: Value indicating whether playback belongs to a playlist.
    ///   - isEndUserPlaylist: Indicates whether the playlist belongs to an end user.
    ///   - postCompleted: Returns resume details on success or an error on failure.
    func getResumeStatus(
        _ contentUuid: String, _ contentParentUUID: String, _ isParent: Int, _ isPlaylist: Int,
        _ isEndUserPlaylist: Bool, postCompleted: @escaping (ResumeStatusOutputModel?, MSError?) -> Void
    ) {
        let resumeStatusInput = ResumeStatusInputModel(
            contentParentUUID: contentParentUUID, contentChildUUID: contentUuid, isParent: isParent,
            isPlayList: isPlaylist, isEndUserPlaylist: isEndUserPlaylist)
        MuviAPISDK.controller.getResumeStatusDataTask(resumeStatusInput, token: jwtToken) {
            (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)): postCompleted(output, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "player/content-resume-status", error: error)
                    postCompleted(nil, error)
                    break
                }
            }
        }
    }
}

// MARK: - Deep Linking

extension ApiGateway {
    /// Fetches child content used to resolve a parent-content deep link.
    ///
    /// - Parameters:
    ///   - parentUuid: Unique identifier of the parent content.
    ///   - page: Page number to fetch.
    ///   - perPage: Maximum number of child items to return per page.
    ///   - postCompleted: Returns child content, the current page, and any request error.
    func getAllChildForDeeplink(
        parentUuid: String, page: Int, perPage: Int = 50,
        postCompleted: @escaping (ChildListOutputResponse?, Int, MSError?) -> Void
    ) {
        let allChildInput = AllchildInputForDeeplink(
            parentUuid: parentUuid, page: page, perPage: perPage,
            languageCode: languageCode, outputString: DataModel.childListForDeeplink)
        MuviAPISDK.controller.getAllChildForDeeplink(allChildInput, token: jwtToken) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response, let currentPage)):
                    if currentPage == 1 {
                        CacheData.saveCacheData(
                            with: CacheOperation.cacheAPIName.childList.value + parentUuid, cacheJson: response)
                    }
                    postCompleted(output, currentPage, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, allChildInput.page, error)
                    break
                }
            }
        }
    }
    /// Generates a shortened URL for deep linking.
    ///
    /// - Parameters:
    ///   - targetDomain: Target domain for the deep link.
    ///   - longUrl: Original URL to be shortened.
    ///   - poster: Poster URL associated with the content.
    ///   - siteUrl: Site URL associated with the content.
    ///   - description: Description of the shared content.
    ///   - title: Title of the shared content.
    ///   - postCompleted: Returns the shortened URL on success or an error on failure.
    func getShortenURLForDeeplink(
        targetDomain: String, longUrl: String, poster: String, siteUrl: String, description: String, title: String,
        postCompleted: @escaping (String?, MSError?) -> Void
    ) {
        let shortenURLInput = ShortenURLInputForDeepLink(
            targetDomain: targetDomain, longUrl: longUrl, poster: poster,
            siteUrl: siteUrl, description: description, title: title
        )
        
        MuviAPISDK.controller.getShortenURLForDeeplink(shortenURLInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, _)):
                    postCompleted(output.data?.shortUrl ?? "", nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "util/generate-shorten-url", error: error)
                    postCompleted(nil, error)
                }
            }
        }
    }
}

// MARK: - Promotions and Reminders

extension ApiGateway {
    
    /// Fetches referral history for the current user.
    ///
    /// - Parameter postCompleted: Returns referral history on success or an error on failure.
    func getReferralHistory(postCompleted: @escaping (ReferralHistoryOutputResponse?, MSError?) -> Void) {
        MuviAPISDK.controller.getReferralHistoryDataTask(token: jwtToken) { result in
            switch result {
            case .success((let output, _)): postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "get-referral-users", error: error)
                postCompleted(nil, error)
                break
            }
        }
    }
    /// Creates a reminder for the specified user and content.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the content.
    ///   - userUuid: Unique identifier of the user.
    ///   - postCompleted: Returns reminder details on success or an error on failure.
    func remindMe(contentUuid: String, userUuid: String, postCompleted: @escaping (RemindMeOutput?, MSError?) -> Void) {
        let remindMeInput = RemindMeInput(contentUuid: contentUuid, userUuid: userUuid)
        MuviAPISDK.controller.remindMeDataTask(remindMeInput, token: jwtToken) { result in
            switch result {
            case .success((let output, _)): postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "v2/meeting/remind-me-request", error: error)
                postCompleted(nil, error)
                break
            }
        }
    }
}

// MARK: - EPG

extension ApiGateway {
    /// Fetches EPG templates matching the specified name and content type.
    ///
    /// - Parameters:
    ///   - templateName: Name used to filter EPG templates.
    ///   - contentType: Content type used to filter EPG templates.
    ///   - postCompleted: Returns EPG templates on success or an error on failure.
    func getEPGTemplateList(
        templateName: String, contentType: Int, postCompleted: @escaping (EPGTemplateListOutput?, MSError?) -> Void
    ) {
        let inputParameters = EPGTemplateListInput(
            templateName: templateName, contentType: contentType, languageCode: languageCode
        )
        MuviAPISDK.controller.getEPGTemplateListDataTask(
            inputParameters, token: UserDefaults.standard.string(forKey: "jwtToken") ?? ""
        ) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "content")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "content", error: error)
                postCompleted(nil, error)
                break
            }
        }
    }
    /// Fetches and caches channels belonging to an EPG template.
    ///
    /// - Parameters:
    ///   - templateUuid: Unique identifier of the EPG template.
    ///   - postCompleted: Returns EPG channels on success or an error on failure.
    func getEPGChannelList(templateUuid: String, postCompleted: @escaping (EPGChannelListOutput?, MSError?) -> Void) {
        let inputParameters = EPGChannelListInput(
            languageCode: languageCode, userUuid: ":me", userType: ":user_type",
            appToken: ":app_token", page: -100, contentAssetType: "7", onlyParent: true, sortBy: "atoz",
            filterKey: templateUuid, filterValue: "1")
        MuviAPISDK.controller.getEPGChannelListDataTask(
            inputParameters, token: UserDefaults.standard.string(forKey: "jwtToken") ?? ""
        ) { result in
            switch result {
            case .success((let output, let response)):
                self.logAPISuccess(endpoint: "content")
                let channelListCache = "\(CacheOperation.cacheAPIName.channelList.value + "/id=" + templateUuid)"
                CacheData.saveCacheData(with: channelListCache, cacheJson: response)
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "content", error: error)
                postCompleted(nil, error)
                break
            }
        }
    }
    /// Fetches EPG channel content list.
    ///
    /// - Parameters:
    ///   - categoryUuid: Unique identifier of the Live TV category.
    ///   - page: Page number to fetch.
    ///   - perPage: Number of channels per page.
    ///   - pageContent: Content page number.
    ///   - perPageContent: Number of content items per page.
    ///   - postCompleted: Returns EPG channel details, response data, or an error.
    func getEPGChannelContentList(
        categoryUuid: String, page: Int = 1, perPage: Int = 50, pageContent: Int = 1, perPageContent: Int = 50,
        postCompleted: @escaping (EPGChannelOutputResponse?, NSDictionary?, MSError?) -> Void
    ) {
        let epgChannelInput = EPGChannelInput(
            categoryUuid: categoryUuid, page: page, perPage: perPage,
            pageContent: pageContent, perPageContent: perPageContent,
            languageCode: languageCode
        )
        
        MuviAPISDK.controller.getEPGChannelContentListDatatask(epgChannelInput, token: jwtToken) { result in
            DispatchQueue.main.async {
                switch result {
                case .success((let output, let response)):
                    self.logAPISuccess(endpoint: "content")
                    postCompleted(output, response, nil)
                case .failure(let error):
                    self.logAPIFailure(endpoint: "content", error: error)
                    postCompleted(nil, nil, error)
                }
            }
        }
    }
}

// MARK: - Live Chat

extension ApiGateway {
    /// Fetches chat authentication details for a guest user.
    ///
    /// - Parameter postCompleted: Returns chat authentication details on success or an error on failure.
    func getChatAuthForGuest(
        postCompleted: @escaping (ChatAuthOutput?, MSError?) -> Void
    ) {
        let appToken = UDConstant.getStringFromDefaults(key: "app_token")
        
        MuviAPISDK.controller.getChatAuthDataTask(appToken: appToken) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "user/getChatAuthData")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "user/getChatAuthData", error: error)
                postCompleted(nil, error)
            }
        }
    }
    
    /// Fetches chat room information for the specified content.
    ///
    /// - Parameters:
    ///   - contentUuid: Unique identifier of the content.
    ///   - postCompleted: Returns chat room information on success or an error on failure.
    func getChatRoomInfo(
        contentUuid: String,
        postCompleted: @escaping (ChatRoomInfoOutput?, MSError?) -> Void
    ) {
        MuviAPISDK.controller.getChatRoomInfoTask(contentUUID: contentUuid) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "user/getChatRoomInfo")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "user/getChatRoomInfo", error: error)
                postCompleted(nil, error)
            }
        }
    }
    
    /// Fetches all chat messages for the current chat room.
    ///
    /// - Parameter postCompleted: Returns chat information on success or an error on failure.
    func getAllChat(
        postCompleted: @escaping (GetAllChatInfoOutput?, MSError?) -> Void
    ) {
        let authToken = UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN)
        let roomKey = UDConstant.getStringFromDefaults(key: UDKey.CHAT_ROOM_KEY)
        
        MuviAPISDK.controller.getAllChatInfoTask(
            authKey: authToken,
            roomKey: roomKey,
            serverInfo: Utility.shared.isStaging ? "staging" : "production"
        ) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "user/getAllChatInfo")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "user/getAllChatInfo", error: error)
                postCompleted(nil, error)
            }
        }
    }
    
    /// Fetches the pinned message configuration for the current chat room.
    ///
    /// - Parameter postCompleted: Returns pinned message information on success or an error on failure.
    func getEnablePinMessage(
        postCompleted: @escaping (PinnedMessageResponse?, MSError?) -> Void
    ) {
        let authToken = UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN)
        let roomKey = UDConstant.getStringFromDefaults(key: UDKey.CHAT_ROOM_KEY)
        
        MuviAPISDK.controller.getEnablePinMessageTask(authKey: authToken, roomKey: roomKey) { result in
            switch result {
            case .success((let output, _)):
                self.logAPISuccess(endpoint: "user/getEnablePinMessage")
                postCompleted(output, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "user/getEnablePinMessage", error: error)
                postCompleted(nil, error)
            }
        }
    }
    
    /// Checks whether clickable URLs are enabled in live chat.
    ///
    /// - Parameter postCompleted: Returns the clickable URL status on success or an error on failure.
    func getEnableClickableURL(
        postCompleted: @escaping (Bool, Error?) -> Void
    ) {
        let authToken = UDConstant.getStringFromDefaults(key: UDKey.CHAT_AUTH_TOKEN)
        
        MuviAPISDK.controller.getEnableClickableURLsFrontend(
            authKey: authToken,
            serverInfo: Utility.shared.isStaging ? "staging" : "production"
        ) { result in
            switch result {
            case .success(let isEnabled):
                self.logAPISuccess(endpoint: "user/getEnableClickableURLsFrontend")
                postCompleted(isEnabled, nil)
            case .failure(let error):
                self.logAPIFailure(endpoint: "user/getEnableClickableURLsFrontend", error: error)
                postCompleted(false, error)
            }
        }
    }
}

// MARK: - Stored Context Helpers

extension ApiGateway {
    
    /// Sets the base URL used for API requests.
    ///
    /// - Parameter url: Base URL to be configured for the API.
    func setBaseURL(url: String) {
        MuviAPISDK.controller.setBaseURL(url: url)
    }
    /// Returns the stored access token.
    ///
    /// - Returns: Stored access token, or an empty string when unavailable.
    func getAccessTokenFromDefaults() -> String { return UserDefaults.standard.string(forKey: "jwtToken") ?? "" }
    /// Returns the stored user UUID.
    ///
    /// - Returns: Stored user uuid, or an empty string when unavailable.
    func getUserUuidFromDefaults() -> String { return UserDefaults.standard.string(forKey: "id") ?? "" }
    /// Returns the stored support email address.
    ///
    /// - Returns: Stored support email address, or an empty string when unavailable.
    func getStoreEmailFromDefaults() -> String { return UserDefaults.standard.string(forKey: "store_email") ?? "" }
    /// Returns the application-scoped device identifier from secure storage.
    ///
    /// - Returns: Stored device identifier, or an empty string when unavailable.
    func getUniqueDeviceIdentifierAsString() -> String {
        let appName: String = Bundle.main.infoDictionary?[(kCFBundleNameKey as String?)!] as? String ?? ""
        var strApplicationUUID = ""
        if let c = SAMKeychain.password(forService: appName, account: "incoding") { strApplicationUUID = c }
        return strApplicationUUID
    }
    /// Sets the current application version in the API SDK.
    func setAppVersion() {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            MuviAPISDK.controller.setAppVersion(version: version)
        }
    }
    /// Sets the current application name in the API SDK.
    func setAppName() {
        let appBundleName = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Unknown"
        MuviAPISDK.controller.setAppName(appname: appBundleName)
    }
    /// Sets a device UUID in the API SDK.
    func setDeviceUuid() {
        let uuid = UUID()
        MuviAPISDK.controller.setDeviceUuid(deviceuuid: uuid.uuidString)
    }
    /// Returns the stored country name.
    ///
    /// - Returns: Stored country name, or `India` when unavailable.
    func getCountryName() -> String {
        if let countryName = UserDefaults.standard.string(forKey: "country_name"),
           !countryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        {
            return countryName
        }
        return "India"
    }
    /// Returns the stored country code.
    ///
    /// - Returns: Stored country code, or `IN` when unavailable.
    func getCountryCode() -> String {
        if let countryCode = UserDefaults.standard.string(forKey: "country_code"),
           !countryCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        {
            return countryCode
        }
        return "IN"
    }
    /// Returns the stored public IP address.
    ///
    /// - Returns: Stored public IP address, or an empty string when unavailable.
    func getIPAddress() -> String {
        if let ip = UserDefaults.standard.string(forKey: "ip"),
           !ip.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        {
            return ip
        }
        return "0.0.0.0"
    }
}
