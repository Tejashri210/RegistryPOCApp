import UIKit

// MARK: - Architecture Toggle View Controller
// Simple view controller to choose between Registry and Existing architectures
class ArchitectureToggleViewController: UIViewController {
    
    // MARK: - UI Elements
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let existingArchButton = UIButton(type: .system)
    private let registryArchButton = UIButton(type: .system)
    private let performanceButton = UIButton(type: .system)
    private let stackView = UIStackView()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Form Architecture Demo"
        
        // Configure title label
        titleLabel.text = "Form Architecture Comparison"
        titleLabel.font = .boldSystemFont(ofSize: 24)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        
        // Configure description label
        descriptionLabel.text = "Choose an architecture to explore:\n\n• Existing Architecture: Traditional switch-based approach\n• Registry Architecture: Modern registry pattern with no switches"
        descriptionLabel.font = .systemFont(ofSize: 16)
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0
        
        // Configure buttons
        configureButton(existingArchButton, title: "Existing Architecture Demo", color: .systemBlue)
        configureButton(registryArchButton, title: "Registry Architecture Demo", color: .systemGreen)
        configureButton(performanceButton, title: "Performance Comparison", color: .systemOrange)
        
        // Configure stack view
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.spacing = 20
        
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(descriptionLabel)
        stackView.addArrangedSubview(existingArchButton)
        stackView.addArrangedSubview(registryArchButton)
        stackView.addArrangedSubview(performanceButton)
        
        // Layout
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 40),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    private func configureButton(_ button: UIButton, title: String, color: UIColor) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        button.backgroundColor = color
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.contentEdgeInsets = UIEdgeInsets(top: 16, left: 24, bottom: 16, right: 24)
    }
    
    // MARK: - Actions
    private func setupActions() {
        existingArchButton.addTarget(self, action: #selector(showExistingArchitecture), for: .touchUpInside)
        registryArchButton.addTarget(self, action: #selector(showRegistryArchitecture), for: .touchUpInside)
        performanceButton.addTarget(self, action: #selector(showPerformanceComparison), for: .touchUpInside)
    }
    
    @objc private func showExistingArchitecture() {
        let demoVC = DemoFormViewController()
        let navVC = UINavigationController(rootViewController: demoVC)
        navVC.modalPresentationStyle = .fullScreen
        present(navVC, animated: true)
    }
    
    @objc private func showRegistryArchitecture() {
        // Create demo VC without registry (will be lazy-loaded for performance measurement)
        let demoVC = RegistryDemoViewController()
        let navVC = UINavigationController(rootViewController: demoVC)
        navVC.modalPresentationStyle = .fullScreen
        present(navVC, animated: true)
    }
    
    @objc private func showPerformanceComparison() {
        let alert = UIAlertController(
            title: "Performance Test",
            message: "Choose which architecture to performance test:",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Existing Architecture", style: .default) { _ in
            let performanceVC = PerformanceTestViewController()
            let navVC = UINavigationController(rootViewController: performanceVC)
            navVC.modalPresentationStyle = .fullScreen
            self.present(navVC, animated: true)
        })
        
        alert.addAction(UIAlertAction(title: "Registry Architecture", style: .default) { _ in
            let registry = FormFieldRegistry()
            let performanceVC = RegistryPerformanceTestViewController(registry: registry)
            let navVC = UINavigationController(rootViewController: performanceVC)
            navVC.modalPresentationStyle = .fullScreen
            self.present(navVC, animated: true)
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
}