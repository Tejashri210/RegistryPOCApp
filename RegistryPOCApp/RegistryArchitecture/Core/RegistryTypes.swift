import Foundation

// MARK: - Registry Field Types (Pure Registry Architecture)

// MARK: - Registry Field Type Enum
// Type-safe enum for all supported field types in the Registry Pattern
public enum RegistryFieldType: String, CaseIterable, Hashable {
    
    // Text Input Fields
    case textField = "textField"
    case emailField = "emailField"
    case passwordField = "passwordField"
    case phoneField = "phoneField"
    
    // Selection Fields
    case checkbox = "checkbox"
    case dropdown = "dropdown"
    case radioButton = "radioButton"
    
    // Date/Time Fields
    case datePicker = "datePicker"
    case timePicker = "timePicker"
    
    // Action Fields
    case button = "button"
    case alertButton = "alertButton"
    
    // Display Fields
    case label = "label"
    case header = "header"
    case divider = "divider"
    case banner = "banner"
    
    // MARK: - Cell Class Mapping (Registry Pattern)
    // Maps field types to their corresponding UITableViewCell classes
    public var cellClass: AnyClass {
        switch self {
        case .textField, .emailField, .passwordField, .phoneField:
            return RegistryTextFieldTableViewCell.self
            
        case .checkbox:
            return RegistryCheckboxTableViewCell.self
            
        case .dropdown, .radioButton:
            return RegistryDropdownTableViewCell.self
            
        case .datePicker, .timePicker:
            return RegistryDatePickerTableViewCell.self
            
        case .button, .alertButton:
            return RegistryButtonTableViewCell.self
            
        case .label, .header, .banner:
            return RegistryLabelTableViewCell.self
            
        case .divider:
            return RegistryLabelTableViewCell.self
        }
    }
    
    // MARK: - Reuse Identifier (Registry Pattern)
    // Generates reuse identifier for UITableView cell dequeuing
    public var reuseIdentifier: String {
        return "Registry\(rawValue.capitalized)Cell"
    }
    
    // MARK: - Display Name
    // Human-readable name for the field type
    public var displayName: String {
        switch self {
        case .textField: return "Text Field"
        case .emailField: return "Email Field"
        case .passwordField: return "Password Field"
        case .phoneField: return "Phone Field"
        case .checkbox: return "Checkbox"
        case .dropdown: return "Dropdown"
        case .radioButton: return "Radio Button"
        case .datePicker: return "Date Picker"
        case .timePicker: return "Time Picker"
        case .button: return "Button"
        case .alertButton: return "Alert Button"
        case .label: return "Label"
        case .header: return "Header"
        case .divider: return "Divider"
        case .banner: return "Banner"
        }
    }
    
    // MARK: - Field Category
    public var category: RegistryFieldCategory {
        switch self {
        case .textField, .emailField, .passwordField, .phoneField:
            return .textInput
        case .checkbox, .dropdown, .radioButton:
            return .selection
        case .datePicker, .timePicker:
            return .dateTime
        case .button, .alertButton:
            return .action
        case .label, .header, .divider, .banner:
            return .display
        }
    }
}

// MARK: - Registry Field Category
public enum RegistryFieldCategory: String, CaseIterable {
    case textInput = "Text Input"
    case selection = "Selection"
    case dateTime = "Date & Time"
    case action = "Action"
    case display = "Display"
    
    public var emoji: String {
        switch self {
        case .textInput: return "✏️"
        case .selection: return "☑️"
        case .dateTime: return "📅"
        case .action: return "🔘"
        case .display: return "📄"
        }
    }
}

// MARK: - Registry Banner Type
// Supporting enum for banner field configurations in Registry Pattern
public enum RegistryBannerType: String, CaseIterable {
    case info = "info"
    case warning = "warning"
    case error = "error"
    case success = "success"
    
    public var displayName: String {
        return rawValue.capitalized
    }
    
    public var emoji: String {
        switch self {
        case .info: return "ℹ️"
        case .warning: return "⚠️"
        case .error: return "❌"
        case .success: return "✅"
        }
    }
}

// MARK: - Registry Validation Result
// Result of field validation in Registry Pattern
public enum RegistryValidationResult: Equatable {
    case valid
    case invalid(String)
    
    public var isValid: Bool {
        switch self {
        case .valid: return true
        case .invalid: return false
        }
    }
    
    public var errorMessage: String? {
        switch self {
        case .valid: return nil
        case .invalid(let message): return message
        }
    }
    
    // MARK: - Validation Result Helpers
    public static func combine(_ results: [RegistryValidationResult]) -> RegistryValidationResult {
        let errors = results.compactMap { result in
            if case .invalid(let message) = result {
                return message
            }
            return nil
        }
        
        if errors.isEmpty {
            return .valid
        } else {
            return .invalid(errors.joined(separator: ", "))
        }
    }
}

// MARK: - Registry Statistics
// Performance and usage statistics for Registry Pattern
public struct RegistryStatistics {
    public let totalFieldsCreated: Int
    public let fieldTypeDistribution: [RegistryFieldType: Int]
    public let averageCreationTime: TimeInterval
    public let memoryFootprint: Double // in MB
    public let registryLookups: Int
    
    public init(
        totalFieldsCreated: Int,
        fieldTypeDistribution: [RegistryFieldType: Int],
        averageCreationTime: TimeInterval,
        memoryFootprint: Double,
        registryLookups: Int
    ) {
        self.totalFieldsCreated = totalFieldsCreated
        self.fieldTypeDistribution = fieldTypeDistribution
        self.averageCreationTime = averageCreationTime
        self.memoryFootprint = memoryFootprint
        self.registryLookups = registryLookups
    }
    
    // MARK: - Computed Properties
    public var mostUsedFieldType: RegistryFieldType? {
        return fieldTypeDistribution.max(by: { $0.value < $1.value })?.key
    }
    
    public var averageFieldsPerType: Double {
        guard !fieldTypeDistribution.isEmpty else { return 0 }
        return Double(totalFieldsCreated) / Double(fieldTypeDistribution.count)
    }
    
    public var performanceRating: RegistryPerformanceRating {
        switch averageCreationTime {
        case 0..<0.001:
            return .excellent
        case 0.001..<0.005:
            return .good
        case 0.005..<0.01:
            return .average
        default:
            return .poor
        }
    }
}

// MARK: - Registry Performance Rating
public enum RegistryPerformanceRating: String, CaseIterable {
    case excellent = "Excellent"
    case good = "Good"
    case average = "Average"
    case poor = "Poor"
    
    public var emoji: String {
        switch self {
        case .excellent: return "🚀"
        case .good: return "✅"
        case .average: return "⚠️"
        case .poor: return "🐌"
        }
    }
    
    public var color: String {
        switch self {
        case .excellent: return "green"
        case .good: return "blue"
        case .average: return "orange"
        case .poor: return "red"
        }
    }
}