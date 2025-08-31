import Foundation

// MARK: - Form Field Type Enum
// Type-safe enum for all supported field types in the registry pattern
public enum FormFieldType: String, CaseIterable, Hashable {
    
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
    
    // MARK: - Cell Class Mapping
    // Maps field types to their corresponding UITableViewCell classes
    public var cellClass: AnyClass {
        switch self {
        case .textField, .emailField, .passwordField, .phoneField:
            return TextFieldTableViewCell.self
            
        case .checkbox:
            return CheckboxTableViewCell.self
            
        case .dropdown, .radioButton:
            return DropdownTableViewCell.self
            
        case .datePicker, .timePicker:
            return DatePickerTableViewCell.self
            
        case .button, .alertButton:
            return ButtonTableViewCell.self
            
        case .label, .header, .banner:
            return LabelTableViewCell.self
            
        case .divider:
            return LabelTableViewCell.self
        }
    }
    
    // MARK: - Reuse Identifier
    // Generates reuse identifier for UITableView cell dequeuing
    public var reuseIdentifier: String {
        return "\(rawValue)Cell"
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
}

