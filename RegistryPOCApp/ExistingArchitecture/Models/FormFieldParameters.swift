import UIKit
import RxSwift
import RxCocoa

// MARK: - Form Field Parameters (Simplified from existing)
public struct FormFieldParameters {
    
    public let titleString: String
    public let subTitleString: String?
    public let placeholder: String?
    public let rxVariable: BehaviorRelay<Bool>
    public let isEnabled: Observable<Bool>
    public let onTap: PublishSubject<Void>
    
    // Additional parameters for different field types
    public let textValue: BehaviorRelay<String>?
    public let dateValue: BehaviorRelay<Date?>?
    public let selectedValue: BehaviorRelay<String>?
    public let options: [String]?
    
    public init(
        titleString: String = "",
        subTitleString: String? = nil,
        placeholder: String? = nil,
        rxVariable: BehaviorRelay<Bool> = BehaviorRelay(value: false),
        isEnabled: Observable<Bool> = Observable.just(true),
        onTap: PublishSubject<Void> = PublishSubject<Void>(),
        textValue: BehaviorRelay<String>? = nil,
        dateValue: BehaviorRelay<Date?>? = nil,
        selectedValue: BehaviorRelay<String>? = nil,
        options: [String]? = nil
    ) {
        self.titleString = titleString
        self.subTitleString = subTitleString
        self.placeholder = placeholder
        self.rxVariable = rxVariable
        self.isEnabled = isEnabled
        self.onTap = onTap
        self.textValue = textValue
        self.dateValue = dateValue
        self.selectedValue = selectedValue
        self.options = options
    }
}