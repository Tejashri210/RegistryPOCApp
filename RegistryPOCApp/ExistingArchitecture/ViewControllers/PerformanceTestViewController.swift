import UIKit
import RxSwift
import RxCocoa

// MARK: - Performance Test View Controller
class PerformanceTestViewController: FormViewController {
    
    // MARK: - Performance Metrics
    private var startTime: CFAbsoluteTime = 0
    private var cellCreationTimes: [Double] = []
    private var scrollStartTime: CFAbsoluteTime = 0
    private var frameDrops = 0
    private var totalScrollTime: Double = 0
    
    // UI for metrics
    private let metricsView = UIView()
    private let metricsLabel = UILabel()
    private let fpsLabel = UILabel()
    private let memoryLabel = UILabel()
    
    // Configuration
    private let numberOfSections: Int
    private let fieldsPerSection: Int
    
    // MARK: - Initialization
    init(numberOfSections: Int = 50, fieldsPerSection: Int = 20) {
        self.numberOfSections = numberOfSections
        self.fieldsPerSection = fieldsPerSection
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.numberOfSections = 50
        self.fieldsPerSection = 20
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        // Initialize the large form
        form = LargePerformanceTestForm(
            numberOfSections: numberOfSections,
            fieldsPerSection: fieldsPerSection
        )
        
        // Don't call super.viewDidLoad() yet - we need to setup our UI first
        setupCustomUI()
        setupTableViewCustom()
        bindForm()
        
        setupNavigationBar()
        setupMetricsView()
        
        // Initial memory reading
        updateMemoryUsage()
    }
    
    // Override parent's setupUI to prevent constraint conflicts
    private func setupCustomUI() {
        view.backgroundColor = .systemBackground
        
        // We'll add the table view after metrics view
    }
    
    private func setupTableViewCustom() {
        // Create table view but don't add constraints yet
        tableView = UITableView(frame: .zero, style: .grouped)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.estimatedRowHeight = 44
        tableView.rowHeight = UITableView.automaticDimension
        
        // Register cells
        form.cellNibIdentifiers.forEach { cellNibIdentifier in
            tableView.register(cellNibIdentifier.klass, 
                              forCellReuseIdentifier: cellNibIdentifier.reuseIdentifier)
        }
    }
    
    private func bindForm() {
        // Observe form sections changes (copied from parent)
        form.sections
            .subscribe(onNext: { [weak self] _ in
                self?.tableView.reloadData()
            })
            .disposed(by: DisposeBag())
    }
    
    // MARK: - Setup
    private func setupNavigationBar() {
        title = "Performance Test"
        navigationItem.largeTitleDisplayMode = .never
        
        // Add test controls
        let scrollTestButton = UIBarButtonItem(
            title: "Auto Scroll",
            style: .plain,
            target: self,
            action: #selector(performAutoScrollTest)
        )
        
        let resetButton = UIBarButtonItem(
            title: "Reset",
            style: .plain,
            target: self,
            action: #selector(resetMetrics)
        )
        
        navigationItem.rightBarButtonItems = [scrollTestButton, resetButton]
    }
    
    private func setupMetricsView() {
        // Setup metrics container
        metricsView.backgroundColor = .systemBackground
        metricsView.layer.borderColor = UIColor.systemGray3.cgColor
        metricsView.layer.borderWidth = 1
        metricsView.translatesAutoresizingMaskIntoConstraints = false
        
        // Setup labels
        metricsLabel.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        metricsLabel.numberOfLines = 0
        metricsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        fpsLabel.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        fpsLabel.textColor = .systemGreen
        fpsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        memoryLabel.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        memoryLabel.textColor = .systemBlue
        memoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        metricsView.addSubview(metricsLabel)
        metricsView.addSubview(fpsLabel)
        metricsView.addSubview(memoryLabel)
        
        view.addSubview(metricsView)
        
        // Now add the table view with proper constraints
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            metricsView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            metricsView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            metricsView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            metricsView.heightAnchor.constraint(equalToConstant: 80),
            
            metricsLabel.topAnchor.constraint(equalTo: metricsView.topAnchor, constant: 8),
            metricsLabel.leadingAnchor.constraint(equalTo: metricsView.leadingAnchor, constant: 8),
            metricsLabel.trailingAnchor.constraint(equalTo: metricsView.trailingAnchor, constant: -8),
            
            fpsLabel.topAnchor.constraint(equalTo: metricsLabel.bottomAnchor, constant: 4),
            fpsLabel.leadingAnchor.constraint(equalTo: metricsView.leadingAnchor, constant: 8),
            
            memoryLabel.topAnchor.constraint(equalTo: metricsLabel.bottomAnchor, constant: 4),
            memoryLabel.trailingAnchor.constraint(equalTo: metricsView.trailingAnchor, constant: -8),
            
            // Table view constraints
            tableView.topAnchor.constraint(equalTo: metricsView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        updateMetricsDisplay()
    }
    
    private func setupScrollViewDelegate() {
        // Already set in parent, but we'll track scroll events
    }
    
    // MARK: - Performance Monitoring
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        startTime = CFAbsoluteTimeGetCurrent()
        
        let cell = super.tableView(tableView, cellForRowAt: indexPath)
        
        let elapsed = CFAbsoluteTimeGetCurrent() - startTime
        cellCreationTimes.append(elapsed)
        
        // Update metrics every 10 cells
        if cellCreationTimes.count % 10 == 0 {
            updateMetricsDisplay()
        }
        
        return cell
    }
    
    // MARK: - Scroll Performance
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        scrollStartTime = CFAbsoluteTimeGetCurrent()
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Track frame drops (simplified)
        let currentTime = CFAbsoluteTimeGetCurrent()
        let frameDuration = currentTime - scrollStartTime
        
        if frameDuration > 0.0167 { // More than 16.7ms = dropped frame
            frameDrops += 1
        }
        
        scrollStartTime = currentTime
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        totalScrollTime = CFAbsoluteTimeGetCurrent() - scrollStartTime
        updateMetricsDisplay()
    }
    
    // MARK: - Actions
    @objc private func performAutoScrollTest() {
        resetMetrics()
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Scroll to bottom
        UIView.animate(withDuration: 3.0, animations: {
            let lastSection = self.tableView.numberOfSections - 1
            if lastSection >= 0 {
                let lastRow = self.tableView.numberOfRows(inSection: lastSection) - 1
                if lastRow >= 0 {
                    let indexPath = IndexPath(row: lastRow, section: lastSection)
                    self.tableView.scrollToRow(at: indexPath, at: .bottom, animated: false)
                }
            }
        }) { _ in
            let totalTime = CFAbsoluteTimeGetCurrent() - startTime
            
            // Scroll back to top
            UIView.animate(withDuration: 3.0, animations: {
                self.tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: false)
            }) { _ in
                self.showPerformanceResults(scrollTime: totalTime)
            }
        }
    }
    
    @objc private func resetMetrics() {
        cellCreationTimes.removeAll()
        frameDrops = 0
        totalScrollTime = 0
        updateMetricsDisplay()
    }
    
    // MARK: - Metrics Display
    private func updateMetricsDisplay() {
        let totalFields = numberOfSections * fieldsPerSection
        let avgCellTime = cellCreationTimes.isEmpty ? 0 : (cellCreationTimes.reduce(0, +) / Double(cellCreationTimes.count))
        let maxCellTime = cellCreationTimes.max() ?? 0
        
        metricsLabel.text = String(format: """
            Switch-Based | Fields: %d | Cells Created: %d
            Avg: %.2fms | Max: %.2fms | Drops: %d
            """, totalFields, cellCreationTimes.count, avgCellTime * 1000, maxCellTime * 1000, frameDrops)
        
        // Update FPS (simplified)
        let fps = frameDrops > 0 ? max(0, 60 - frameDrops) : 60
        fpsLabel.text = String(format: "FPS: %d", fps)
        
        updateMemoryUsage()
    }
    
    private func updateMemoryUsage() {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_,
                         task_flavor_t(MACH_TASK_BASIC_INFO),
                         $0,
                         &count)
            }
        }
        
        if result == KERN_SUCCESS {
            let usedMemory = Double(info.resident_size) / 1024.0 / 1024.0
            memoryLabel.text = String(format: "Memory: %.1f MB", usedMemory)
        }
    }
    
    private func showPerformanceResults(scrollTime: Double) {
        let avgCellTime = cellCreationTimes.isEmpty ? 0 : (cellCreationTimes.reduce(0, +) / Double(cellCreationTimes.count))
        let maxCellTime = cellCreationTimes.max() ?? 0
        let totalCellTime = cellCreationTimes.reduce(0, +)
        
        let alert = UIAlertController(
            title: "Performance Results",
            message: String(format: """
                Architecture: Switch-Based
                Total Fields: %d
                Cells Created: %d
                
                Cell Creation:
                - Average: %.3f ms
                - Maximum: %.3f ms
                - Total: %.3f ms
                
                Scroll Time: %.2f seconds
                Frame Drops: %d
                """, 
                numberOfSections * fieldsPerSection,
                cellCreationTimes.count,
                avgCellTime * 1000,
                maxCellTime * 1000,
                totalCellTime * 1000,
                scrollTime,
                frameDrops
            ),
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}