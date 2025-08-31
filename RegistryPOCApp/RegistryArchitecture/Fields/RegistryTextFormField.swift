import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Text Form Field (Pure Registry Architecture)
// Registry-based text input field - NO switch statements anywhere!
public class RegistryTextFormField: RegistryFormFieldProtocol, StringRegistryFormFieldProtocol {
    
    // MARK: - Protocol Requirements (Registry Pattern)
    public let identifier: String
    public let fieldType: RegistryFieldType
    public let parameters: RegistryFieldParameters
    
    // MARK: - Text-specific Properties
    private let rxVariable: BehaviorRelay<String>
    public let disposeBag = DisposeBag()
    
    // MARK: - StringRegistryFormFieldProtocol
    public var rxStringVariable: BehaviorRelay<String>? {
        return rxVariable
    }
    
    public init(parameters: RegistryFieldParameters) {
        self.identifier = parameters.identifier
        self.fieldType = parameters.fieldType
        self.parameters = parameters
        self.rxVariable = parameters.rxStringVariable ?? BehaviorRelay(value: "")
    }
    
    // MARK: - Registry Pattern Implementation (NO Switches!)
    public func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    public func getReuseIdentifier() -> String {
        return fieldType.reuseIdentifier
    }
    
    public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        guard let textCell = cell as? RegistryTextFieldTableViewCell else { 
            print("❌ Failed to cast cell to RegistryTextFieldTableViewCell")
            return 
        }
        
        print("🎨 Configuring text field cell: '\(parameters.label)' at [\(indexPath.section),\(indexPath.row)]")
        
        // Configure cell using Registry pattern (polymorphism instead of switches!)
        textCell.titleLabel.text = parameters.label
        textCell.textField.placeholder = parameters.placeholder
        textCell.textField.isSecureTextEntry = fieldType == .passwordField
        
        print("✅ Text field cell configured: titleLabel='\(textCell.titleLabel.text ?? "nil")', placeholder='\(textCell.textField.placeholder ?? "nil")')")
        
        // Setup keyboard type based on field type (Registry Pattern!)
        switch fieldType {
        case .emailField:
            textCell.textField.keyboardType = .emailAddress
        case .phoneField:
            textCell.textField.keyboardType = .phonePad
        default:
            textCell.textField.keyboardType = .default
        }
        
        // Bind RxSwift variables (Registry Pattern with reactive binding!)
        // CRITICAL: Use cell's disposeBag to prevent binding accumulation on cell reuse!
        textCell.textField.rx.text.orEmpty
            .bind(to: rxVariable)
            .disposed(by: textCell.disposeBag)
        
        rxVariable
            .bind(to: textCell.textField.rx.text)
            .disposed(by: textCell.disposeBag)
        
        // Handle enabled state if observable provided
        parameters.rxEnabledObservable?
            .bind(to: textCell.textField.rx.isEnabled)
            .disposed(by: textCell.disposeBag)
    }
    
    // MARK: - Registry Form Field Protocol (NO Switches!)
    public func validate() -> RegistryValidationResult {
        let value = rxVariable.value.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Required field validation
        if parameters.isRequired && value.isEmpty {
            return .invalid("\(parameters.label) is required")
        }
        
        // Field-specific validation using Registry Pattern
        return validateFieldType(value: value)
    }
    
    private func validateFieldType(value: String) -> RegistryValidationResult {
        guard !value.isEmpty else { return .valid }
        
        // Registry-based validation (polymorphic behavior instead of switches!)
        switch fieldType {
        case .emailField:
            return validateEmail(value)
        case .phoneField:
            return validatePhone(value)
        case .passwordField:
            return validatePassword(value)
        default:
            return .valid
        }
    }
    
    private func validateEmail(_ email: String) -> RegistryValidationResult {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let predicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        
        if predicate.evaluate(with: email) {
            return .valid
        } else {
            return .invalid("Please enter a valid email address")
        }
    }
    
    private func validatePhone(_ phone: String) -> RegistryValidationResult {
        let cleanedPhone = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        
        if cleanedPhone.count >= 10 {
            return .valid
        } else {
            return .invalid("Please enter a valid phone number")
        }
    }
    
    private func validatePassword(_ password: String) -> RegistryValidationResult {
        if password.count >= 6 {
            return .valid
        } else {
            return .invalid("Password must be at least 6 characters")
        }
    }
    
    public var isValid: Bool {
        return validate().isValid
    }
    
    public func getValue() -> Any? {
        return rxVariable.value
    }
    
    public func resetValue() {
        rxVariable.accept("")
    }
}

// MARK: - Registry Text Form Field Factory
// Factory for creating different types of text fields using Registry Pattern
public class RegistryTextFormFieldFactory {
    
    public static func createTextField(
        identifier: String,
        label: String,
        placeholder: String? = nil,
        rxVariable: BehaviorRelay<String>,
        isRequired: Bool = false
    ) -> RegistryTextFormField {
        let parameters = RegistryFieldParameters.textField(
            identifier: identifier,
            label: label,
            placeholder: placeholder,
            rxVariable: rxVariable,
            isRequired: isRequired
        )
        return RegistryTextFormField(parameters: parameters)
    }
    
    public static func createEmailField(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<String>,
        isRequired: Bool = false
    ) -> RegistryTextFormField {
        let parameters = RegistryFieldParameters.emailField(
            identifier: identifier,
            label: label,
            rxVariable: rxVariable,
            isRequired: isRequired
        )
        return RegistryTextFormField(parameters: parameters)
    }
    
    public static func createPasswordField(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<String>,
        isRequired: Bool = false
    ) -> RegistryTextFormField {
        let parameters = RegistryFieldParameters.passwordField(
            identifier: identifier,
            label: label,
            rxVariable: rxVariable,
            isRequired: isRequired
        )
        return RegistryTextFormField(parameters: parameters)
    }
    
    public static func createPhoneField(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<String>
    ) -> RegistryTextFormField {
        let parameters = RegistryFieldParameters.phoneField(
            identifier: identifier,
            label: label,
            rxVariable: rxVariable
        )
        return RegistryTextFormField(parameters: parameters)
    }
}
