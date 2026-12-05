//
//  PollView.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 10/07/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit

class PollView: UIView {
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var separationView: UIView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var headingLabel: UILabel!
    
    @IBOutlet weak var actionBottomView: UIView!
    @IBOutlet weak var totalPollVotesCountLabel: UILabel!
    @IBOutlet weak var prevButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var bottomSheetHeightConstraints: NSLayoutConstraint!
    @IBOutlet weak var pollTableView: UITableView!
    
    //View Model
    let pollsViewModel = PollsViewModel.shared
    
    public var delegate: PollViewDelegate?
    
    var isFullScreen: Bool = false
    var selectedPollsQuestionIndex: Int = 0
    var currentPollQuestionName: String = ""
    var totalQuestions: Int = 0
    var attemptedQuestions: Int = 1
    var isOptionsShowing: Bool = false
    
    
    //MARK: - Init Coder
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.commonInit()
    }
    
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PollView", owner: self, options: nil)
        addSubview(mainView)
        mainView.frame = self.bounds
        mainView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        setUpUI()
        setUpTableView()
        updateButtonsVisibility()
        loadPollData()
        setupCallBack()
    }
    
    private func setUpUI(){
        self.mainView.backgroundColor = UIColor.appbackgroundColor()
        self.mainView.addSubview(ProgressIndicator.shared.activityIndicator)
        self.updatePollViewText()
    }
    
    public func updatePollViewText(){
        self.innerView.backgroundColor = .appbackgroundColor()
        self.headerView.backgroundColor = .appbackgroundColor()
        self.separationView.backgroundColor = .descriptionTextColor()
        self.closeButton.tintColor = .textColor()
        
        self.headingLabel.setLabelDefaultProperty(text: LanguageTranslation.shared.getLangString(key: LanguageKey.POLLS), font: .lblBold().withSize(16), textColor: .textColor(), textAlignment: .left)
        
        //Action Buttons
        self.actionBottomView.backgroundColor = .appbackgroundColor()
        self.prevButton.tintColor = .textColor()
        self.prevButton.backgroundColor = .placeHolderColor()
        self.prevButton.layer.cornerRadius = self.prevButton.frame.height / 2
        
        self.nextButton.tintColor = .textColor()
        self.nextButton.backgroundColor = .placeHolderColor()
        self.nextButton.layer.cornerRadius = self.prevButton.frame.height / 2
    
        self.totalPollVotesCountLabel.setLabelDefaultProperty(text: "", font: .lblBold().withSize(14),textColor: .textColor(), textAlignment: .left)
        self.totalPollVotesCountLabel.isHidden = true
    }
    
    private func setUpTableView(){
        self.pollTableView.backgroundColor = .clear
        self.pollTableView.delegate = self
        self.pollTableView.dataSource = self
        self.pollTableView.separatorStyle = .none
        self.pollTableView.rowHeight = UITableView.automaticDimension
        self.pollTableView.estimatedRowHeight = 60
        
        if #available(iOS 15.0, *) {
            self.pollTableView.sectionHeaderTopPadding = 0
         }
        self.pollTableView.showsVerticalScrollIndicator = false
        self.pollTableView.showsHorizontalScrollIndicator = false
        
        //Question Cell
        PollStoryboard.registerTableViewCell(.PollsQuestionDetailsTableViewCell, in: self.pollTableView)
        
        //Options Cell
        PollStoryboard.registerTableViewCell(.PollsQuestionOptionsTableViewCell, in: self.pollTableView)
      
    }
    
    func loadPollData() {
        if self.pollsViewModel.newPollData.count > 0 {
            self.totalQuestions = pollsViewModel.newPollData.count
            self.currentPollQuestionName = pollsViewModel.newPollData[self.selectedPollsQuestionIndex].questionName ?? ""
        }
        self.updateButtonsVisibility()
        self.pollTableView.reloadData()
    }
    
    func updateConstraintsBottomSheet(isFullScreen: Bool){
        if isFullScreen {
            self.bottomSheetHeightConstraints.constant = 60
        } else {
            self.bottomSheetHeightConstraints.constant = 80
        }
    }
    
    @IBAction func closeButtonAction(_ sender: UIButton) {
        
        // Remove items where isResultUpdated is true
        self.pollsViewModel.newPollData.removeAll { $0.isResultUpdated == true }
        
        if self.pollsViewModel.newPollData.count > 0 {
            self.delegate?.closePollView(isAllPollSubmitted: false)
        } else {
            self.delegate?.closePollView(isAllPollSubmitted: true)
        }
    }
    
    
    @IBAction func nextButtonAction(_ sender: Any) {
        if self.selectedPollsQuestionIndex < self.totalQuestions - 1 {
            self.selectedPollsQuestionIndex += 1
            self.attemptedQuestions += 1
            self.updatePollQuestion()
        }
    }
    
    
    @IBAction func previousButtonAction(_ sender: Any) {
        if self.selectedPollsQuestionIndex > 0 {
            self.selectedPollsQuestionIndex -= 1
            self.attemptedQuestions -= 1
            self.updatePollQuestion()
        }
    }
    
    private func updatePollQuestion() {
        guard pollsViewModel.newPollData.indices.contains(selectedPollsQuestionIndex) else {
            return
        }
        self.currentPollQuestionName = pollsViewModel.newPollData[selectedPollsQuestionIndex].questionName ?? ""
        self.pollTableView.reloadData()
        updateButtonsVisibility()
    }
    
    private func updateButtonsVisibility() {
        self.prevButton.isHidden = selectedPollsQuestionIndex == 0
        self.nextButton.isHidden = selectedPollsQuestionIndex == totalQuestions - 1
    }
    
    private func setupCallBack(){
        self.pollsViewModel.showProgressIndicator = { success in
            if success {
                ProgressIndicator.shared.show()
            } else {
                ProgressIndicator.shared.hide()
            }
        }
        
        self.pollsViewModel.makeToast = { message in
            UIApplication.shared.keyWindow?.makeToast(message: message, backgroundColor: nil, messageColor: UIColor.toast_message_Color())
        }
    }
}

extension PollView: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        } else {
            guard self.selectedPollsQuestionIndex < self.pollsViewModel.newPollData.count else {
                print("Selected poll question index out of bounds")
                return 0
            }
            
            let optionsArray = self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].options
            return optionsArray?.count ?? 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        if indexPath.section == 0 {
            return self.configPollsQuestionsDetailsCell(tableView, cellForRowAt: indexPath)
        } else {
            return self.configPollsQuestionsOptionsCell(tableView, cellForRowAt: indexPath)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return UITableView.automaticDimension
        } else {
            return max(UITableView.automaticDimension, 60)
        }
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    //MARK:  Config Create Audio Playlist Cell
    func configPollsQuestionsDetailsCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PollsQuestionDetailsTableViewCell {
        
        let cell = PollStoryboard.dequeueTableViewCell(in: tableView, identifier: .PollsQuestionDetailsTableViewCell, for: indexPath) as! PollsQuestionDetailsTableViewCell
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
        cell.contentMode = .left
        cell.questionTextLabel.text = self.currentPollQuestionName
        
        return cell
    }
    
    //MARK:  Config Create Audio Playlist Cell
    func configPollsQuestionsOptionsCell(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> PollsQuestionOptionsTableViewCell {
        let cell = PollStoryboard.dequeueTableViewCell(in: tableView, identifier: .PollsQuestionOptionsTableViewCell, for: indexPath) as! PollsQuestionOptionsTableViewCell
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
      
        if self.selectedPollsQuestionIndex < self.pollsViewModel.newPollData.count {
            if let optionsArray = self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].options {
                let optionData = optionsArray[indexPath.row]
                //Name
                cell.optionsNameLabel.text = optionData.optionName ?? ""
                
                //Total Counts
                if let totalVoteOptionsCounts = Int(optionData.voteCount ?? "0") {
                    let voteText = totalVoteOptionsCounts > 1 ? LanguageTranslation.shared.getLangString(key: LanguageKey.VOTES) : LanguageTranslation.shared.getLangString(key: LanguageKey.VOTE)
                    
                      let labelText = "\(totalVoteOptionsCounts) \(voteText)"
                    cell.optionVoteCountLabel.text = labelText
                } else {
                    cell.optionVoteCountLabel.text = ""
                }
        
                // Convert to Float
                let highestPercentage = optionsArray.compactMap { Float($0.percentage ?? "0") }.max() ?? 0
                let highestPercentageCount = optionsArray.filter { Float($0.percentage ?? "0") == highestPercentage }.count
                
                if let percentageFloat = Float(optionData.percentage ?? "0") {
                    let percentageInt = Int(percentageFloat.rounded())
                    let progress = percentageFloat / 100
                    
                    cell.optionPercentageLabel.text = "\(percentageInt)%"
                    cell.progressBar.setProgress(progress, animated: true)
                    cell.progressBar.timingFunction = .easeIn
                    
                    // Set default colors and fonts
                    cell.progressBar.barColor = .gray.withAlphaComponent(0.3)
                    cell.optionsNameLabel.font = UIFont.lblNormal().withSize(14)
                    cell.optionPercentageLabel.font = UIFont.lblNormal().withSize(14)
                    cell.optionVoteCountLabel.font = UIFont.lblNormal().withSize(12)
                    
                    // Set the color for the highest % or multiple highest %
                    if highestPercentageCount == 1 && percentageFloat == highestPercentage {
                        cell.progressBar.barColor = .buttonColor()
                        cell.optionsNameLabel.font = UIFont.lblBold().withSize(14)
                        cell.optionPercentageLabel.font = UIFont.lblBold().withSize(14)
                        cell.optionVoteCountLabel.font = UIFont.lblBold().withSize(12)
                    }
                }
                
                //Total Poll Votes
                if let totalPollVotes = Int(optionData.total ?? "0"){
                    //Total Counts
                    let voteText = totalPollVotes > 1 ? LanguageTranslation.shared.getLangString(key: LanguageKey.VOTES) : LanguageTranslation.shared.getLangString(key: LanguageKey.VOTE)
                    let labelText = "\(totalPollVotes) \(voteText)"
                    self.totalPollVotesCountLabel.text = labelText
                }
                
            } else {
                //Name
                cell.optionsNameLabel.text = ""
            }
            
            cell.optionStackView.isHidden = !self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].isResultUpdated
            cell.progressBar.isHidden = !self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].isResultUpdated
            
            self.totalPollVotesCountLabel.isHidden = !self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].isResultUpdated
        } else {
            cell.optionsNameLabel.text = ""
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section != 0 {
            if self.selectedPollsQuestionIndex < self.pollsViewModel.newPollData.count {
                
                if self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].isResultUpdated == true {
                    print("Poll Already Submitted")
                    return
                }
                
                //If it is already submitted.
                if self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].isAlreadySubmitted == true {
                    UIApplication.shared.keyWindow?.makeToast(message: "Response to poll has already been submitted.", backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return
                }
                
                if let optionsArray = self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].options {
                    let optionData = optionsArray[indexPath.row]
                    print("Tapped Option Name is \(optionData.optionName ?? "") and Option UUID is:: \(optionData.optionUuid ?? "")")
                    self.pollsViewModel.submitPollResponse(poll_uuid: self.pollsViewModel.newPollData[self.selectedPollsQuestionIndex].poll_uuid ?? "", option_uuid: optionData.optionUuid ?? "") { success in
                        if success {
                            self.pollTableView.reloadData()
                        }
                    }
                }
            }
        }
    }
}


protocol PollViewDelegate: AnyObject {
    func closePollView(isAllPollSubmitted: Bool)
}


extension UIView {
    func deactivateAllConstraints() {
        var constraintsToDeactivate: [NSLayoutConstraint] = []
        
        // Collect all constraints attached to this view
        for constraint in self.constraints {
            constraintsToDeactivate.append(constraint)
        }
        
        // Also collect constraints that reference this view from its superview
        if let superview = self.superview {
            for constraint in superview.constraints {
                if constraint.firstItem as? UIView == self || constraint.secondItem as? UIView == self {
                    constraintsToDeactivate.append(constraint)
                }
            }
        }
        
        // Deactivate all collected constraints
        NSLayoutConstraint.deactivate(constraintsToDeactivate)
    }
}
