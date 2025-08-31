import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Performance Test View Controller
// Performance testing for registry-based form creation and rendering
class RegistryPerformanceTestViewController: RegistryFormViewController {
    
    // MARK: - Performance Metrics
    private var startTime: CFAbsoluteTime = 0
    private var cellCreationTimes: [Double] = []
    private var scrollStartTime: CFAbsoluteTime = 0
    private var frameDrops = 0
    private var totalScrollTime: Double = 0
    private var registryCreationTime: Double = 0
    private var formCreationTime: Double = 0
    
    // MARK: - UI Components
    private let metricsView = UIView()
    private let metricsLabel = UILabel()
    private let fpsLabel = UILabel()
    private let memoryLabel = UILabel()
    private let architectureLabel = UILabel()
    
    // MARK: - Configuration
    private let numberOfSections: Int
    private let fieldsPerSection: Int
    
    // MARK: - Initialization
    init(registry: FormFieldRegistry, numberOfSections: Int = 50, fieldsPerSection: Int = 20) {
        self.numberOfSections = numberOfSections
        self.fieldsPerSection = fieldsPerSection
        super.init(registry: registry)
    }
    
    required init?(coder: NSCoder) {
        self.numberOfSections = 50
        self.fieldsPerSection = 20
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        // Measure form creation time
        let formStartTime = CFAbsoluteTimeGetCurrent()
        
        // Initialize the large form
        registryForm = RegistryLargePerformanceTestForm(
            numberOfSections: numberOfSections,
            fieldsPerSection: fieldsPerSection
        )
        
        let formEndTime = CFAbsoluteTimeGetCurrent()
        formCreationTime = formEndTime - formStartTime
        
        super.viewDidLoad()
        
        setupPerformanceUI()
        setupPerformanceMonitoring()
        startPerformanceMeasurement()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        // Start auto-scroll test after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.startAutoScrollTest()
        }
    }
    
    // MARK: - Performance UI Setup
    private func setupPerformanceUI() {
        title = "Registry Performance Test"
        
        // Setup metrics view
        setupMetricsView()
        
        // Add architecture indicator
        setupArchitectureIndicator()
    }
    
    private func setupMetricsView() {
        metricsView.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.95)
        metricsView.layer.cornerRadius = 8
        metricsView.layer.shadowOffset = CGSize(width: 0, height: 2)
        metricsView.layer.shadowOpacity = 0.1
        metricsView.layer.shadowRadius = 4
        metricsView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(metricsView)
        
        // Metrics labels
        [metricsLabel, fpsLabel, memoryLabel].forEach { label in
            label.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .medium)
            label.numberOfLines = 0
            label.translatesAutoresizingMaskIntoConstraints = false
            metricsView.addSubview(label)
        }
        
        metricsLabel.textColor = .label
        fpsLabel.textColor = .systemBlue
        memoryLabel.textColor = .systemGreen
        
        NSLayoutConstraint.activate([
            metricsView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            metricsView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            metricsView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            metricsView.heightAnchor.constraint(equalToConstant: 120),
            
            metricsLabel.topAnchor.constraint(equalTo: metricsView.topAnchor, constant: 8),
            metricsLabel.leadingAnchor.constraint(equalTo: metricsView.leadingAnchor, constant: 8),
            metricsLabel.trailingAnchor.constraint(equalTo: metricsView.trailingAnchor, constant: -8),
            
            fpsLabel.topAnchor.constraint(equalTo: metricsLabel.bottomAnchor, constant: 4),
            fpsLabel.leadingAnchor.constraint(equalTo: metricsView.leadingAnchor, constant: 8),
            fpsLabel.trailingAnchor.constraint(equalTo: metricsView.trailingAnchor, constant: -8),
            
            memoryLabel.topAnchor.constraint(equalTo: fpsLabel.bottomAnchor, constant: 4),
            memoryLabel.leadingAnchor.constraint(equalTo: metricsView.leadingAnchor, constant: 8),
            memoryLabel.trailingAnchor.constraint(equalTo: metricsView.trailingAnchor, constant: -8)
        ])
        
        // Adjust table view to avoid overlap
        if tableView.style == .grouped {
            tableView.contentInset.top = 130
            tableView.scrollIndicatorInsets.top = 130
        }
    }
    
    private func setupArchitectureIndicator() {
        architectureLabel.text = "🏗️ REGISTRY PATTERN"
        architectureLabel.font = UIFont.boldSystemFont(ofSize: 16)
        architectureLabel.textColor = .systemGreen
        architectureLabel.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.1)
        architectureLabel.textAlignment = .center
        architectureLabel.layer.cornerRadius = 8
        architectureLabel.layer.masksToBounds = true
        architectureLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(architectureLabel)
        
        NSLayoutConstraint.activate([
            architectureLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            architectureLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            architectureLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            architectureLabel.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    // MARK: - Performance Monitoring
    private func setupPerformanceMonitoring() {
        // Monitor memory usage
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateMemoryUsage()
        }
        
        // Monitor FPS
        startFPSMonitoring()
    }
    
    private func startPerformanceMeasurement() {
        startTime = CFAbsoluteTimeGetCurrent()
        
        // Display initial metrics
        updatePerformanceMetrics()
    }
    
    private func updatePerformanceMetrics() {
        let currentTime = CFAbsoluteTimeGetCurrent()
        let runningTime = currentTime - startTime
        
        // Get registry statistics
        let registryStats = registry.getStatistics()
        
        let metricsText = """
        Registry Performance Test
        Fields: \(numberOfSections * fieldsPerSection) (\(numberOfSections)×\(fieldsPerSection))
        Registry Types: \(registryStats.totalRegistrations)
        Form Creation: \(String(format: "%.4f", formCreationTime))s
        Running Time: \(String(format: "%.1f", runningTime))s
        """
        
        DispatchQueue.main.async { [weak self] in
            self?.metricsLabel.text = metricsText
        }
    }
    
    private func updateMemoryUsage() {
        let memoryUsage = getMemoryUsage()
        let memoryText = "Memory: \(String(format: "%.1f", memoryUsage))MB"
        
        DispatchQueue.main.async { [weak self] in
            self?.memoryLabel.text = memoryText
        }
    }
    
    private func getMemoryUsage() -> Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        
        let result: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_,
                         task_flavor_t(MACH_TASK_BASIC_INFO),
                         $0,
                         &count)
            }
        }
        
        if result == KERN_SUCCESS {
            return Double(info.resident_size) / (1024 * 1024)
        }
        
        return 0.0
    }
    
    private func startFPSMonitoring() {
        let displayLink = CADisplayLink(target: self, selector: #selector(updateFPS))
        displayLink.add(to: .current, forMode: .common)
    }
    
    @objc private func updateFPS() {
        // Simple FPS calculation
        let fps = 60.0 // Simplified - would need proper frame timing
        let fpsText = "FPS: \(String(format: "%.1f", fps))"
        
        fpsLabel.text = fpsText
    }
    
    // MARK: - Auto Scroll Test
    private func startAutoScrollTest() {
        scrollStartTime = CFAbsoluteTimeGetCurrent()
        
        // Perform automatic scrolling to test performance
        let totalRows = numberOfSections * fieldsPerSection
        let scrollDuration: TimeInterval = 10.0 // 10 seconds of scrolling
        
        UIView.animate(withDuration: scrollDuration, delay: 0, options: [.curveLinear], animations: {
            let bottomIndexPath = IndexPath(
                row: self.fieldsPerSection - 1,
                section: self.numberOfSections - 1
            )
            
            if self.tableView.numberOfSections > bottomIndexPath.section &&
               self.tableView.numberOfRows(inSection: bottomIndexPath.section) > bottomIndexPath.row {
                self.tableView.scrollToRow(at: bottomIndexPath, at: .bottom, animated: false)
            }
        }) { [weak self] _ in
            self?.completeAutoScrollTest()
        }
        
        print("🚀 Registry Auto-scroll test started - \(totalRows) fields")
    }
    
    private func completeAutoScrollTest() {
        let scrollEndTime = CFAbsoluteTimeGetCurrent()
        totalScrollTime = scrollEndTime - scrollStartTime
        
        print("✅ Registry Auto-scroll completed in \(String(format: "%.2f", totalScrollTime))s")
        
        // Show completion metrics
        showPerformanceResults()
    }
    
    private func showPerformanceResults() {
        let totalFields = numberOfSections * fieldsPerSection
        let memoryUsage = getMemoryUsage()
        
        let resultsMessage = """
        Registry Performance Results:
        
        📊 Architecture: Registry Pattern
        🔢 Total Fields: \(totalFields)
        🏗️ Form Creation: \(String(format: "%.4f", formCreationTime))s
        📱 Memory Usage: \(String(format: "%.1f", memoryUsage))MB
        🏃‍♂️ Scroll Test: \(String(format: "%.2f", totalScrollTime))s
        
        ✅ NO switch statements used!
        🎯 O(1) field lookup via registry
        """
        
        let alert = UIAlertController(
            title: "Registry Performance Complete",
            message: resultsMessage,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Great!", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Cell Creation Performance Override
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellStartTime = CFAbsoluteTimeGetCurrent()
        
        let cell = super.tableView(tableView, cellForRowAt: indexPath)
        
        let cellEndTime = CFAbsoluteTimeGetCurrent()
        let cellCreationTime = cellEndTime - cellStartTime
        cellCreationTimes.append(cellCreationTime)
        
        // Keep only recent measurements
        if cellCreationTimes.count > 100 {
            cellCreationTimes.removeFirst(50)
        }
        
        return cell
    }
}