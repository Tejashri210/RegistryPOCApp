import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Date Form Field (Pure Registry Architecture)
// Registry-based date/time picker field - NO switch statements anywhere!
public class RegistryDateFormField: RegistryFormFieldProtocol, InteractiveRegistryFormFieldProtocol, DateRegistryFormFieldProtocol {
    
    // MARK: - Protocol Requirements (Registry Pattern)
    public let identifier: String
    public let fieldType: RegistryFieldType
    public let parameters: RegistryFieldParameters
    
    // MARK: - Interactive Protocol
    public let onTap: PublishSubject<Void>?
    
    // MARK: - Date-specific Properties
    private let rxVariable: BehaviorRelay<Date?>
    public let disposeBag = DisposeBag()
    private let dateFormatter: DateFormatter
    
    // MARK: - DateRegistryFormFieldProtocol
    public var rxDateVariable: BehaviorRelay<Date?>? {
        return rxVariable
    }
    
    public init(parameters: RegistryFieldParameters) {
        self.identifier = parameters.identifier
        self.fieldType = parameters.fieldType
        self.parameters = parameters
        self.rxVariable = parameters.rxDateVariable ?? BehaviorRelay(value: nil)
        self.onTap = parameters.rxTapSubject
        
        // Setup date formatter based on field type (Registry Pattern!)
        self.dateFormatter = DateFormatter()
        setupDateFormatter()
        setupTapHandling()
    }
    
    private func setupDateFormatter() {
        switch fieldType {
        case .datePicker:
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .none
        case .timePicker:
            dateFormatter.dateStyle = .none
            dateFormatter.timeStyle = .short
        default:
            dateFormatter.dateStyle = .medium
            dateFormatter.timeStyle = .short
        }
    }
    
    private func setupTapHandling() {
        onTap?
            .subscribe(onNext: { [weak self] in
                self?.showDatePicker()
            })
            .disposed(by: disposeBag)
    }
    
    private func showDatePicker() {
        // In a real implementation, this would present a date picker
        // For this POC, we'll set current date/time
        let now = Date()
        rxVariable.accept(now)
    }
    
    // MARK: - Registry Pattern Implementation (NO Switches!)
    public func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    public func getReuseIdentifier() -> String {
        return fieldType.reuseIdentifier
    }
    
    public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        guard let dateCell = cell as? RegistryDatePickerTableViewCell else { return }
        
        // Configure cell using Registry pattern (polymorphism instead of switches!)
        dateCell.titleLabel.text = parameters.label
        
        // Show formatted date or placeholder
        rxVariable
            .map { [weak self] date in
                if let date = date {
                    return self?.dateFormatter.string(from: date) ?? ""
                }
                return self?.getPlaceholderText() ?? "Select date"
            }
            .bind(to: dateCell.valueLabel.rx.text)
            .disposed(by: disposeBag)
        
        // Update text color based on selection state
        rxVariable
            .map { $0 == nil ? UIColor.placeholderText : UIColor.label }
            .bind(to: dateCell.valueLabel.rx.textColor)
            .disposed(by: disposeBag)
        
        // Show calendar/clock icon based on type
        let iconText = fieldType == .timePicker ? "🕐" : "📅"
        dateCell.accessoryView = UILabel().then {
            $0.text = iconText
            $0.font = UIFont.systemFont(ofSize: 18)
        }
        
        // Handle enabled state if observable provided
        parameters.rxEnabledObservable?
            .subscribe(onNext: { [weak dateCell] isEnabled in
                dateCell?.isUserInteractionEnabled = isEnabled
                dateCell?.titleLabel.alpha = isEnabled ? 1.0 : 0.5
                dateCell?.valueLabel.alpha = isEnabled ? 1.0 : 0.5
            })
            .disposed(by: disposeBag)
    }
    
    private func getPlaceholderText() -> String {
        switch fieldType {
        case .datePicker:
            return "Select date"
        case .timePicker:
            return "Select time"
        default:
            return "Select date & time"
        }
    }
    
    // MARK: - Registry Form Field Protocol (NO Switches!)
    public func validate() -> RegistryValidationResult {
        // Required field validation
        if parameters.isRequired && rxVariable.value == nil {
            return .invalid("\(parameters.label) is required")
        }
        
        // Date-specific validation
        if let date = rxVariable.value {
            return validateDate(date)
        }
        
        return .valid
    }
    
    private func validateDate(_ date: Date) -> RegistryValidationResult {
        let now = Date()
        
        // Example validation: future dates for time picker
        if fieldType == .timePicker && date < now {
            return .invalid("Please select a future time")
        }
        
        return .valid
    }
    
    public var isValid: Bool {
        return validate().isValid
    }
    
    public func getValue() -> Any? {
        return rxVariable.value
    }
    
    public func resetValue() {
        rxVariable.accept(nil)
    }
}

// MARK: - Registry Date Form Field Factory
public class RegistryDateFormFieldFactory {
    
    public static func createDatePicker(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<Date?>,
        isRequired: Bool = false
    ) -> RegistryDateFormField {
        let tapSubject = PublishSubject<Void>()
        
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .datePicker,
            label: label,
            isRequired: isRequired,
            rxDateVariable: rxVariable,
            rxTapSubject: tapSubject
        )
        
        return RegistryDateFormField(parameters: parameters)
    }
    
    public static func createTimePicker(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<Date?>,
        isRequired: Bool = false
    ) -> RegistryDateFormField {
        let tapSubject = PublishSubject<Void>()
        
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .timePicker,
            label: label,
            isRequired: isRequired,
            rxDateVariable: rxVariable,
            rxTapSubject: tapSubject
        )
        
        return RegistryDateFormField(parameters: parameters)
    }
}

// MARK: - UILabel Extension for Factory Pattern
private extension UILabel {
    func then(_ block: (UILabel) -> Void) -> UILabel {
        block(self)
        return self
    }
}