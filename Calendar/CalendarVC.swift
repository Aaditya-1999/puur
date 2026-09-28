//
//  CalendarVC.swift
//  Puur
//
//  Created by Admin on 07/12/20.
//

import UIKit
import FSCalendar
import EventKit
import EventKitUI
import SwiftyJSON

protocol RefreshTableViewProtocol: NSObject{
    func refreshTableView()
}

class CalendarVC: BaseVC {
    //MARK:- Varibles
    //=================
    private var currentPage = Date()
    var calendarArray:[EKCalendar]!
    var datearray : [Date] = []
    var eventId : [String : String] = [:]
    weak var delegate: RefreshTableViewProtocol?
    private lazy var today: Date = {
        return Date()
    }()
    
    fileprivate lazy var dateFormatter2: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        return formatter
    }()
    
    fileprivate lazy var dateFormatterForLabel: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    fileprivate lazy var dateFormatterForMonth: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM"
        return formatter
    }()
    
    var startDate : String?
    var endDate : String?
    var isGridSelected = true {
        didSet {
            gridBtn.setImage(isGridSelected ? #imageLiteral(resourceName: "icCalendarDaysView") : #imageLiteral(resourceName: "icSortUnselected"), for: .normal)
        }
    }
    var viewModel = CalendarInvitationVM()
    var puurType : PUURType = .upcoming
    var timer : Timer?
    var listArray : [PUURModel] = []
    var isNextPageAvailable = false
    var pageNum = 1
    var selectedDate = ""
    var gridButtonDate = Date()
    var isSelectedDate = true
    var nextMontAPiHit = false
    var isFromBooking:Bool=false
    var bookingDate = Date()
    var isDataEditDeleted=false
    var currentMonthSelectedDate = ""
    var selectedMonthYear = ""
    var monthYear = ""
    var dateClicked=false
    var isFrombookingPage=false
    var isForUpcomingPast=false
    var finalTime : Date = Date()

    private lazy var refereshControl: UIRefreshControl = {
        let refereshControl = UIRefreshControl()
        refereshControl.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        return refereshControl
    }()
    
    //MARK:- Outlets
    //================
    @IBOutlet weak var monthLabel: UILabel!
    @IBOutlet weak var calendarView: FSCalendar!
    @IBOutlet weak var calendarTableView: UITableView!
    @IBOutlet weak var upcomingPastView: UIView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var gridBtn: UIButton!
    @IBOutlet weak var listBtn: UIButton!
    @IBOutlet weak var upcomingBtn: UIButton!
    @IBOutlet weak var pastBtn: UIButton!
    @IBOutlet weak var upcomingSelectionView: UIView!
    @IBOutlet weak var pastSelectionView: UIView!
    @IBOutlet weak var prevBtn: UIButton!
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var puurBtn: UIButton!
    
    //MARK:- View Life Cycle Method
    //=============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setupCalendar()
        
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        SocketIOManager.shared.listenUnBlocked{ [weak self] oppentID,blockStatus in
            guard let self else {return}
            printDebug(oppentID)
            if blockStatus {
                DispatchQueue.main.async {
                    self.pullToRefresh()
                }
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = false
        if !AppUserDefaults.value(forKey: .lastSelectedDateincal).stringValue.isEmpty{
            selectedDate = AppUserDefaults.value(forKey: .lastSelectedDateincal).stringValue
        }
        setSlotBookPageData()
        gridViewShow()
        NotificationCenter.default.addObserver(self, selector: #selector(pullToRefresh), name: .calndarInvite, object: nil)

    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        isFrombookingPage = false
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    //MARK:- IBActions
    //=================
    @IBAction func backTapped(_ sender: UIButton) {
        self.moveCurrentPage(moveUp: false)
    }
    
    @IBAction func nextAction(_ sender: UIButton) {
        self.moveCurrentPage(moveUp: true)
    }
    
    func getData(pageNum : Int,loader: Bool = false){
        if isSelectedDate{
            viewModel.fetchInvitationListForSelectedDate(page: pageNum, selectedDate: self.selectedDate)
        }else{
            viewModel.fetchInvitationList(page: pageNum, requestFor: puurType.rawValue, month : self.currentPage.month, year : self.currentPage.year)
            viewModel.displayCalDots(month: self.currentPage.month, year: self.currentPage.year)
        }
    }
    
    func getDataForPAstUpcoming(pageNum : Int,loader: Bool = false){
        if isSelectedDate{
            viewModel.fetchInvitationListForSelectedDate(page: pageNum, selectedDate: self.selectedDate)
        }else{
            viewModel.fetchInvitationList(page: pageNum, requestFor: puurType.rawValue, month : self.currentPage.month, year : self.currentPage.year)
        }
    }
    func gotoAIProfie(){
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        if environment == .dev{
          vc.userId = "68676b5f75ec77079e945016" //DEV
        }else if environment == .staging{
            vc.userId = "6891d5c01220c0706e177dcf" //QA
        }else{
            vc.userId = "6883cad38683dd6d047a85bb" //Prod
        }
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .OnlySlots
        vc.viewModel.isAI = true
        vc.viewModel.showChangeDate = false
        vc.viewModel.date = self.finalTime
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func setSlotBookPageData(){
        if !AppUserDefaults.value(forKey: .bookDate).stringValue.isEmpty{
            isFromBooking = AppUserDefaults.value(forKey: .isbookScreen).boolValue
            let st = AppUserDefaults.value(forKey: .bookDate).stringValue
            bookingDate = st.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) ?? Date()
            if isFromBooking{
                printDebug("cameFrom BookPuur\(bookingDate)")
                showAndRefreshDataForDate(date: bookingDate)
                let now = bookingDate
                let nameOfMonth = dateFormatterForLabel.string(from: now)
                monthLabel.text = nameOfMonth
                let monthh = dateFormatterForMonth.string(from: now)
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    self.viewModel.displayCalDots(month: Int(monthh) ?? self.currentPage.month, year: self.currentPage.year)
                }
                AppUserDefaults.save(value: false, forKey: .isbookScreen)
                AppUserDefaults.save(value: "", forKey: .bookDate)
                DispatchQueue.delay(1) {[weak self] in
                    guard let self else {return}
                    self.selectedDate =  self.dateFormatter2.string(from: now)
                    let date  = self.selectedDate.toDateDst(dateFormat: DateFormat.yyyy_MM_dd.rawValue,isDayLight: false) ?? Date()
                    self.selectedDate = "\(date.currentTimeMillis())"
                    
                    self.isFrombookingPage = true
                }
            }
        }
    }
    
    @IBAction func gridBtnAction(_ sender: UIButton) {
        isForUpcomingPast = false
        gridViewShow()
    }
    
    @IBAction func listBtnAction(_ sender: UIButton) {
        isForUpcomingPast = true
        listArray.removeAll()
        calendarTableView.reloadData()
        self.setupColors()
        upcomingSelectionView.isHidden = false
        pastSelectionView.isHidden = true
        puurType = .upcoming
        let labelDate = dateFormatter.string(from: currentPage )
        let nextDate = dateFormatter.date(from: labelDate)
        if nextDate?.year ?? today.year > today.year{
            nextBtn.isEnabled = true
            prevBtn.isEnabled = true
        }else if nextDate?.year ?? today.year == today.year{
            if (nextDate?.month ?? today.month > today.month) {
                nextBtn.isEnabled = true
                prevBtn.isEnabled = true
            }else if (nextDate?.month ?? today.month == today.month){
                prevBtn.isEnabled = false
                nextBtn.isEnabled = true
            }else {
                self.calendarView.setCurrentPage(Date(), animated: true)
                prevBtn.isEnabled = false
                nextBtn.isEnabled = true
            }
        }else {
            self.calendarView.setCurrentPage(Date(), animated: true)
            prevBtn.isEnabled = false
            nextBtn.isEnabled = true
        }
        gridBtn.setImage(#imageLiteral(resourceName: "icSortUnselected"), for: .normal)
        listBtn.setImage(#imageLiteral(resourceName: "icList"), for: .normal)
        isSelectedDate = false
        pageNum = 1
        getData(pageNum: pageNum)
        upcomingPastView.isHidden = false
        containerView.isHidden = true
    }
    
    @IBAction func upcomingTapped(_ sender: UIButton) {
        isForUpcomingPast = true
        listArray.removeAll()
        calendarTableView.reloadData()
        puurType = .upcoming
        pastBtn.setTitleColor(AppColors.rgb35_31_32_opacity, for: .normal)
        pastBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        upcomingBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        upcomingBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        let labelDate = dateFormatter.string(from: currentPage )
        let nextDate = dateFormatter.date(from: labelDate)
        if nextDate?.year ?? today.year > today.year{
            nextBtn.isEnabled = true
            prevBtn.isEnabled = true
        }else if nextDate?.year ?? today.year == today.year{
            if (nextDate?.month ?? today.month > today.month) {
                nextBtn.isEnabled = true
                prevBtn.isEnabled = true
            }else if (nextDate?.month ?? today.month == today.month){
                prevBtn.isEnabled = false
                nextBtn.isEnabled = true
            }else {
                self.calendarView.setCurrentPage(Date(), animated: true)
                prevBtn.isEnabled = false
                nextBtn.isEnabled = true
            }
        }else {
            self.calendarView.setCurrentPage(Date(), animated: true)
            prevBtn.isEnabled = false
            nextBtn.isEnabled = true
        }
        pageNum = 1
        isSelectedDate = false
        getData(pageNum: pageNum)
        upcomingBtn.tintColor = AppColors.rgb35_31_32
        pastBtn.tintColor = AppColors.rgb35_31_32
        upcomingSelectionView.isHidden = false
        pastSelectionView.isHidden = true
        upcomingBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        pastBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    @IBAction func pastTapped(_ sender: UIButton) {
        isForUpcomingPast = true
        listArray.removeAll()
        calendarTableView.reloadData()
        puurType = .past
        upcomingBtn.setTitleColor(AppColors.rgb35_31_32_opacity, for: .normal)
        upcomingBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        pastBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        pastBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        let labelDate = dateFormatter.string(from: currentPage )
        let nextDate = dateFormatter.date(from: labelDate)
        if nextDate?.year ?? today.year < today.year{
            nextBtn.isEnabled = true
            prevBtn.isEnabled = true
        }else if nextDate?.year ?? today.year == today.year{
            if (nextDate?.month ?? today.month < today.month) {
                nextBtn.isEnabled = true
                prevBtn.isEnabled = true
            }else if (nextDate?.month ?? today.month == today.month){
                prevBtn.isEnabled = true
                nextBtn.isEnabled = false
            }else {
                self.calendarView.setCurrentPage(Date(), animated: true)
                prevBtn.isEnabled = true
                nextBtn.isEnabled = false
            }
        }else {
            self.calendarView.setCurrentPage(Date(), animated: true)
            prevBtn.isEnabled = true
            nextBtn.isEnabled = false
        }
        pageNum = 1
        isSelectedDate = false
        getData(pageNum: pageNum)
        pastBtn.tintColor = AppColors.rgb35_31_32
        upcomingBtn.tintColor = AppColors.rgb35_31_32
        pastSelectionView.isHidden = false
        upcomingSelectionView.isHidden = true
        pastBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        upcomingBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    @IBAction func puurBtnTapped(_ sender: UIButton) {
        if UserModel.main.is14DayTrialCompleted {
            if UserModel.main.isSubscription {
                if UserModel.main.isProfileSetting2Complete {
                    // book puur
                    let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                    vc.hidesBottomBarWhenPushed = true
                    navigationController?.pushViewController(vc, animated: true)
                    return
                } else {
                    // show profile setting
                    let vc = PuurPerDayVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                    vc.hidesBottomBarWhenPushed = true
                    navigationController?.pushViewController(vc, animated: true)
                }
            } else {
                let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
                //let subscriptionVC = SubscriptionVC.instantiate(fromAppStoryboard: .Subscription)
                subscriptionVC.currentScreen = .myProfile
                subscriptionVC.hidesBottomBarWhenPushed = true
                navigationController?.pushViewController(subscriptionVC, animated: true)
                return
            }
        } else {
            if UserModel.main.isFirstPuurScheduled {
                if UserModel.main.isProfileSetting2Complete {
                    // book puur
                    if !UserModel.main.isCommunityCompleted {
                        //if UserModel.main.remainToCompletePuurCounter > 0{
                        //                        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
                        //                        vc.viewModel = CongratulationViewModel(delegate: vc)
                        //                        vc.hidesBottomBarWhenPushed = true
                        //                        navigationController?.pushViewController(vc, animated: true)
                        
                        
//                        let vc = ChoosePersonaVC.instantiate(fromAppStoryboard: .PuurI)
//                        vc.hidesBottomBarWhenPushed = true
//                        vc.finalTime = finalTime
//                        self.navigationController?.pushViewController(vc, animated: true)

                        gotoAIProfie()
                        
                        
                    }else {
                        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                        vc.hidesBottomBarWhenPushed = true
                        navigationController?.pushViewController(vc, animated: true)
                    }
                    return
                } else {
                    // show profile setting
                    let vc = PuurPerDayVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                    vc.hidesBottomBarWhenPushed = true
                    navigationController?.pushViewController(vc, animated: true)
                }
            } else {
                if UserModel.main.isMasterClassCompleted {
                    // book PUUR
                    if !UserModel.main.isCommunityCompleted {
//                    if UserModel.main.remainToCompletePuurCounter > 0{
//                        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
//                        vc.viewModel = CongratulationViewModel(delegate: vc)
//                        vc.hidesBottomBarWhenPushed = true
//                        navigationController?.pushViewController(vc, animated: true)
//                        let vc = ChoosePersonaVC.instantiate(fromAppStoryboard: .PuurI)
//                        vc.hidesBottomBarWhenPushed = true
//                        vc.finalTime = finalTime
//                        self.navigationController?.pushViewController(vc, animated: true)
                        gotoAIProfie()

                    }else {
                        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                        vc.hidesBottomBarWhenPushed = true
                        navigationController?.pushViewController(vc, animated: true)
                    }
                    return
                } else {
                    // show masterclass
//                    let vc = MasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                    let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
            
        }
    }
}

//MARK:- FSCalendar Delegate and DataSource methods
//===================================================
extension CalendarVC : FSCalendarDataSource, FSCalendarDelegate{
    
    func calendar(_ calendar: FSCalendar, numberOfEventsFor date: Date) -> Int {
        if datearray.checkIfDateExist(date: date){
            return 1
        }
        return 0
    }
    
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        finalTime = date
        dateClicked = true
        listArray.removeAll()
        calendarTableView.reloadData()
        startDate = dateFormatter2.string(from: date)
        endDate = dateFormatter2.string(from: date)
        calendarView.appearance.todayColor = UIColor.clear
        calendarView.appearance.titleTodayColor = UIColor.systemBlue

        selectedDate = dateFormatter2.string(from: date)
        let datee = selectedDate.toDateDst(dateFormat: DateFormat.yyyy_MM_dd.rawValue,isDayLight: true) ?? Date()
        selectedDate = "\(datee.currentTimeMillis())"
        currentMonthSelectedDate = selectedDate
        gridButtonDate = date
        isSelectedDate = true
        pageNum = 1
        getData(pageNum: pageNum)
        AppUserDefaults.save(value: selectedDate, forKey: .lastSelectedDateincal)
    }
    
    func calendarCurrentPageDidChange(_ calendar: FSCalendar) {
        listArray.removeAll()
        calendarTableView.reloadData()
        let currentPageDate = calendar.currentPage
        self.currentPage = currentPageDate
        let labelValue = dateFormatterForLabel.string(from: currentPage )
        monthLabel.text = labelValue
        let date = gridButtonDate.toString(dateFormat: "dd")
        let monthYearFormat = DateFormatter()
        monthYearFormat.dateFormat = "yyyy-MM"
        monthYear = monthYearFormat.string(from: currentPage )
        let finalDate = monthYear + "-" + date
        selectedDate = finalDate
        let startdate = CommonFunctions.startOfMonth(self.currentPage)
        let endDate = CommonFunctions.endOfMonth(self.currentPage)
        self.fetchEvents(startDate: startdate, endDate: endDate)
     //   let timezone = TimeZone.current
        let slectDate = calendar.currentPage

        selectedDate = dateFormatter2.string(from: slectDate)
        let datee  = selectedDate.toDateDst(dateFormat: DateFormat.yyyy_MM_dd.rawValue,isDayLight: false) ?? Date()
        selectedDate = "\(datee.currentTimeMillis())"
        
        let timeStmpDate = Double(currentMonthSelectedDate.dropLast(3))?.getDateStringFromUTC() ?? ""
        let slctDate = timeStmpDate.toDateForCal(dateFormat: DateFormat.yyyyMMdd.rawValue) ?? Date()
        let selectedMontfmtr = DateFormatter()
        selectedMontfmtr.dateFormat = "yyyy-MM"
        selectedMonthYear = selectedMontfmtr
            .string(from: slctDate)
        
        if monthYear == selectedMonthYear{
            printDebug("==>>\(monthYear), \(selectedMonthYear)")
            selectedDate = currentMonthSelectedDate
            pageNum = 1
            getData(pageNum: pageNum)
            calendarView.reloadData()
        }else{
            printDebug("<<==>>\(monthYear), \(selectedMonthYear)")
            listArray.removeAll()
            printDebug("removed")
            calendarView.reloadData()
        }
        calendarView.reloadData()
    }
    
    func calendar(_ calendar: FSCalendar, imageFor date: Date) -> UIImage? {
        let dateString = self.dateFormatter2.string(from: date)
        let now = Date()
        let nowAraay = [dateFormatter2.string(from: now)]
        if nowAraay.contains(dateString) {
            var slectDate = Date()
            if isFrombookingPage{
                slectDate = bookingDate
            }else{
                slectDate = date
            }
            
            if !AppUserDefaults.value(forKey: .lastSelectedDateincal).stringValue.isEmpty{
                selectedDate = AppUserDefaults.value(forKey: .lastSelectedDateincal).stringValue
            }else{
                selectedDate = dateFormatter2.string(from: slectDate)
                let date  = selectedDate.toDateDst(dateFormat: DateFormat.yyyy_MM_dd.rawValue,isDayLight: false) ?? Date()
                selectedDate = "\(date.currentTimeMillis())"
            }
            
            //getData(pageNum: pageNum)
            calendar.appearance.imageOffset = CGPoint(x: 0, y: -8)
            return UIImage(named: "icOutline")
        }
        return nil
    }
    
    func calendar(_ calendar: FSCalendar, willDisplay cell: FSCalendarCell, for date: Date, at monthPosition: FSCalendarMonthPosition) {
        let eventScaleFactor: CGFloat = 1
        cell.eventIndicator.transform = CGAffineTransform(scaleX: eventScaleFactor, y: 1)
    }
}

//MARK:- Private Function
//=========================
extension CalendarVC {
    private func initialSetup() {
        viewModel.delegate = self
        let monthYearFormat = DateFormatter()
        puurType = .upcoming
        monthYearFormat.dateFormat = "yyyy-MM-dd"
        puurBtn.titleLabel?.font = AppFonts.SourceSansProBold.withSize(15)
        puurBtn.cornerRadius = puurBtn.height / 2
        setupTableView()
        setupColors()
        upcomingSelectionView.isHidden = false
        pastSelectionView.isHidden = true
        calendarPermission()
        NotificationCenter.default.addObserver(self, selector: #selector(pullToRefresh), name: NSNotification.Name(rawValue: "CalendarRefresh"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(pullToRefresh), name: .calndarInvite, object: nil)

    }
    
    @objc private func pullToRefresh() {
        getData(pageNum: 1)
        viewModel.displayCalDots(month: self.currentPage.month, year: self.currentPage.year)
        refereshControl.endRefreshing()
        getAllSlots()
    }
    
    private func setupCalendar() {
        calendarView.appearance.caseOptions = .weekdayUsesSingleUpperCase
        calendarView.appearance.headerMinimumDissolvedAlpha = 0
        calendarView.pagingEnabled = true
        calendarView.appearance.weekdayTextColor = UIColor.black
        calendarView.appearance.headerTitleFont = UIFont.systemFont(ofSize: 25)
        calendarView.appearance.titleFont = AppFonts.SourceSansProRegular.withSize(15)
        calendarView.appearance.titleDefaultColor = AppColors.rgb35_31_32_opacity_7
        calendarView.appearance.todayColor = .black
        calendarView.appearance.selectionColor = UIColor.black
        calendarView.appearance.eventSelectionColor = UIColor.black
        calendarView.placeholderType = .none
        let weekDayLabel = calendarView.calendarWeekdayView.weekdayLabels
        for weekDay in weekDayLabel {
            if weekDay.text == "S" {
                weekDay.textColor = UIColor.gray
            }
        }
        calendarView.headerHeight = 0.0
        calendarView.appearance.borderRadius = 1.0
        calendarView.appearance.borderDefaultColor = .clear
        calendarView.appearance.borderSelectionColor = .black
        let startdate = CommonFunctions.startOfMonth(Date())
        let endDate = CommonFunctions.endOfMonth(Date())
        fetchEvents(startDate: startdate, endDate: endDate)
        calendarView.dataSource = self
        calendarView.delegate = self
        let now = Date()
        let nameOfMonth = dateFormatterForLabel.string(from: now)
        monthLabel.text = nameOfMonth
        calendarView.select(Date())
        let datees = calendarView.selectedDate ?? Date()
        
        //let timezone = TimeZone.current
        selectedDate = dateFormatter2.string(from: datees)
        let datee = selectedDate.toDateDst(dateFormat: DateFormat.yyyy_MM_dd.rawValue,isDayLight: false) ?? Date()
        selectedDate = "\(datee.currentTimeMillis())"
        currentMonthSelectedDate = selectedDate
        getData(pageNum: pageNum)
    }
    
    private func setupTableView() {
        calendarTableView.delegate = self
        calendarTableView.dataSource = self
        calendarTableView.registerCell(with: CalendarCell.self)
        calendarTableView.refreshControl = self.refereshControl
    }
    
    private func setupColors() {
        pastBtn.setTitleColor(AppColors.rgb35_31_32_opacity, for: .normal)
        pastBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        upcomingBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        upcomingBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
    }
    func showAndRefreshDataForDate(date:Date){
        calendarView.select(date)
        calendar(calendarView, didSelect: date, at: .current)
    }
    
    private func gridViewShow(){
        isForUpcomingPast = false
        listArray.removeAll()
        calendarTableView.reloadData()
        gridBtn.setImage(#imageLiteral(resourceName: "icCalendarDaysView"), for: .normal)
        listBtn.setImage(#imageLiteral(resourceName: "icCalendarListView"), for: .normal)
        nextBtn.isEnabled = true
        prevBtn.isEnabled = true
        isSelectedDate = true
        let startdate = CommonFunctions.startOfMonth(self.currentPage)
        let endDate = CommonFunctions.endOfMonth(self.currentPage)
        self.fetchEvents(startDate: startdate, endDate: endDate)
        pageNum = 1
        getData(pageNum: pageNum)
        upcomingPastView.isHidden = true
        containerView.isHidden = false
    }
    
    private func moveCurrentPage(moveUp: Bool) {
        let calendar = Calendar.current
        var dateComponents = DateComponents()
        dateComponents.month = moveUp ? 1 : -1
        self.currentPage = calendar.date(byAdding: dateComponents, to: self.currentPage) ?? currentPage
        let labelDate = dateFormatter.string(from: currentPage )
        let nextDate = dateFormatter.date(from: labelDate)
        if !isSelectedDate{
            if puurType == .upcoming{
                if nextDate?.year ?? today.year > today.year{
                    nextBtn.isEnabled = true
                    prevBtn.isEnabled = true
                }else if nextDate?.year ?? today.year == today.year{
                    if (nextDate?.month ?? today.month > today.month) {
                        nextBtn.isEnabled = true
                        prevBtn.isEnabled = true
                    }else if (nextDate?.month ?? today.month == today.month){
                        prevBtn.isEnabled = false
                        nextBtn.isEnabled = true
                    }
                }
            }else {
                if nextDate?.year ?? today.year < today.year{
                    nextBtn.isEnabled = true
                    prevBtn.isEnabled = true
                }else if nextDate?.year ?? today.year == today.year{
                    if (nextDate?.month ?? today.month < today.month) {
                        nextBtn.isEnabled = true
                        prevBtn.isEnabled = true
                    }else if (nextDate?.month ?? today.month == today.month){
                        prevBtn.isEnabled = true
                        nextBtn.isEnabled = false
                    }
                }
            }
        }
        let startdate = CommonFunctions.startOfMonth(self.currentPage)
        let endDate = CommonFunctions.endOfMonth(self.currentPage)
        self.fetchEvents(startDate: startdate, endDate: endDate)
        self.calendarView.setCurrentPage(self.currentPage, animated: true)
        if isForUpcomingPast{
            getDataForPAstUpcoming(pageNum: pageNum)
        }
    }
    
    private func fetchEvents(startDate: String, endDate: String){
        printDebug("hit for next month")
        viewModel.displayCalDots(month: currentPage.month, year: currentPage.year)
        nextMontAPiHit = true
    }
    
    private func calendarPermission() {
        if !UserModel.main.isCalendarSynced {
            SecondProfileSettingVM.shared.setupDateForStep5(isCalendarSynced: true)
            SecondProfileSettingVM.shared.updateUser(success: { (json) in//[weak self] (json) in
                // guard let self = self else { return }
                switch EKEventStore.authorizationStatus(for: .event) {
                case .authorized:
                    printDebug("Authorized")
                case .denied:
                    printDebug("Access denied")
                case .notDetermined:
                    PUURCalendar.instance.requestAccess(completion: nil)
                default:
                    printDebug("Case Default")
                }
                
            }) { (error) in
                
            }
        }
    }
    
    private func removeEventByUsingDate(startDate: Date, endDate: Date, id : String, span : EKSpan, complition: @escaping (_ success: Bool) -> Void){
        let eventStore = PUURCalendar.instance.eventStore
        PUURCalendar.instance.requestAccess {
            let eventsPredicate = PUURCalendar.instance.eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
            let ev = eventStore.events(matching: eventsPredicate)
            for events in ev {
                if events.eventIdentifier == id {
                    PUURCalendar.instance.deleteEventFromCal(event: events, completion: nil)
                }
            }
            complition(true)
        }
    }
    
    private func sendMessage(model:PUURModel) {
        let rcvId = model.to == UserModel.main.uid ? model.from : model.to
        FlowManager.pushChatVC(receiverID: rcvId, notificationType: .other)
        
    }
    
    func startChat(userId: String ,chatType: ChatType, room: ChatRoom?){
        
        ChatHelper.getUserDetails(userId: "\(userId)") { [weak self] (member) in
            guard let self = self else { return }
            if let member = member{
                DispatchQueue.main.async {
                    let chatVc = ChatMsgVC.instantiate(fromAppStoryboard: .PuurChat)
                    chatVc.chatController.chatMember = member
                    switch chatType{
                    case .new:
                        chatVc.chatController.chatType = .new
                    case .old:
                        chatVc.chatController.chatType = .old
                        chatVc.chatController.chatRoom = room!
                    case .none:
                        CommonFunctions.showToastWithMessage("Cannot be none")
                    case .sharer:
                        break
                    case .listener:
                        break
                    }
                    chatVc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(chatVc, animated: true)
                }
                
            }else{
                CommonFunctions.showToastWithMessage("Cannot fetch user details")
            }
        }
    }
    
    func getRepeatType(type:Int)->String {
        switch type {
        case 0: return "None"
        case 1: return "Daily"
        case 2: return "Weekly"
        case 3: return "Monthly"
        case 4: return "Bi-Weekly"
        default:
            return "None"
        }
    }
    
    func cancelAlerts(listPuur: PUURModel, isCancel: Int, eventIdArray : [String], complition: @escaping (_ success: Bool) -> Void){
        WebServices.updatePuurStatus(params: [ApiKey.puurId: listPuur.id, ApiKey.status: PUURStatus.canceled.rawValue, "cancelType": isCancel], loader: true, success: { [weak self] (json) in
            guard let self = self else { return }
            printDebug(json)
            let value = json[ApiKey.data]
            var startDate: Date?
            var endDate: Date?
            var puurArray : [String] = []
            self.isDataEditDeleted = true
            puurArray.append(json[ApiKey.data][ApiKey.underScoreId].stringValue)
            startDate = CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.startTime].stringValue , format: .yyyyMMddTHHmmssSSSZ) ?? Date()
            endDate = CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.endTime].stringValue , format: .yyyyMMddTHHmmssSSSZ) ?? Date()
            
            
            if let childList = json[ApiKey.data][ApiKey.repeatPuurList].array {
                if !childList.isEmpty{
                    let puurToDelete = childList.map({$0[ApiKey.underScoreId].stringValue})
                    puurArray.append(contentsOf: puurToDelete)
                    startDate = CommonFunctions.utcToLocalDate(dateStr: childList.last?[ApiKey.startTime].stringValue ?? "", format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                    endDate = CommonFunctions.utcToLocalDate(dateStr: childList.first?[ApiKey.endTime].stringValue ?? "", format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                }
            }
            printDebug("eventIdArray for Deleting:-")
            printDebug(eventIdArray)
            self.viewModel.removeEventUsingPuurId(purrID: puurArray, startDate: startDate ?? Date(), endDate: endDate ?? Date())
            complition(true)
        }, failure: { (error, code) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
            complition(false)
        })
    }
    
    private func editEvent(data: PUURModel, updateType: Int, editType: EditType = .normal){
        let vc = OnboardConciergeSelectSlotVC.instantiate(fromAppStoryboard: .Congratulation)
        var model = PUURPalModel()
        let name = UserModel.main.uid == data.from ? data.palName : data.userName
        let parts = name.split(separator: " ", omittingEmptySubsequences: true)
        let firstName = String(parts.first ?? "")
        //String(name.split(separator: " ").first ?? "")
        let lastName = parts.count > 1 ? String(parts.last!) : ""
        //String(name.split(separator: " ").last ?? "")
        let msg = ChatMessage(puurId: data.puurId, repeatType: self.getRepeatType(type: data.repeatPuur), puurStatus: data.status.rawValue)
        model.id = UserModel.main.uid == data.to ? data.from : data.to
        model.profilePicture = UserModel.main.uid == data.from ? data.palProfilePicture : data.userProfilePicture
        model.firstName = firstName
        model.lastName = lastName
        vc.message = msg
        vc.startDate = data.startTime ?? Date()  //?.toLocalTime() ?? Date()
        vc.enDate = data.endTime ?? Date()
        vc.selectedDate = data.startTime ?? Date()
        vc.isForEdit = true
        vc.updateType = updateType
        vc.editType = editType
        let inviteTimetoLocal = data.startTime //?.toLocalTime()
        let timeStamp = (inviteTimetoLocal?.timeIntervalSince1970 ?? 0) * 1000
//        vc.viewModel = OnboardConciergeSelectSlotViewModel(delegate: vc, pal: model, datePicked: Int(timeStamp),isFromCal: true)
        vc.viewModel = OnboardConciergeSelectSlotViewModel(delegate: vc, pal: model, datePicked: Int(timeStamp),isFromCal: true,palID: data.id)
        vc.isFromCalendar = true
        vc.id = data.id
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK:- EKEventEditViewDelegate method
//========================================
extension CalendarVC : EKEventEditViewDelegate {
    func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
        switch action{
        case .canceled:
            dismiss(animated: true, completion: nil)
        case .saved:
            do {
                try controller.eventStore.save(controller.event!, span: .thisEvent, commit: true)
                self.datearray.removeAll()
                self.calendarView.reloadData()
            }catch {
                printDebug("Event couldn't be created")
            }
            controller.dismiss(animated: true)
        case .deleted:
            controller.dismiss(animated: true)
        @unknown default:
            controller.dismiss(animated: true)
        }
    }
}

//MARK:- TableView Methods
extension CalendarVC : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // printDebug("listArray.count \(listArray.count)")
        return listArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(with: CalendarCell.self)
        if listArray.count > 0 {
            cell.configureData(listArray: self.listArray, indexPath: indexPath)
            cell.didTapOnButton = { [weak self] (button) in
                guard let self = self else {
                    return
                }
                switch button {
                case cell.msgBtn,cell.invitationMsgBtn:
                    self.sendMessage(model: self.listArray[indexPath.row])
                    break
                case cell.callBtn:
                    let anyOtherCall = AppUserDefaults.value(forKey: .newCallreceived).boolValue
                    if self.listArray[indexPath.row].isPuurISession{
                        if !anyOtherCall{
                            let vc = PuurICallingVC.instantiate(fromAppStoryboard: .PuurI)
                            vc.isFromNowButtonTapped = true
                            vc.hidesBottomBarWhenPushed = true
                            self.navigationController?.pushViewController(vc, animated: true)
                        }else {
                            printDebug("wait")
                        }
                        
                    }else{
                        let vc = GetReadyToCallVC.instantiate(fromAppStoryboard: .Community)
                        vc.puurData = self.listArray[indexPath.row]
                        vc.hidesBottomBarWhenPushed = true
                        vc.isFromCalendar = true
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                    break
              
                case cell.invitationAcceptBtn:
                    WebServices.updatePuurStatus(params: [ApiKey.puurId: self.listArray[indexPath.row].puurId, ApiKey.status: PUURStatus.accepted.rawValue], loader: false, success: { [weak self] (json) in
                        guard let self = self else { return }
                        printDebug(json)
                        AnalyticsManager.shared.trackEvent(name: "Slot_Accepted", parameters: [
                            "Userid": UserModel.main.uid,
                            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
                        ])
                        if self.listArray[indexPath.row].repeatPuurId.count > 0 {
                            let params : JSONDictionary = [ApiKey.pageNo: 1, ApiKey.limit: 500, ApiKey.repeatPuurId: self.listArray[indexPath.row].repeatPuurId]
                            self.viewModel.fetchParentChildList(params: params) { (json) in
                                let list = json[ApiKey.data][ApiKey.requestList].arrayValue.filter({$0["status"] != "Conflict"})
                                let fs = list.first
                                let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                                               format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                                
                                for value in list {
                                    let status = value["status"].stringValue
                                    var statusValue = ""
                                    if status == "Accepted" || status == "Initiated"{
                                        statusValue = "✅"
                                    }else if status == "Invited" {
                                        statusValue = "❓"
                                    }else if status == "Declined" || status == "Expired"{
                                        statusValue = "✖️"
                                    }else{
                                        statusValue = ""
                                    }
                                    self.viewModel.createEventPuurId(status:statusValue,startDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), endDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), puurId: value[ApiKey.underScoreId].stringValue, name: UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].palName : self.listArray[indexPath.row].userName, firstDate: firstSlot) { (sucess) -> Void in
                                        if sucess {
                                            let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                            let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                            self.fetchEvents(startDate: startdate, endDate: endDate)
                                        }
                                    }
                                }
                            }
                        }else if self.listArray[indexPath.row].repeatPuur > 0 {
                            let params : JSONDictionary = [ApiKey.pageNo: 1, ApiKey.limit: 500, ApiKey.repeatPuurId: self.listArray[indexPath.row].puurId]
                            self.viewModel.fetchParentChildList(params: params) { (json) in
                                let list = json[ApiKey.data][ApiKey.requestList].arrayValue.filter({$0["status"] != "Conflict"})
                                let fs = list.first
                                let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                                               format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                                
                                for value in list {
                                    let status = value["status"].stringValue
                                    var statusValue = ""
                                    if status == "Accepted" || status == "Initiated"{
                                        statusValue = "✅"
                                    }else if status == "Invited" {
                                        statusValue = "❓"
                                    }else if status == "Declined" || status == "Expired"{
                                        statusValue = "✖️"
                                    }else{
                                        statusValue = ""
                                    }
                                    PUURCalendar.instance.editEvent(status:statusValue,
                                                                    puurID:  value[ApiKey.underScoreId].stringValue,
                                                                    startDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                                    endDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                                    firstDate: firstSlot,
                                                                    title: UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].palName : self.listArray[indexPath.row].userName) {
                                        printDebug("event edited")
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                    }
                                    
                                    
                                }
                            }
                        }else{
                            let status = PUURStatus(rawValue: json["data"][ApiKey.status].stringValue) ?? .invited
                            var statusValue = ""
                            if status == .accepted || status == .initiated{
                                statusValue = "✅"
                            }else if status == .invited {
                                statusValue = "❓"
                            }else if status == .declined || status == .expired{
                                statusValue = "✖️"
                            }else{
                                statusValue = ""
                            }
                            
                            PUURCalendar.instance.editEvent(status:statusValue,
                                                            puurID: self.listArray[indexPath.row].puurId,
                                                            startDate: self.listArray[indexPath.row].startTime ?? Date(),
                                                            endDate: self.listArray[indexPath.row].endTime ?? Date(),
                                                            firstDate: self.listArray[indexPath.row].startTime ?? Date(),
                                                            title: UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].palName : self.listArray[indexPath.row].userName) {
                                printDebug("event edited")
                                let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                self.fetchEvents(startDate: startdate, endDate: endDate)
                            }
                            
                        }
                        
                        self.listArray[indexPath.row].status = .accepted
                        let puurId = self.listArray[indexPath.row].puuurId.isBlank ? self.listArray[indexPath.row].puurId : self.listArray[indexPath.row].puuurId
                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                        ChatHelper.getMessage(forPuurId: puurId, roomId:roomId , completion: { (msgId) in
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                let msgid = msgId ?? ""
                                if !msgid.isEmpty {
                                    ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.accepted.rawValue)
                                }
                            }
                        })
                        self.calendarTableView.reloadData()
                    }, failure: { (error, code) in
                        CommonFunctions.showToastWithMessage(error.localizedDescription)
                    })
                    
                    break
                    
                case cell.editBtn, cell.invitationEditBtn:
                    
                    AnalyticsManager.shared.trackEvent(name: "Slot_Edited", parameters: [
                        "Userid": UserModel.main.uid,
                        "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
                    ])
                    
                    let data = self.listArray[indexPath.row]
                    if data.isRepeatPuur{
                        if self.listArray[indexPath.row].repeatPuurId.count > 0 || self.listArray[indexPath.row].repeatPuur > 0 {
                            let alert = UIAlertController(title: LocalizedString.editRecurringEvent.localized, message: "", preferredStyle: .actionSheet)
                            let one = UIAlertAction(title: "This PUUR", style: .default) { (action) in
                                self.editEvent(data: data, updateType: 1)
                            }
                            
                            let thisAndFollowing = UIAlertAction(title: "This and following PUUR", style: .default) { (action) in
                                self.editEvent(data: data, updateType: 2)
                            }
                            
                            let all = UIAlertAction(title: "All PUUR", style: .default) { (action) in
                                self.editEvent(data: data, updateType: 3)
                            }
                            let cancel = UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler: nil)
                            alert.addAction(one)
                            alert.addAction(thisAndFollowing)
                            alert.addAction(all)
                            alert.addAction(cancel)
                            self.present(alert, animated: true, completion: nil)
                        }else {
                            self.editEvent(data: data, updateType: 0)
                        }
                    }else{
                        self.editEvent(data: data, updateType: 0)
                    }
                    break
                    
                case cell.crossBtn, cell.invitationRejectBtn:
                    AnalyticsManager.shared.trackEvent(name: "Slot_Cancelled", parameters: [
                        "Userid": UserModel.main.uid,
                        "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
                    ])
                    var title = ""
                    var msg = ""
                    let data = self.listArray[indexPath.row]
                    if data.isRepeatPuur{
                        msg = LocalizedString.deleteRecurringPUUR.localized
                        
                    }else{
                        msg = "Are you sure you want to propose a new time for this PUUR?"
                        
                    }
                    // let msg = LocalizedString.deleteRecurringPUUR.localized
                    var status = ""
                    let eventIdArray =  self.viewModel.findEventId(stratDate: self.listArray[indexPath.row].startTime ?? Date(), endDate: self.listArray[indexPath.row].endTime ?? Date())
                    if button == cell.crossBtn {
                        status = PUURStatus.canceled.rawValue
                    } else {
                        status = UserModel.main.uid == self.listArray[indexPath.row].from ? PUURStatus.canceled.rawValue : PUURStatus.declined.rawValue
                    }
                    
                    if status == PUURStatus.canceled.rawValue { //receiverSide call
                        if self.listArray[indexPath.row].isRepeatPuur {
                            let alert = UIAlertController(title: msg, message: "", preferredStyle: .actionSheet)
                            let one = UIAlertAction(title: "This PUUR", style: .default) { (action) in
                                self.cancelAlerts(listPuur: self.listArray[indexPath.row], isCancel: 1, eventIdArray: eventIdArray) { (sucess) -> Void in
                                    if sucess {
                                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                        ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                                let msgid = msgId ?? ""
                                                if !msgid.isEmpty {
                                                }
                                            }
                                        })
                                        self.listArray.remove(at: indexPath.row)
                                        if self.listArray.isEmpty {
                                            if self.isSelectedDate {
                                                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                if self.puurType == .upcoming{
                                                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                    self.puurBtn.isHidden = false
                                                }else{
                                                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                    self.puurBtn.isHidden = true
                                                }
                                            }
                                        }
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                        self.calendarTableView.reloadData()
                                    }
                                }
                            }
                            let thisAndFollowing = UIAlertAction(title: "This and following PUUR", style: .default) { (action) in
                                self.cancelAlerts(listPuur: self.listArray[indexPath.row], isCancel: 2, eventIdArray: eventIdArray) { (sucess) -> Void in
                                    if sucess {
                                        
                                        
                                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                        ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                                let msgid = msgId ?? ""
                                                if !msgid.isEmpty {
                                                }
                                            }
                                        })
                                        self.listArray.remove(at: indexPath.row)
                                        if self.listArray.isEmpty {
                                            if self.isSelectedDate {
                                                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                if self.puurType == .upcoming{
                                                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                    self.puurBtn.isHidden = false
                                                }else{
                                                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                    self.puurBtn.isHidden = true
                                                }
                                            }
                                        }
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                        self.calendarTableView.reloadData()
                                    }
                                }
                            }
                            let all = UIAlertAction(title: "All PUUR", style: .default) { (action) in
                                self.cancelAlerts(listPuur: self.listArray[indexPath.row], isCancel: 3, eventIdArray: eventIdArray) { (sucess) -> Void in
                                    if sucess {
                                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                        ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                                let msgid = msgId ?? ""
                                                if !msgid.isEmpty {
                                                    ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.canceled.rawValue)
                                                }
                                            }
                                        })
                                        self.listArray.remove(at: indexPath.row)
                                        if self.listArray.isEmpty {
                                            if self.isSelectedDate {
                                                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                
                                                
                                                if self.puurType == .upcoming{
                                                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                    self.puurBtn.isHidden = false
                                                }else{
                                                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                    self.puurBtn.isHidden = true
                                                }
                                            }
                                        }
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                        self.calendarTableView.reloadData()
                                    }
                                }
                            }
                            
                            let cancel = UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler: nil)
                            alert.addAction(one)
                            alert.addAction(thisAndFollowing)
                            alert.addAction(all)
                            alert.addAction(cancel)
                            self.present(alert, animated: true, completion: nil)
                        }else {
                            var title = ""
                            var msg = ""
                            var actionMSg = ""
                            if self.listArray[indexPath.row].isAsapPuur{
                                title = "Cancel PUUR ASAP"
                                msg = " Are you sure you want to withdraw this PUUR?"
                                actionMSg = "Cancel"
                            }else{
                                title = "Cancel PUUR Invite"
                                msg = "Are you sure you want to withdraw this PUUR invite?"
                                actionMSg = "Cancel Invite"
                            }
                            
                            self.showAlert(title: title,msg:  msg,
                                           cancelTitle:"Never Mind",
                                           actionTitle: actionMSg,
                                           rightActionStyle:.destructive,
                                           leftActionStyle: .default,
                                           
                                           actioncompletion: {
                                
                                self.cancelAlerts(listPuur: self.listArray[indexPath.row], isCancel: 1, eventIdArray: eventIdArray) { (sucess) -> Void in
                                    if sucess {
                                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                        ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                                let msgid = msgId ?? ""
                                                if !msgid.isEmpty {
                                                    ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.canceled.rawValue)
                                                }
                                            }
                                        })
                                        self.listArray.remove(at: indexPath.row)
                                        if self.listArray.isEmpty {
                                            if self.isSelectedDate {
                                                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                if self.puurType == .upcoming{
                                                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                    self.puurBtn.isHidden = false
                                                }else{
                                                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                    self.puurBtn.isHidden = true
                                                }
                                            }
                                        }
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                        self.calendarTableView.reloadData()
                                    }
                                }
                            }, cancelcompletion: nil)
                        }
                    }else {
                        //3 delete options in case of weekly invite:----
                        if self.listArray[indexPath.row].isRepeatPuur {
                            printDebug("repeat case")
                            
                            
                            let alert = UIAlertController(title: "Decline recurring PUUR", message: "", preferredStyle: .actionSheet)
                            let one = UIAlertAction(title: "This PUUR", style: .default) { (action) in
                                self.cancelAlerts(listPuur: self.listArray[indexPath.row], isCancel: 1, eventIdArray: eventIdArray) { (sucess) -> Void in
                                    if sucess {
                                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                        ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                                let msgid = msgId ?? ""
                                                if !msgid.isEmpty {
                                                }
                                            }
                                        })
                                        self.listArray.remove(at: indexPath.row)
                                        if self.listArray.isEmpty {
                                            if self.isSelectedDate {
                                                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                if self.puurType == .upcoming{
                                                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                    self.puurBtn.isHidden = false
                                                }else{
                                                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                    self.puurBtn.isHidden = true
                                                }
                                            }
                                        }
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                        self.calendarTableView.reloadData()
                                    }
                                }
                            }
                            let thisAndFollowing = UIAlertAction(title: "This and following PUUR", style: .default) { (action) in
                                self.cancelAlerts(listPuur: self.listArray[indexPath.row], isCancel: 2, eventIdArray: eventIdArray) { (sucess) -> Void in
                                    if sucess {
                                        
                                        
                                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                        ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                                let msgid = msgId ?? ""
                                                if !msgid.isEmpty {
                                                    //    ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.canceled.rawValue)
                                                }
                                            }
                                        })
                                        self.listArray.remove(at: indexPath.row)
                                        if self.listArray.isEmpty {
                                            if self.isSelectedDate {
                                                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                if self.puurType == .upcoming{
                                                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                    self.puurBtn.isHidden = false
                                                }else{
                                                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                    self.puurBtn.isHidden = true
                                                }
                                            }
                                        }
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                        self.calendarTableView.reloadData()
                                    }
                                }
                            }
                            let all = UIAlertAction(title: "All PUUR", style: .default) { (action) in
                                self.cancelAlerts(listPuur: self.listArray[indexPath.row], isCancel: 3, eventIdArray: eventIdArray) { (sucess) -> Void in
                                    if sucess {
                                        let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                        ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                                let msgid = msgId ?? ""
                                                if !msgid.isEmpty {
                                                    ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.canceled.rawValue)
                                                }
                                            }
                                        })
                                        self.listArray.remove(at: indexPath.row)
                                        if self.listArray.isEmpty {
                                            if self.isSelectedDate {
                                                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                if self.puurType == .upcoming{
                                                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                    self.puurBtn.isHidden = false
                                                }else{
                                                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                    self.puurBtn.isHidden = true
                                                }
                                            }
                                        }
                                        let startdate = CommonFunctions.startOfMonth(self.currentPage)
                                        let endDate = CommonFunctions.endOfMonth(self.currentPage)
                                        self.fetchEvents(startDate: startdate, endDate: endDate)
                                        self.calendarTableView.reloadData()
                                    }
                                }
                            }
                            
                            let cancel = UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler: nil)
                            alert.addAction(one)
                            alert.addAction(thisAndFollowing)
                            alert.addAction(all)
                            alert.addAction(cancel)
                            self.present(alert, animated: true, completion: nil)
                            
                            printDebug("end repeat case")
                        }else{
                            printDebug("22")
                            
                            self.showAlert(title:"Decline PUUR Invite",msg: "Are you sure you want to turn down this PUUR invite?",
                                           cancelTitle:"Never Mind",
                                           actionTitle: "Decline Invite",
                                           rightActionStyle:.destructive,
                                           leftActionStyle: .default,
                                           actioncompletion: {
                                WebServices.updatePuurStatus(params: [ApiKey.puurId: self.listArray[indexPath.row].puurId, ApiKey.status: status,"cancelType": 3], loader: false, success: { [weak self] (json) in
                                    guard let self = self else { return }
                                    printDebug(json)
                                    let value = json[ApiKey.data]
                                    let fromId = value[ApiKey.fromEventId].stringValue
                                    let toId = value[ApiKey.toEventId].stringValue
                                    let id = fromId.isEmpty ? toId : fromId
                                    if !id.isEmpty{
                                        self.viewModel.updateEventId(eventId: id, puuId: self.listArray[indexPath.row].puurId, status:  PUURStatus.declined.rawValue) { (json) in
                                            printDebug(json)
                                            printDebug("hg")
                                            //                                }
                                        }
                                        
                                    }
                                    let roomId = [UserModel.main.uid == self.listArray[indexPath.row].from ? self.listArray[indexPath.row].to : self.listArray[indexPath.row].from,UserModel.main.uid].sorted().joined(separator: "_")
                                    ChatHelper.getMessage(forPuurId: self.listArray[indexPath.row].puurId, roomId:roomId , completion: { (msgId) in
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                            let msgid = msgId ?? ""
                                            if !msgid.isEmpty {
                                                ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.canceled.rawValue)
                                            }
                                        }
                                    })
                                    
                                    self.viewModel.removeEventUsingPuurId(purrID: [self.listArray[indexPath.row].puurId], startDate: Date(), endDate: Date())
                                    self.listArray.remove(at: indexPath.row)
                                    if self.listArray.isEmpty {
                                        if self.isSelectedDate {
                                            self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
                                            self.puurBtn.isHidden = false
                                        }else{
                                            if self.puurType == .upcoming{
                                                self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                                                self.puurBtn.isHidden = false
                                            }else{
                                                self.calendarTableView.setEmptyMessage("No Records", isList: true)
                                                self.puurBtn.isHidden = true
                                            }
                                        }
                                    }
                                    self.calendarTableView.reloadData()
                                }, failure: { (error, code) in
                                    CommonFunctions.showToastWithMessage(error.localizedDescription)
                                })
                            }, cancelcompletion: nil)
                            
                        }
                    }
                    break
                    
                case cell.ratingBtn:
                    let vc = RatingVC.instantiate(fromAppStoryboard: .Calendar)
                    vc.ericaCount = UserModel.main.eircaPoints
                    vc.puurData = self.listArray[indexPath.row]
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                    break
                    
                case cell.profileBtn :
                    switch self.listArray[indexPath.row].status {
                    case .conflict:
                        let data = self.listArray[indexPath.row]
                        self.editEvent(data: data, updateType: 0, editType: .conflict)
                        break
                    default:
                        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
                        vc.userId = UserModel.main.uid == self.listArray[indexPath.row].to ? self.listArray[indexPath.row].from : self.listArray[indexPath.row].to
                        if self.listArray[indexPath.row].isPuurISession {
                            vc.viewModel.viewType = .OnlySlots
                        }else{
                            vc.viewModel.viewType = .CompleteProfile
                            vc.isShowInviteButton = true
                        }
                        self.navigationController?.pushViewController(vc, animated: true)
                        break
                    }
                default:
                    break
                }
            }
        }
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch listArray[indexPath.row].status {
        case .conflict:
            let data = listArray[indexPath.row]
            self.editEvent(data: data, updateType: 0, editType: .conflict)
            break
        default:
            break
        }
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if  indexPath.row == listArray.count - 1
        {
            if (isNextPageAvailable)
            {
                pageNum += 1
                getData(pageNum: pageNum)
            }
        }
    }
    
}

//MARK:- Delegate
extension CalendarVC : CalendarList {
    func eventsdotsReceived(dated: [Date]) {
        self.datearray = dated
        refreshView()
    }
    
    
    func eventsDatesReceived(dated: [Date]) {
        self.datearray = dated
        refreshView()
    }
    
    func refreshView() {
        self.nextMontAPiHit = false
        self.calendarView.reloadData()
        DispatchQueue.main.async {
            self.calendarView.reloadData()
        }
    }
    
    func getListData(list: JSON, isPaginatedData: Bool) {
        if monthYear != selectedMonthYear && !dateClicked{ return }
        dateClicked = false
        nextMontAPiHit = false
        if !isPaginatedData{
            listArray.removeAll()
        }
        let forumList = list[ApiKey.data][ApiKey.requestList].arrayValue
        if list[ApiKey.data][ApiKey.nextHit].intValue == 0
        {
            self.isNextPageAvailable = false
        }
        else
        {
            self.isNextPageAvailable = true
        }
        for post in forumList
        {
            self.listArray.append(PUURModel(json: post))
        }
        if self.listArray.count > 0 {
            puurBtn.isHidden = true
            self.calendarTableView.restore()
        }else if listArray.count == 0{
            puurBtn.isHidden = false
            if self.isSelectedDate {
                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
            }else{
                if self.puurType == .upcoming{
                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                }else{
                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                    puurBtn.isHidden = true
                }
            }
        }
        self.calendarTableView.reloadData()
    }
    
    func getListDataUpcomingPast(list: JSON, isPaginatedData: Bool) {
        if !isPaginatedData{
            listArray.removeAll()
        }
        let forumList = list[ApiKey.data][ApiKey.requestList].arrayValue
        if list[ApiKey.data][ApiKey.nextHit].intValue == 0
        {
            self.isNextPageAvailable = false
        }
        else
        {
            self.isNextPageAvailable = true
        }
        for post in forumList
        {
            self.listArray.append(PUURModel(json: post))
        }
        if self.listArray.count > 0 {
            puurBtn.isHidden = true
            self.calendarTableView.restore()
        }else if listArray.count == 0{
            puurBtn.isHidden = false
            if self.isSelectedDate {
                self.calendarTableView.setEmptyMessage("No PUUR Today", isList: false)
            }else{
                if self.puurType == .upcoming{
                    self.calendarTableView.setEmptyMessage("No upcoming PUUR. \n Schedule one to see it here.", isList: true)
                }else{
                    self.calendarTableView.setEmptyMessage("No Records", isList: true)
                    puurBtn.isHidden = true
                }
            }
        }
        self.calendarTableView.reloadData()
    }
    
    func getAllSlots(){
        WebServices.getAllCalendarSlots(params: [:], loader: false,success: { (json) in
            DispatchQueue.backgroundQueueSync {
                self.savePuurEventsFromJson(json: json[ApiKey.data].arrayValue, isRepeatPuurSaving: true)
            }
        }) { (error, code) in
            printDebug("error is\(error.localizedDescription)")
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
}

extension CalendarVC{
        func savePuurEventsFromJson(json:[JSON],isRepeatPuurSaving:Bool = false){
            var copy = json
            copy.removeAll(where: {($0[ApiKey.status].stringValue == "Conflict")})
            if !isRepeatPuurSaving{
                copy.removeAll(where: {!($0[ApiKey.repeatPuurId].stringValue.isEmpty)})
            }
            let group = DispatchGroup()
            let fs = copy.first
            let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                           format: .yyyyMMddTHHmmssSSSZ) ?? Date()
            for each in copy{
                if each[ApiKey.repeatPuur].intValue == 2 && !isRepeatPuurSaving {
                }else{
                    group.enter()
                    let status = each["status"].stringValue
                    var statusValue = ""
                    if status == "Accepted" || status == "Initiated"{
                        statusValue = "✅"
                    }else if status == "Invited" {
                        statusValue = "❓"
                    }else if status == "Declined" || status == "Expired"{
                        statusValue = "✖️"
                    }else{
                        statusValue = ""
                    }
                    let palName = each["from"].stringValue == UserModel.main.uid ? each["palName"].stringValue : each["userName"].stringValue
                    
                    PUURCalendar.instance.updateLocalCalendar(status:statusValue,startDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.startTime].stringValue,
                                                                                                                           format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                              endDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.endTime].stringValue,
                                                                                                      format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                              notes: each[ApiKey.underScoreId].stringValue,
                                                              title: palName,
                                                              puurID: each[ApiKey.underScoreId].stringValue,
                                                              reocurenceRule: nil, firstDate: firstSlot){
                        group.leave()
                    }
                }
            }
            group.notify(queue: .main) {
                
                self.removeCancelledEvents(json: json,month: AppDateFormatter.instance.getMonth(date: json.first?[ApiKey.startTime].stringValue ?? ""))
            }
            printDebug("sucess_upcoming_savedd")
        }
        
        func removeCancelledEvents(json:[JSON],month:Int){
            let currentDate = Date()
            let currentMonth = Calendar.current.component(.month, from: currentDate)
            PUURCalendar.instance.deleteCancelledEvents(json: json, month: currentMonth)
        }
}

extension UITableView {
    
    func setEmptyMessage(_ message: String, isList: Bool) {
        let messageView = UIView(frame: CGRect(x: 0, y: 0 , width: self.bounds.size.width, height: self.bounds.size.height))
        let messageLabel = UILabel(frame: CGRect(x: 0, y: isList ? (messageView.bounds.size.height/2) - 25 : 0 , width: self.bounds.size.width, height: 50))
        if isList{
            messageLabel.center = messageView.center
        }
        messageView.addSubview(messageLabel)
        messageLabel.text = message
        messageLabel.textColor = AppColors.rgb35_31_32_opacity
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.font = AppFonts.SourceSansProSemiBold.withSize(15)
        self.tableHeaderView = messageView
        self.separatorStyle = .none
    }
    
    func restore() {
        self.tableHeaderView = nil
    }
}

extension CalendarVC: RefreshTableViewProtocol {
    func refreshTableView() {
        self.getData(pageNum: 1)
        self.calendarTableView.reloadData()
    }
}

extension Array where Element == Date {
    
    func checkIfDateExist(date:Date) -> Bool{
        let dateComp = Calendar.current.dateComponents([.day,.month,.year], from: date)
        for val in self{
            let valComp = Calendar.current.dateComponents([.day,.month,.year], from: val)
            if valComp.day == dateComp.day && valComp.month == dateComp.month && valComp.year == dateComp.year{
                return true
            }
        }
        return false
    }
}
