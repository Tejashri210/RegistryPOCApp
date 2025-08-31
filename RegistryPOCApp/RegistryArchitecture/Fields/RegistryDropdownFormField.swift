import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Dropdown Form Field (Pure Registry Architecture)
// Registry-based dropdown/selection field - NO switch statements anywhere!
public class RegistryDropdownFormField: RegistryFormFieldProtocol, InteractiveRegistryFormFieldProtocol, StringRegistryFormFieldProtocol, OptionsRegistryFormFieldProtocol {
    
    // MARK: - Protocol Requirements (Registry Pattern)
    public let identifier: String
    public let fieldType: RegistryFieldType
    public let parameters: RegistryFieldParameters
    
    // MARK: - Interactive Protocol
    public let onTap: PublishSubject<Void>?
    
    // MARK: - Dropdown-specific Properties
    private let rxVariable: BehaviorRelay<String>
    private let optionsArray: [String]
    public let disposeBag = DisposeBag()
    
    // MARK: - StringRegistryFormFieldProtocol
    public var rxStringVariable: BehaviorRelay<String>? {
        return rxVariable
    }
    
    // MARK: - OptionsRegistryFormFieldProtocol
    public var options: [String] {
        return optionsArray
    }
    
    public init(parameters: RegistryFieldParameters) {
        self.identifier = parameters.identifier
        self.fieldType = parameters.fieldType
        self.parameters = parameters
        self.rxVariable = parameters.rxStringVariable ?? BehaviorRelay(value: "")
        self.optionsArray = parameters.options ?? []
        self.onTap = parameters.rxTapSubject
        
        // Setup tap handling for dropdown selection
        setupTapHandling()
    }
    
    private func setupTapHandling() {
        onTap?
            .subscribe(onNext: { [weak self] in
                self?.showDropdownSelection()
            })
            .disposed(by: disposeBag)
    }
    
    private func showDropdownSelection() {
        // In a real implementation, this would present a selection interface
        // For this POC, we'll just cycle through options
        let currentValue = rxVariable.value
        let currentIndex = options.firstIndex(of: currentValue) ?? -1
        let nextIndex = (currentIndex + 1) % options.count
        
        if nextIndex < options.count {
            rxVariable.accept(options[nextIndex])
        }
    }
    
    // MARK: - Registry Pattern Implementation (NO Switches!)
    public func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    public func getReuseIdentifier() -> String {
        return fieldType.reuseIdentifier
    }
    
    public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        guard let dropdownCell = cell as? RegistryDropdownTableViewCell else { return }
        
        // Configure cell using Registry pattern (polymorphism instead of switches!)
        dropdownCell.titleLabel.text = parameters.label
        
        // Show selected value or placeholder
        rxVariable
            .map { [weak self] selectedValue in
                if selectedValue.isEmpty {
                    return self?.parameters.placeholder ?? "Select an option"
                }
                return selectedValue
            }
            .bind(to: dropdownCell.valueLabel.rx.text)
            .disposed(by: disposeBag)
        
        // Update text color based on selection state
        rxVariable
            .map { $0.isEmpty ? UIColor.placeholderText : UIColor.label }
            .bind(to: dropdownCell.valueLabel.rx.textColor)
            .disposed(by: disposeBag)
        
        // Show dropdown arrow
        dropdownCell.accessoryType = .disclosureIndicator
        
        // Handle enabled state if observable provided
        parameters.rxEnabledObservable?
            .subscribe(onNext: { [weak dropdownCell] isEnabled in
                dropdownCell?.isUserInteractionEnabled = isEnabled
                dropdownCell?.titleLabel.alpha = isEnabled ? 1.0 : 0.5
                dropdownCell?.valueLabel.alpha = isEnabled ? 1.0 : 0.5
            })
            .disposed(by: disposeBag)
    }
    
    // MARK: - Registry Form Field Protocol (NO Switches!)
    public func validate() -> RegistryValidationResult {
        let value = rxVariable.value.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Required field validation
        if parameters.isRequired && value.isEmpty {
            return .invalid("\(parameters.label) is required")
        }
        
        // Check if selected value is in options
        if !value.isEmpty && !options.contains(value) {
            return .invalid("Please select a valid option for \(parameters.label)")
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
        rxVariable.accept("")
    }
}

// MARK: - Registry Radio Button Form Field
// Specialized dropdown for single selection (radio button behavior)
public class RegistryRadioButtonFormField: RegistryDropdownFormField {
    
    override public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let dropdownCell = cell as? RegistryDropdownTableViewCell else { return }
        
        // Radio button styling - show selected state with checkmark
        rxStringVariable?
            .map { selectedValue in
                return selectedValue.isEmpty ? "○" : "●"
            }
            .subscribe(onNext: { [weak dropdownCell] (indicator: String) in
                dropdownCell?.accessoryView = UILabel().then {
                    $0.text = indicator
                    $0.font = UIFont.systemFont(ofSize: 18)
                    $0.textColor = .systemBlue
                }
            })
            .disposed(by: disposeBag)
    }
}

// MARK: - Registry Dropdown Form Field Factory
public class RegistryDropdownFormFieldFactory {
    
    public static func createDropdown(
        identifier: String,
        label: String,
        options: [String],
        rxVariable: BehaviorRelay<String>,
        placeholder: String = "Select an option",
        isRequired: Bool = false
    ) -> RegistryDropdownFormField {
        let tapSubject = PublishSubject<Void>()
        
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .dropdown,
            label: label,
            placeholder: placeholder,
            isRequired: isRequired,
            rxStringVariable: rxVariable,
            rxTapSubject: tapSubject,
            options: options
        )
        
        return RegistryDropdownFormField(parameters: parameters)
    }
    
    public static func createRadioButton(
        identifier: String,
        label: String,
        options: [String],
        rxVariable: BehaviorRelay<String>,
        isRequired: Bool = false
    ) -> RegistryRadioButtonFormField {
        let tapSubject = PublishSubject<Void>()
        
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .radioButton,
            label: label,
            isRequired: isRequired,
            rxStringVariable: rxVariable,
            rxTapSubject: tapSubject,
            options: options
        )
        
        return RegistryRadioButtonFormField(parameters: parameters)
    }
}

// MARK: - UILabel Extension for Factory Pattern
private extension UILabel {
    func then(_ block: (UILabel) -> Void) -> UILabel {
        block(self)
        return self
    }
}