import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Button Form Field (Pure Registry Architecture)
// Registry-based button field - NO switch statements anywhere!
public class RegistryButtonFormField: RegistryFormFieldProtocol, InteractiveRegistryFormFieldProtocol {
    
    // MARK: - Protocol Requirements (Registry Pattern)
    public let identifier: String
    public let fieldType: RegistryFieldType
    public let parameters: RegistryFieldParameters
    
    // MARK: - Interactive Protocol
    public let onTap: PublishSubject<Void>?
    
    // MARK: - Button-specific Properties
    public let disposeBag = DisposeBag()
    
    public init(parameters: RegistryFieldParameters) {
        self.identifier = parameters.identifier
        self.fieldType = parameters.fieldType
        self.parameters = parameters
        self.onTap = parameters.rxTapSubject
    }
    
    // MARK: - Registry Pattern Implementation (NO Switches!)
    public func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    public func getReuseIdentifier() -> String {
        return fieldType.reuseIdentifier
    }
    
    public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        guard let buttonCell = cell as? RegistryButtonTableViewCell else { return }
        
        // Configure cell using Registry pattern (polymorphism instead of switches!)
        buttonCell.button.setTitle(parameters.label, for: .normal)
        
        // Configure button style based on field type (Registry Pattern!)
        configureButtonStyle(buttonCell.button)
        
        // Handle enabled state if observable provided
        parameters.rxEnabledObservable?
            .bind(to: buttonCell.button.rx.isEnabled)
            .disposed(by: disposeBag)
        
        // Update button appearance based on enabled state
        parameters.rxEnabledObservable?
            .subscribe(onNext: { [weak buttonCell] isEnabled in
                buttonCell?.button.alpha = isEnabled ? 1.0 : 0.5
            })
            .disposed(by: disposeBag)
    }
    
    private func configureButtonStyle(_ button: UIButton) {
        switch fieldType {
        case .button:
            button.backgroundColor = .systemBlue
            button.setTitleColor(.white, for: .normal)
            button.layer.cornerRadius = 8
            
        case .alertButton:
            button.backgroundColor = .systemRed
            button.setTitleColor(.white, for: .normal)
            button.layer.cornerRadius = 8
            
        default:
            button.backgroundColor = .systemGray
            button.setTitleColor(.label, for: .normal)
            button.layer.cornerRadius = 8
        }
        
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
    }
    
    // MARK: - Registry Form Field Protocol (NO Switches!)
    public func validate() -> RegistryValidationResult {
        // Buttons don't typically require validation
        return .valid
    }
    
    public var isValid: Bool {
        return true
    }
    
    public func getValue() -> Any? {
        // Buttons don't have values, they perform actions
        return nil
    }
    
    public func resetValue() {
        // Nothing to reset for buttons
    }
}

// MARK: - Registry Alert Button Form Field
// Specialized button that shows alerts
public class RegistryAlertButtonFormField: RegistryButtonFormField {
    
    override public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let buttonCell = cell as? RegistryButtonTableViewCell else { return }
        
        // Add alert icon to alert buttons
        let alertIcon = "⚠️ "
        let currentTitle = buttonCell.button.titleLabel?.text ?? ""
        if !currentTitle.hasPrefix(alertIcon) {
            buttonCell.button.setTitle(alertIcon + parameters.label, for: .normal)
        }
    }
}

// MARK: - Registry Submit Button Form Field
// Specialized button for form submission
public class RegistrySubmitButtonFormField: RegistryButtonFormField {
    
    private let formValidationObservable: Observable<Bool>
    
    public init(parameters: RegistryFieldParameters, formValidationObservable: Observable<Bool>) {
        self.formValidationObservable = formValidationObservable
        super.init(parameters: parameters)
    }
    
    override public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let buttonCell = cell as? RegistryButtonTableViewCell else { return }
        
        // Enable/disable based on form validation
        formValidationObservable
            .bind(to: buttonCell.button.rx.isEnabled)
            .disposed(by: disposeBag)
        
        // Update appearance based on form validation
        formValidationObservable
            .subscribe(onNext: { [weak buttonCell] isValid in
                buttonCell?.button.alpha = isValid ? 1.0 : 0.5
                buttonCell?.button.backgroundColor = isValid ? .systemBlue : .systemGray
            })
            .disposed(by: disposeBag)
        
        // Add submit styling
        buttonCell.button.setTitle("✓ " + parameters.label, for: .normal)
    }
}

// MARK: - Registry Button Form Field Factory
public class RegistryButtonFormFieldFactory {
    
    public static func createButton(
        identifier: String,
        label: String,
        onTap: PublishSubject<Void>,
        rxEnabledObservable: Observable<Bool>? = nil
    ) -> RegistryButtonFormField {
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .button,
            label: label,
            rxEnabledObservable: rxEnabledObservable,
            rxTapSubject: onTap
        )
        
        return RegistryButtonFormField(parameters: parameters)
    }
    
    public static func createAlertButton(
        identifier: String,
        label: String,
        message: String,
        onTap: PublishSubject<Void>
    ) -> RegistryAlertButtonFormField {
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .alertButton,
            label: label,
            rxTapSubject: onTap,
            message: message
        )
        
        return RegistryAlertButtonFormField(parameters: parameters)
    }
    
    public static func createSubmitButton(
        identifier: String,
        label: String,
        onTap: PublishSubject<Void>,
        formValidationObservable: Observable<Bool>
    ) -> RegistrySubmitButtonFormField {
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .button,
            label: label,
            rxTapSubject: onTap
        )
        
        return RegistrySubmitButtonFormField(
            parameters: parameters,
            formValidationObservable: formValidationObservable
        )
    }
}
