import UIKit
import RxSwift

// MARK: - Demo Form View Controller
// Concrete implementation showing the existing switch-based architecture in action
class DemoFormViewController: FormViewController {
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        // Initialize the form
        form = SampleRegistrationForm()
        
        // Call super to setup everything
        super.viewDidLoad()
        
        // Additional setup
        setupNavigationBar()
    }
    
    // MARK: - Setup
    private func setupNavigationBar() {
        title = "Registration (Switch-Based)"
        navigationItem.largeTitleDisplayMode = .always
        
        // Add back button (same as Registry version)
        let backButton = UIBarButtonItem(
            title: "Back",
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationItem.leftBarButtonItem = backButton
        
        // Add validate button
        let validateButton = UIBarButtonItem(
            title: "Validate",
            style: .plain,
            target: self,
            action: #selector(validateForm)
        )
        navigationItem.rightBarButtonItem = validateButton
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        print("🔙 Back button tapped - dismissing modal")
        // Since this is presented modally, we need to dismiss instead of pop
        dismiss(animated: true)
    }
    
    @objc private func validateForm() {
        // Trigger validation for all fields
        validateMe.onNext(())
        
        // Show validation result
        let alert = UIAlertController(
            title: "Form Validation",
            message: "Validation triggered for all fields",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}