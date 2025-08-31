import UIKit
import RxSwift
import RxCocoa
import Foundation

// MARK: - Registry Demo View Controller
// Demonstrates registry-based form with same functionality as switch-based version
class RegistryDemoViewController: RegistryFormViewController {
    
    // MARK: - Lazy Registry (For Performance Measurement)
    private lazy var lazyRegistry: FormFieldRegistry = {
        let startTime = CFAbsoluteTimeGetCurrent()
        print("🚀 Starting Registry Creation...")
        
        // 1. Create and configure registry
        let registry = RegistryConfiguration.configureRegistry()
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let registryTime = endTime - startTime
        print("⏱️ Registry Creation + Configuration: \(String(format: "%.4f", registryTime))s")
        print("📊 Registered Field Types: \(registry.registrationCount())")
        
        return registry
    }()
    
    // MARK: - Lazy Form (Depends on Registry)
    private lazy var lazyForm: RegistryDemoForm = {
        let startTime = CFAbsoluteTimeGetCurrent()
        print("📋 LAZY FORM CREATION: Starting Form Creation...")
        
        // 2. Create form with registry (triggers registry creation)
        print("🏭 Creating RegistryDemoForm with registry")
        let form = RegistryDemoForm(registry: lazyRegistry)
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let formTime = endTime - startTime
        print("⏱️ LAZY FORM CREATION: Form Creation Time: \(String(format: "%.4f", formTime))s")
        print("🎯 LAZY FORM CREATION: Total Fields Created: \(form.totalFieldCount)")
        
        return form
    }()
    
    // MARK: - UI Components
    private var validateButton: UIBarButtonItem!
    private let disposeBag = DisposeBag()
    
    // MARK: - Initialization
    init() {
        // Initialize without registry - will be lazy-loaded
        super.init(registry: FormFieldRegistry()) // Dummy registry, will be replaced
    }
    
    override init(registry: FormFieldRegistry) {
        super.init(registry: registry)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        let totalStartTime = CFAbsoluteTimeGetCurrent()
        print("🎬 CHILD RegistryDemoViewController.viewDidLoad() started")
        print("📊 Current registryForm status BEFORE setting: \(registryForm != nil ? "SET" : "NIL")")
        
        // Lazy loading triggers here - Registry + Form creation with performance measurement
        print("🔧 Setting registry = lazyRegistry")
        registry = lazyRegistry  // Replace dummy registry with configured one
        
        print("📋 Setting registryForm = lazyForm")
        registryForm = lazyForm  // This triggers both registry and form creation
        
        print("📊 registryForm status AFTER setting: \(registryForm != nil ? "SET" : "NIL")")
        
        let totalEndTime = CFAbsoluteTimeGetCurrent()
        let totalTime = totalEndTime - totalStartTime
        print("⏱️ Total Registry Demo Setup Time: \(String(format: "%.4f", totalTime))s")
        print("✅ Registry Demo Ready - NO switch statements used!")
        
        print("🏛️ About to call super.viewDidLoad() - This will trigger PARENT viewDidLoad")
        super.viewDidLoad() // This will call setupRegistryTableView() automatically
        print("🏛️ Returned from super.viewDidLoad()")
        
        print("🎨 Setting up child-specific UI")
        setupBackButton()
        setupValidateButton()
        
        print("✅ CHILD RegistryDemoViewController.viewDidLoad() completed")
    }
    
    // MARK: - UI Setup
    private func setupBackButton() {
        print("🎨 CHILD setupDemoUI() started")
        title = "Registry Demo Form"
        view.backgroundColor = .systemGroupedBackground
        
        // Add back button
        print("🔙 Setting up back button")
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Back",
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        print("✅ CHILD setupDemoUI() completed")
        
        // Add header label
//        let headerView = createHeaderView()
//        tableView.tableHeaderView = headerView
    }
    /*
    private func createHeaderView() -> UIView {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 120))
        headerView.backgroundColor = .clear
        
        let titleLabel = UILabel()
        titleLabel.text = "Registry Pattern Demo"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 24)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Same functionality as switch-based form\nbut NO switch statements! 🎉"
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let architectureLabel = UILabel()
        architectureLabel.text = "Architecture: Registry Pattern"
        architectureLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        architectureLabel.textColor = .systemGreen
        architectureLabel.textAlignment = .center
        architectureLabel.translatesAutoresizingMaskIntoConstraints = false
        
        headerView.addSubview(titleLabel)
        headerView.addSubview(subtitleLabel)
        headerView.addSubview(architectureLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            
            architectureLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 8),
            architectureLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            architectureLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            architectureLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -20)
        ])
        
        return headerView
    }
    */
    private func setupValidateButton() {
        validateButton = UIBarButtonItem(
            title: "Validate",
            style: .done,
            target: nil,
            action: nil
        )
        
        navigationItem.rightBarButtonItem = validateButton
        
        // Bind validation button to validateMe subject
        validateButton.rx.tap
            .bind(to: validateMe)
            .disposed(by: self.disposeBag)
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        print("🔙 Back button tapped - dismissing modal")
        // Since this is presented modally, we need to dismiss instead of pop
        dismiss(animated: true)
    }
}

