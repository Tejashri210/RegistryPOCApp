import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Checkbox Form Field (Pure Registry Architecture)
// Registry-based checkbox field - NO switch statements anywhere!
public class RegistryCheckboxFormField: RegistryFormFieldProtocol, InteractiveRegistryFormFieldProtocol, BoolRegistryFormFieldProtocol {
    
    // MARK: - Protocol Requirements (Registry Pattern)
    public let identifier: String
    public let fieldType: RegistryFieldType
    public let parameters: RegistryFieldParameters
    
    // MARK: - Interactive Protocol
    public let onTap: PublishSubject<Void>?
    
    // MARK: - Checkbox-specific Properties
    private let rxVariable: BehaviorRelay<Bool>
    public let disposeBag = DisposeBag()
    
    // MARK: - BoolRegistryFormFieldProtocol
    public var rxBoolVariable: BehaviorRelay<Bool>? {
        return rxVariable
    }
    
    public init(parameters: RegistryFieldParameters) {
        self.identifier = parameters.identifier
        self.fieldType = parameters.fieldType
        self.parameters = parameters
        self.rxVariable = parameters.rxBoolVariable ?? BehaviorRelay(value: false)
        self.onTap = parameters.rxTapSubject
        
        // Setup tap handling for checkbox toggle
        setupTapHandling()
    }
    
    private func setupTapHandling() {
        onTap?
            .subscribe(onNext: { [weak self] in
                self?.toggleCheckbox()
            })
            .disposed(by: disposeBag)
    }
    
    private func toggleCheckbox() {
        let currentValue = rxVariable.value
        rxVariable.accept(!currentValue)
    }
    
    // MARK: - Registry Pattern Implementation (NO Switches!)
    public func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    public func getReuseIdentifier() -> String {
        return fieldType.reuseIdentifier
    }
    
    public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        guard let checkboxCell = cell as? RegistryCheckboxTableViewCell else { return }
        
        // Configure cell using Registry pattern (polymorphism instead of switches!)
        checkboxCell.titleLabel.text = parameters.label
        
        // Bind RxSwift variables (Registry Pattern with reactive binding!)
        // CRITICAL: Use cell's disposeBag to prevent binding accumulation on cell reuse!
        rxVariable
            .map { $0 ? "☑️" : "☐" }
            .bind(to: checkboxCell.checkmarkLabel.rx.text)
            .disposed(by: checkboxCell.disposeBag)
        
        // Handle enabled state if observable provided
        parameters.rxEnabledObservable?
            .subscribe(onNext: { [weak checkboxCell] isEnabled in
                checkboxCell?.isUserInteractionEnabled = isEnabled
                checkboxCell?.titleLabel.alpha = isEnabled ? 1.0 : 0.5
                checkboxCell?.checkmarkLabel.alpha = isEnabled ? 1.0 : 0.5
            })
            .disposed(by: checkboxCell.disposeBag)
    }
    
    // MARK: - Registry Form Field Protocol (NO Switches!)
    public func validate() -> RegistryValidationResult {
        // Checkbox validation is usually about requiring it to be checked
        if parameters.isRequired && !rxVariable.value {
            return .invalid("\(parameters.label) must be selected")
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
        rxVariable.accept(false)
    }
}

// MARK: - Registry Checkbox Form Field Factory
public class RegistryCheckboxFormFieldFactory {
    
    public static func createCheckbox(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<Bool>,
        rxEnabledObservable: Observable<Bool>? = nil,
        isRequired: Bool = false
    ) -> RegistryCheckboxFormField {
        let tapSubject = PublishSubject<Void>()
        
        let parameters = RegistryFieldParameters(
            identifier: identifier,
            fieldType: .checkbox,
            label: label,
            isRequired: isRequired,
            rxBoolVariable: rxVariable,
            rxEnabledObservable: rxEnabledObservable,
            rxTapSubject: tapSubject
        )
        
        return RegistryCheckboxFormField(parameters: parameters)
    }
    
    public static func createToggleCheckbox(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<Bool>,
        dependsOn enabledObservable: Observable<Bool>
    ) -> RegistryCheckboxFormField {
        return createCheckbox(
            identifier: identifier,
            label: label,
            rxVariable: rxVariable,
            rxEnabledObservable: enabledObservable
        )
    }
}