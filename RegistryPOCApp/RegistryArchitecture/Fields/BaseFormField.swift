import UIKit
import RxSwift
import RxCocoa

// MARK: - Base Form Field
// Abstract base class for all registry-based form fields
// Provides common functionality and eliminates code duplication
open class BaseFormField: RegistryFormFieldProtocol {
    
    // MARK: - RegistryFormFieldProtocol Implementation
    public let identifier: String
    public let fieldType: RegistryFieldType
    public var label: String
    public var placeholder: String?
    public var isRequired: Bool
    public var isEnabled: Bool
    
    // MARK: - RxSwift Support
    public let disposeBag = DisposeBag()
    
    // MARK: - Private Properties
    private var _value: Any?
    
    // MARK: - Initialization
    public init(parameters: RegistryFieldParameters) {
        self.identifier = parameters.identifier
        self.fieldType = parameters.fieldType
        self.label = parameters.label
        self.placeholder = parameters.placeholder
        self.isRequired = parameters.isRequired
        self.isEnabled = parameters.isEnabled
        
        // Setup initial value based on field type
        setupInitialValue(from: parameters)
        
        // Setup RxSwift bindings
        setupRxBindings()
    }
    
    // MARK: - Value Management
    open func getValue() -> Any? {
        return _value
    }
    
    open func setValue(_ value: Any?) {
        _value = value
        // Subclasses should override to handle specific value types
    }
    
    open func resetValue() {
        setValue(getDefaultValue())
    }
    
    // MARK: - Validation
    open func validate() -> RegistryValidationResult {
        // Base validation: check required fields
        if isRequired && (getValue() == nil || isValueEmpty()) {
            return .invalid("\(label) is required")
        }
        
        // Subclasses should override for specific validation
        return .valid
    }
    
    // MARK: - Cell Configuration
    open func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        // Base cell configuration - subclasses should override
        cell.textLabel?.text = label
        cell.selectionStyle = .none
        
        // Configure enabled state
        cell.isUserInteractionEnabled = isEnabled
        cell.alpha = isEnabled ? 1.0 : 0.6
    }
    
    // MARK: - RxSwift Binding
    open func setupRxBindings() {
        // Subclasses should override to setup specific RxSwift bindings
    }
    
    open func cleanupRxBindings() {
        // Dispose bag automatically cleans up subscriptions
    }
    
    // MARK: - Protected Methods (for subclasses)
    
    /// Setup initial value from parameters
    func setupInitialValue(from parameters: RegistryFieldParameters) {
        // Subclasses should override to extract appropriate value from parameters
    }
    
    /// Get default value for field type
    func getDefaultValue() -> Any? {
        switch fieldType {
        case .textField, .emailField, .passwordField, .phoneField:
            return ""
        case .checkbox:
            return false
        case .datePicker, .timePicker:
            return nil
        case .dropdown, .radioButton:
            return nil
        case .button, .alertButton, .label, .header, .divider, .banner:
            return nil
        }
    }
    
    /// Check if current value is considered empty
    func isValueEmpty() -> Bool {
        guard let value = getValue() else { return true }
        
        if let stringValue = value as? String {
            return stringValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        
        return false
    }
    
    // MARK: - Debugging Support
    public var debugDescription: String {
        return "\(type(of: self))(identifier: \(identifier), label: \(label), value: \(getValue() ?? "nil"))"
    }
}

// MARK: - Base Field Extensions

// MARK: - String Form Field Base
open class StringFormFieldBase: BaseFormField, StringRegistryFormFieldProtocol {
    
    public var rxStringVariable: BehaviorRelay<String>?
    
    public var stringValue: String {
        get {
            return (getValue() as? String) ?? ""
        }
        set {
            setValue(newValue)
        }
    }
    
    override func setupInitialValue(from parameters: RegistryFieldParameters) {
        self.rxStringVariable = parameters.rxStringVariable
        
        // Set initial value from RxVariable if available
        if let rxVariable = rxStringVariable {
            setValue(rxVariable.value)
        } else {
            setValue("")
        }
    }
    
    override open func setupRxBindings() {
        super.setupRxBindings()
        
        // Bind to RxSwift variable if provided
        if let rxVariable = rxStringVariable {
            // Two-way binding: field value changes update the RxVariable
            // This would typically be set up in cell configuration
        }
    }
}

// MARK: - Bool Form Field Base
open class BoolFormFieldBase: BaseFormField, BoolRegistryFormFieldProtocol {
    
    public var rxBoolVariable: BehaviorRelay<Bool>?
    
    public var boolValue: Bool {
        get {
            return (getValue() as? Bool) ?? false
        }
        set {
            setValue(newValue)
        }
    }
    
    override func setupInitialValue(from parameters: RegistryFieldParameters) {
        self.rxBoolVariable = parameters.rxBoolVariable
        
        // Set initial value from RxVariable if available
        if let rxVariable = rxBoolVariable {
            setValue(rxVariable.value)
        } else {
            setValue(false)
        }
    }
    
    override open func setupRxBindings() {
        super.setupRxBindings()
        
        // Bind to RxSwift variable if provided
        if let rxVariable = rxBoolVariable {
            // Two-way binding setup
        }
    }
}

// MARK: - Date Form Field Base
open class DateFormFieldBase: BaseFormField, DateRegistryFormFieldProtocol {
    
    public var rxDateVariable: BehaviorRelay<Date?>?
    
    public var dateValue: Date? {
        get {
            return getValue() as? Date
        }
        set {
            setValue(newValue)
        }
    }
    
    override func setupInitialValue(from parameters: RegistryFieldParameters) {
        self.rxDateVariable = parameters.rxDateVariable
        
        // Set initial value from RxVariable if available
        if let rxVariable = rxDateVariable {
            setValue(rxVariable.value)
        } else {
            setValue(nil)
        }
    }
    
    override open func setupRxBindings() {
        super.setupRxBindings()
        
        // Bind to RxSwift variable if provided
        if let rxVariable = rxDateVariable {
            // Two-way binding setup
        }
    }
}