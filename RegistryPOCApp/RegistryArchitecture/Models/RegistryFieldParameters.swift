import Foundation
import RxSwift
import RxCocoa

// MARK: - Registry Field Parameters (Pure Registry Architecture)
// Configuration parameters for creating registry-based form fields ONLY
public struct RegistryFieldParameters {
    
    // MARK: - Core Properties
    public let identifier: String
    public let fieldType: RegistryFieldType
    public let label: String
    public let placeholder: String?
    public let isRequired: Bool
    public let isEnabled: Bool
    
    // MARK: - RxSwift Observables
    public let rxStringVariable: BehaviorRelay<String>?
    public let rxBoolVariable: BehaviorRelay<Bool>?
    public let rxDateVariable: BehaviorRelay<Date?>?
    public let rxEnabledObservable: Observable<Bool>?
    public let rxTapSubject: PublishSubject<Void>?
    
    // MARK: - Selection Fields
    public let options: [String]?
    
    // MARK: - Display Fields
    public let text: String?
    public let title: String?
    public let subtitle: String?
    public let message: String?
    public let bannerType: RegistryBannerType?
    
    // MARK: - Initialization
    public init(
        identifier: String,
        fieldType: RegistryFieldType,
        label: String,
        placeholder: String? = nil,
        isRequired: Bool = false,
        isEnabled: Bool = true,
        rxStringVariable: BehaviorRelay<String>? = nil,
        rxBoolVariable: BehaviorRelay<Bool>? = nil,
        rxDateVariable: BehaviorRelay<Date?>? = nil,
        rxEnabledObservable: Observable<Bool>? = nil,
        rxTapSubject: PublishSubject<Void>? = nil,
        options: [String]? = nil,
        text: String? = nil,
        title: String? = nil,
        subtitle: String? = nil,
        message: String? = nil,
        bannerType: RegistryBannerType? = nil
    ) {
        self.identifier = identifier
        self.fieldType = fieldType
        self.label = label
        self.placeholder = placeholder
        self.isRequired = isRequired
        self.isEnabled = isEnabled
        self.rxStringVariable = rxStringVariable
        self.rxBoolVariable = rxBoolVariable
        self.rxDateVariable = rxDateVariable
        self.rxEnabledObservable = rxEnabledObservable
        self.rxTapSubject = rxTapSubject
        self.options = options
        self.text = text
        self.title = title
        self.subtitle = subtitle
        self.message = message
        self.bannerType = bannerType
    }
}

// MARK: - Convenience Factory Methods (Pure Registry)
public extension RegistryFieldParameters {
    
    // MARK: - Text Input Fields
    
    static func textField(
        identifier: String,
        label: String,
        placeholder: String? = nil,
        rxVariable: BehaviorRelay<String>,
        isRequired: Bool = false
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .textField,
            label: label,
            placeholder: placeholder,
            isRequired: isRequired,
            rxStringVariable: rxVariable
        )
    }
    
    static func emailField(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<String>,
        isRequired: Bool = false
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .emailField,
            label: label,
            placeholder: "Enter email address",
            isRequired: isRequired,
            rxStringVariable: rxVariable
        )
    }
    
    static func passwordField(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<String>,
        isRequired: Bool = false
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .passwordField,
            label: label,
            placeholder: "Enter password",
            isRequired: isRequired,
            rxStringVariable: rxVariable
        )
    }
    
    static func phoneField(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<String>
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .phoneField,
            label: label,
            placeholder: "Enter phone number",
            rxStringVariable: rxVariable
        )
    }
    
    // MARK: - Selection Fields
    
    static func checkbox(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<Bool>,
        rxEnabledObservable: Observable<Bool>? = nil
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .checkbox,
            label: label,
            rxBoolVariable: rxVariable,
            rxEnabledObservable: rxEnabledObservable
        )
    }
    
    static func dropdown(
        identifier: String,
        label: String,
        options: [String],
        rxVariable: BehaviorRelay<String>
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .dropdown,
            label: label,
            rxStringVariable: rxVariable,
            options: options
        )
    }
    
    static func radioButton(
        identifier: String,
        label: String,
        options: [String],
        rxVariable: BehaviorRelay<String>
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .radioButton,
            label: label,
            rxStringVariable: rxVariable,
            options: options
        )
    }
    
    // MARK: - Date/Time Fields
    
    static func datePicker(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<Date?>
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .datePicker,
            label: label,
            rxDateVariable: rxVariable
        )
    }
    
    static func timePicker(
        identifier: String,
        label: String,
        rxVariable: BehaviorRelay<Date?>
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .timePicker,
            label: label,
            rxDateVariable: rxVariable
        )
    }
    
    // MARK: - Action Fields
    
    static func button(
        identifier: String,
        label: String,
        onTap: PublishSubject<Void>,
        rxEnabledObservable: Observable<Bool>? = nil
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .button,
            label: label,
            rxEnabledObservable: rxEnabledObservable,
            rxTapSubject: onTap
        )
    }
    
    static func alertButton(
        identifier: String,
        label: String,
        message: String,
        onTap: PublishSubject<Void>
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .alertButton,
            label: label,
            rxTapSubject: onTap,
            message: message
        )
    }
    
    // MARK: - Display Fields
    
    static func label(
        identifier: String,
        text: String
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .label,
            label: "",
            text: text
        )
    }
    
    static func header(
        identifier: String,
        title: String,
        subtitle: String? = nil
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .header,
            label: "",
            title: title,
            subtitle: subtitle
        )
    }
    
    static func divider(
        identifier: String
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .divider,
            label: ""
        )
    }
    
    static func banner(
        identifier: String,
        message: String,
        bannerType: RegistryBannerType = .info
    ) -> RegistryFieldParameters {
        return RegistryFieldParameters(
            identifier: identifier,
            fieldType: .banner,
            label: "",
            message: message,
            bannerType: bannerType
        )
    }
}