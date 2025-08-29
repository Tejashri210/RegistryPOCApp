import UIKit
import RxSwift
import RxCocoa

// MARK: - Form Field Enum (Simplified - 15 representative types)
// This demonstrates the switch-based architecture problem
public enum FormField: FieldProtocol {
    
    // Text Input Fields
    case textField(label: String, placeholder: String, rxVariable: BehaviorRelay<String>, identifier: String)
    case emailField(label: String, rxVariable: BehaviorRelay<String>, identifier: String)
    case passwordField(label: String, rxVariable: BehaviorRelay<String>, identifier: String)
    case phoneField(label: String, rxVariable: BehaviorRelay<String>, identifier: String)
    
    // Selection Fields
    case checkbox(label: String, rxVariable: BehaviorRelay<Bool>, isEnabled: Observable<Bool>, identifier: String)
    case dropdown(label: String, options: [String], rxVariable: BehaviorRelay<String>, identifier: String)
    case radioButton(label: String, options: [String], rxVariable: BehaviorRelay<String>, identifier: String)
    
    // Date/Time Fields
    case datePicker(label: String, rxVariable: BehaviorRelay<Date?>, identifier: String)
    case timePicker(label: String, rxVariable: BehaviorRelay<Date?>, identifier: String)
    
    // Action Fields
    case button(label: String, onTap: PublishSubject<Void>, isEnabled: Observable<Bool>, identifier: String)
    case alertButton(label: String, message: String, onTap: PublishSubject<Void>, identifier: String)
    
    // Display Fields
    case label(text: String, identifier: String)
    case header(title: String, subtitle: String?, identifier: String)
    case divider(identifier: String)
    case banner(message: String, type: BannerType, identifier: String)
    
    // MARK: - FieldProtocol Implementation
    
    public func className() -> String {
        return "\(self.klass())"
    }
    
    // MARK: - Massive Switch #1: Cell Class Mapping
    public func klass() -> AnyClass {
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
            
        case .label, .header:
            return LabelTableViewCell.self
            
        case .divider:
            return DividerTableViewCell.self
            
        case .banner:
            return BannerTableViewCell.self
        }
    }
    
    public func reuseIdentifier(at indexPath: IndexPath) -> String {
        return "\(klass())_\(fieldIdentifier ?? "")"
    }
    
    // MARK: - Massive Switch #2: Parameter Extraction
    public func getParameters() -> FormFieldParameters {
        switch self {
        case .textField(let label, let placeholder, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                placeholder: placeholder,
                textValue: rxVariable
            )
            
        case .emailField(let label, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                placeholder: "Enter email",
                textValue: rxVariable
            )
            
        case .passwordField(let label, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                placeholder: "Enter password",
                textValue: rxVariable
            )
            
        case .phoneField(let label, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                placeholder: "Enter phone number",
                textValue: rxVariable
            )
            
        case .checkbox(let label, let rxVariable, let isEnabled, _):
            return FormFieldParameters(
                titleString: label,
                rxVariable: rxVariable,
                isEnabled: isEnabled
            )
            
        case .dropdown(let label, let options, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                selectedValue: rxVariable,
                options: options
            )
            
        case .radioButton(let label, let options, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                selectedValue: rxVariable,
                options: options
            )
            
        case .datePicker(let label, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                dateValue: rxVariable
            )
            
        case .timePicker(let label, let rxVariable, _):
            return FormFieldParameters(
                titleString: label,
                dateValue: rxVariable
            )
            
        case .button(let label, let onTap, let isEnabled, _):
            return FormFieldParameters(
                titleString: label,
                isEnabled: isEnabled,
                onTap: onTap
            )
            
        case .alertButton(let label, _, let onTap, _):
            return FormFieldParameters(
                titleString: label,
                onTap: onTap
            )
            
        case .label(let text, _):
            return FormFieldParameters(titleString: text)
            
        case .header(let title, let subtitle, _):
            return FormFieldParameters(
                titleString: title,
                subTitleString: subtitle
            )
            
        case .divider:
            return FormFieldParameters()
            
        case .banner(let message, _, _):
            return FormFieldParameters(titleString: message)
        }
    }
    
    public func getFormField() -> FormField? {
        return self
    }
    
    // MARK: - Massive Switch #3: Field Identifier
    public var fieldIdentifier: String? {
        switch self {
        case .textField(_, _, _, let id),
             .emailField(_, _, let id),
             .passwordField(_, _, let id),
             .phoneField(_, _, let id),
             .checkbox(_, _, _, let id),
             .dropdown(_, _, _, let id),
             .radioButton(_, _, _, let id),
             .datePicker(_, _, let id),
             .timePicker(_, _, let id),
             .button(_, _, _, let id),
             .alertButton(_, _, _, let id),
             .label(_, let id),
             .header(_, _, let id),
             .divider(let id),
             .banner(_, _, let id):
            return id
        }
    }
}

// MARK: - Supporting Types
public enum BannerType {
    case info
    case warning
    case error
    case success
}

// NOTE: Problems demonstrated:
// 1. Three massive switch statements (klass, getParameters, fieldIdentifier)
// 2. Adding a new field type requires modifying ALL switches
// 3. File becomes huge with 110+ field types
// 4. Violates Open-Closed Principle
// 5. Merge conflict nightmare for teams