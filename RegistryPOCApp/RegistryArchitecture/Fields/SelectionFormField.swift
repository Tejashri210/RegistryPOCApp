import UIKit
import RxSwift
import RxCocoa

// MARK: - Checkbox Form Field
public class CheckboxFormField: BoolFormFieldBase {
    
    public var rxEnabledObservable: Observable<Bool>?
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.rxEnabledObservable = parameters.rxEnabledObservable
        super.init(parameters: parameters)
        
        // Setup enabled state binding
        setupEnabledBinding()
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let checkboxCell = cell as? RegistryCheckboxTableViewCell else {
            return
        }
        
        // Configure cell with checkbox data
        checkboxCell.titleLabel.text = label
        checkboxCell.checkboxSwitch.isOn = boolValue
        checkboxCell.checkboxSwitch.isEnabled = isEnabled
        
        // Setup two-way RxSwift binding
        setupCheckboxBinding(checkboxCell.checkboxSwitch)
    }
    
    // MARK: - Private Methods
    private func setupCheckboxBinding(_ checkboxSwitch: UISwitch) {
        guard let rxVariable = rxBoolVariable else { return }
        
        // Bind switch to RxVariable (two-way binding)
        checkboxSwitch.rx.isOn
            .bind(to: rxVariable)
            .disposed(by: disposeBag)
        
        rxVariable
            .bind(to: checkboxSwitch.rx.isOn)
            .disposed(by: disposeBag)
        
        // Update internal value when switch changes
        checkboxSwitch.rx.isOn
            .subscribe(onNext: { [weak self] isOn in
                self?.setValue(isOn)
            })
            .disposed(by: disposeBag)
    }
    
    private func setupEnabledBinding() {
        guard let enabledObservable = rxEnabledObservable else { return }
        
        // Bind enabled observable to field state
        enabledObservable
            .subscribe(onNext: { [weak self] enabled in
                self?.isEnabled = enabled
            })
            .disposed(by: disposeBag)
    }
}

// MARK: - Dropdown Form Field
public class DropdownFormField: StringFormFieldBase, OptionsFormFieldProtocol {
    
    public var options: [String]
    public var selectedOption: String? {
        get {
            return stringValue.isEmpty ? nil : stringValue
        }
        set {
            stringValue = newValue ?? ""
        }
    }
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.options = parameters.options ?? []
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let dropdownCell = cell as? RegistryDropdownTableViewCell else {
            return
        }
        
        // Configure cell with dropdown data
        dropdownCell.titleLabel.text = label
        dropdownCell.valueLabel.text = selectedOption ?? "Select option"
        dropdownCell.accessoryType = .disclosureIndicator
        dropdownCell.isUserInteractionEnabled = isEnabled
        
        // Setup dropdown selection handling
        setupDropdownSelection(dropdownCell)
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // First check base validation (required field)
        let baseResult = super.validate()
        if !baseResult.isValid {
            return baseResult
        }
        
        // Dropdown-specific validation: ensure selected value is in options
        if !stringValue.isEmpty && !options.contains(stringValue) {
            return .invalid("Selected value is not valid")
        }
        
        return .valid
    }
    
    // MARK: - Private Methods
    private func setupDropdownSelection(_ cell: RegistryDropdownTableViewCell) {
        // This would typically trigger a picker view or action sheet
        // For now, we'll simulate selection by cycling through options
        cell.tapHandler = { [weak self] in
            self?.cycleToNextOption()
        }
    }
    
    private func cycleToNextOption() {
        guard !options.isEmpty else { return }
        
        if let currentIndex = options.firstIndex(of: stringValue) {
            let nextIndex = (currentIndex + 1) % options.count
            let newValue = options[nextIndex]
            setValue(newValue)
            rxStringVariable?.accept(newValue)
        } else {
            // If no current selection, select first option
            let firstOption = options[0]
            setValue(firstOption)
            rxStringVariable?.accept(firstOption)
        }
    }
}

// MARK: - Radio Button Form Field
public class RadioButtonFormField: StringFormFieldBase, OptionsFormFieldProtocol {
    
    public var options: [String]
    public var selectedOption: String? {
        get {
            return stringValue.isEmpty ? nil : stringValue
        }
        set {
            stringValue = newValue ?? ""
        }
    }
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.options = parameters.options ?? []
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let dropdownCell = cell as? RegistryDropdownTableViewCell else {
            return
        }
        
        // Configure cell with radio button data
        dropdownCell.titleLabel.text = label
        dropdownCell.valueLabel.text = selectedOption ?? "Select option"
        
        // Show radio button style (checkmark for selected)
        if !stringValue.isEmpty {
            dropdownCell.accessoryType = .checkmark
        } else {
            dropdownCell.accessoryType = .none
        }
        
        dropdownCell.isUserInteractionEnabled = isEnabled
        
        // Setup radio button selection handling
        setupRadioButtonSelection(dropdownCell)
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // First check base validation (required field)
        let baseResult = super.validate()
        if !baseResult.isValid {
            return baseResult
        }
        
        // Radio button-specific validation: ensure selected value is in options
        if !stringValue.isEmpty && !options.contains(stringValue) {
            return .invalid("Selected value is not valid")
        }
        
        return .valid
    }
    
    // MARK: - Private Methods
    private func setupRadioButtonSelection(_ cell: RegistryDropdownTableViewCell) {
        // This would typically show a list of radio button options
        // For now, we'll simulate selection by cycling through options
        cell.tapHandler = { [weak self] in
            self?.cycleToNextOption()
        }
    }
    
    private func cycleToNextOption() {
        guard !options.isEmpty else { return }
        
        if let currentIndex = options.firstIndex(of: stringValue) {
            let nextIndex = (currentIndex + 1) % options.count
            let newValue = options[nextIndex]
            setValue(newValue)
            rxStringVariable?.accept(newValue)
        } else {
            // If no current selection, select first option
            let firstOption = options[0]
            setValue(firstOption)
            rxStringVariable?.accept(firstOption)
        }
    }
}