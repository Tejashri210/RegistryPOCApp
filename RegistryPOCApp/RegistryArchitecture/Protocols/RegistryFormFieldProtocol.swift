import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Form Field Protocol (Pure Registry Architecture)
/// Core protocol that all registry-based form fields must implement
/// This replaces the enum-based approach with protocol-based polymorphism
public protocol RegistryFormFieldProtocol: AnyObject {
    
    // MARK: - Identity
    /// Unique identifier for this field instance
    var identifier: String { get }
    
    /// Type of the field (e.g., .textField, .emailField, .checkbox)
    var fieldType: RegistryFieldType { get }
    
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
    
    /// Reset the field to its default value
    func resetValue()
    
    // MARK: - Registry Validation
    /// Validate the current field value
    /// - Returns: Registry validation result with success/error state
    func validate() -> RegistryValidationResult
    
    /// Check if the field has a valid value
    /// - Returns: true if field value is valid
    var isValid: Bool { get }
}

// MARK: - Registry Default Implementations
public extension RegistryFormFieldProtocol {
    
    /// Default cell class based on registry field type
    func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    /// Default reuse identifier based on registry field type
    func getReuseIdentifier() -> String {
        return fieldType.reuseIdentifier
    }
    
    /// Default validation check based on validation result
    var isValid: Bool {
        return validate().isValid
    }
}

// MARK: - Registry Field Protocol Extensions for Specific Types

/// Protocol for registry fields that handle user interaction
public protocol InteractiveRegistryFormFieldProtocol: RegistryFormFieldProtocol {
    var onTap: PublishSubject<Void>? { get }
}

/// Protocol for registry fields that handle string values
public protocol StringRegistryFormFieldProtocol: RegistryFormFieldProtocol {
    var rxStringVariable: BehaviorRelay<String>? { get }
}

/// Protocol for registry fields that handle boolean values
public protocol BoolRegistryFormFieldProtocol: RegistryFormFieldProtocol {
    var rxBoolVariable: BehaviorRelay<Bool>? { get }
}

/// Protocol for registry fields that handle date values
public protocol DateRegistryFormFieldProtocol: RegistryFormFieldProtocol {
    var rxDateVariable: BehaviorRelay<Date?>? { get }
}

/// Protocol for registry fields that display options
public protocol OptionsRegistryFormFieldProtocol: RegistryFormFieldProtocol {
    var options: [String] { get }
}