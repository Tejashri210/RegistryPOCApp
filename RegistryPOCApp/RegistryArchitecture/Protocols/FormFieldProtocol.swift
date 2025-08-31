import UIKit
import RxSwift
import RxCocoa


// MARK: - Form Field Protocol
/// Core protocol that all registry-based form fields must implement
/// This replaces the enum-based approach with protocol-based polymorphism
public protocol FormFieldProtocol: AnyObject {
    
    // MARK: - Identity
    /// Unique identifier for this field instance
    var identifier: String { get }
    
    /// Type of the field (e.g., .textField, .emailField, .checkbox)
    var fieldType: RegistryFieldType { get }
    
    // MARK: - Configuration
    /// Label displayed for the field
    var label: String { get set }
    
    /// Placeholder text (if applicable)
    var placeholder: String? { get set }
    
    /// Whether the field is required for form submission
    var isRequired: Bool { get set }
    
    /// Whether the field is enabled for user interaction
    var isEnabled: Bool { get set }
    
    // MARK: - Cell Management
    /// Configure a UITableViewCell for this field
    /// - Parameters:
    ///   - cell: The cell to configure
    ///   - indexPath: The index path in the table view
    func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath)
    
    /// Get the cell class for this field type
    /// - Returns: UITableViewCell subclass
    func getCellClass() -> AnyClass
    
    /// Get the reuse identifier for cell dequeuing
    /// - Returns: Reuse identifier string
    func getReuseIdentifier() -> String
    
    // MARK: - Value Management
    /// Get the current value of the field
    /// - Returns: Current field value (type varies by field)
    func getValue() -> Any?
    
    /// Set the value of the field
    /// - Parameter value: New value to set
    func setValue(_ value: Any?)
    
    /// Reset the field to its default value
    func resetValue()
    
    // MARK: - Validation
    /// Validate the current field value
    /// - Returns: Validation result with success/error state
    func validate() -> RegistryValidationResult
    
    /// Check if the field has a valid value
    /// - Returns: true if field value is valid
    var isValid: Bool { get }
    
    // MARK: - RxSwift Integration
    /// Dispose bag for RxSwift subscriptions
    var disposeBag: DisposeBag { get }
    
    /// Setup RxSwift bindings and subscriptions
    func setupRxBindings()
    
    /// Clean up RxSwift subscriptions
    func cleanupRxBindings()
}

// MARK: - Default Implementations
public extension FormFieldProtocol {
    
    /// Default cell class based on field type
    func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    /// Default reuse identifier based on field type and identifier
    func getReuseIdentifier() -> String {
        return "\(fieldType.reuseIdentifier)_\(identifier)"
    }
    
    /// Default validation check based on validation result
    var isValid: Bool {
        return validate().isValid
    }
    
    /// Default reset implementation (override for custom behavior)
    func resetValue() {
        setValue(nil)
    }
}

// MARK: - Field Protocol Extensions for Specific Types

/// Protocol for fields that handle string values
public protocol StringFormFieldProtocol: RegistryFormFieldProtocol {
    var stringValue: String { get set }
    var rxStringVariable: BehaviorRelay<String>? { get }
}

/// Protocol for fields that handle boolean values
public protocol BoolFormFieldProtocol: RegistryFormFieldProtocol {
    var boolValue: Bool { get set }
    var rxBoolVariable: BehaviorRelay<Bool>? { get }
}

/// Protocol for fields that handle date values
public protocol DateFormFieldProtocol: RegistryFormFieldProtocol {
    var dateValue: Date? { get set }
    var rxDateVariable: BehaviorRelay<Date?>? { get }
}

/// Protocol for fields that handle user interaction
public protocol InteractiveFormFieldProtocol: RegistryFormFieldProtocol {
    var onTap: PublishSubject<Void>? { get }
    var isEnabledObservable: Observable<Bool>? { get }
}

/// Protocol for fields that display options  
public protocol OptionsFormFieldProtocol: RegistryFormFieldProtocol {
    var options: [String] { get set }
    var selectedOption: String? { get set }
}