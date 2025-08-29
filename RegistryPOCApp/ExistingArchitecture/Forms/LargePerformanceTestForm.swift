import UIKit
import RxSwift
import RxCocoa

// MARK: - Large Performance Test Form
// Generates 1000+ fields for performance testing (50 sections × 20+ fields)
class LargePerformanceTestForm: FormType {
    
    // MARK: - FormType Protocol
    let sections: BehaviorRelay<[FormSection]>
    
    // MARK: - Field Storage
    private var textValues: [BehaviorRelay<String>] = []
    private var boolValues: [BehaviorRelay<Bool>] = []
    private var dateValues: [BehaviorRelay<Date?>] = []
    private var dropdownValues: [BehaviorRelay<String>] = []
    private let disposeBag = DisposeBag()
    
    // MARK: - Initialization
    init(numberOfSections: Int = 50, fieldsPerSection: Int = 20) {
        // Initialize sections first with empty array
        self.sections = BehaviorRelay(value: [])
        
        var allSections: [FormSection] = []
        
        // Generate sections
        for sectionIndex in 0..<numberOfSections {
            var sectionItems: [FieldProtocol] = []
            
            // Add header for each section
            sectionItems.append(
                FormField.header(
                    title: "Section \(sectionIndex + 1)",
                    subtitle: "Performance test section with \(fieldsPerSection) fields",
                    identifier: "header_\(sectionIndex)"
                )
            )
            
            // Generate diverse field types for each section
            for fieldIndex in 0..<fieldsPerSection {
                let globalIndex = sectionIndex * fieldsPerSection + fieldIndex
                let field = createField(at: globalIndex, section: sectionIndex, field: fieldIndex)
                sectionItems.append(field)
            }
            
            // Add divider at end of section
            sectionItems.append(
                FormField.divider(identifier: "divider_\(sectionIndex)")
            )
            
            let section = FormSection(
                title: "Section \(sectionIndex + 1)",
                items: sectionItems,
                hasHeader: true,
                hasFooter: false
            )
            
            allSections.append(section)
        }
        
        // Add final action section
        let actionSection = FormSection(
            title: "Actions",
            items: [
                FormField.button(
                    label: "Submit All \(numberOfSections * fieldsPerSection) Fields",
                    onTap: PublishSubject<Void>(),
                    isEnabled: Observable.just(true),
                    identifier: "submit"
                )
            ],
            hasHeader: true
        )
        allSections.append(actionSection)
        
        // Update sections with the generated content
        self.sections.accept(allSections)
        
        print("📊 Performance Test Form Created:")
        print("   - Sections: \(numberOfSections)")
        print("   - Fields per section: \(fieldsPerSection)")
        print("   - Total fields: \(numberOfSections * fieldsPerSection)")
        print("   - Total items (with headers/dividers): \(allSections.reduce(0) { $0 + $1.items.count })")
    }
    
    // MARK: - Field Generation
    private func createField(at globalIndex: Int, section: Int, field: Int) -> FormField {
        // Cycle through different field types for variety
        let fieldType = globalIndex % 15
        
        switch fieldType {
        case 0:
            let textValue = BehaviorRelay<String>(value: "")
            textValues.append(textValue)
            return .textField(
                label: "Text \(globalIndex)",
                placeholder: "Enter text",
                rxVariable: textValue,
                identifier: "text_\(globalIndex)"
            )
            
        case 1:
            let emailValue = BehaviorRelay<String>(value: "")
            textValues.append(emailValue)
            return .emailField(
                label: "Email \(globalIndex)",
                rxVariable: emailValue,
                identifier: "email_\(globalIndex)"
            )
            
        case 2:
            let passwordValue = BehaviorRelay<String>(value: "")
            textValues.append(passwordValue)
            return .passwordField(
                label: "Password \(globalIndex)",
                rxVariable: passwordValue,
                identifier: "password_\(globalIndex)"
            )
            
        case 3:
            let phoneValue = BehaviorRelay<String>(value: "")
            textValues.append(phoneValue)
            return .phoneField(
                label: "Phone \(globalIndex)",
                rxVariable: phoneValue,
                identifier: "phone_\(globalIndex)"
            )
            
        case 4:
            let checkValue = BehaviorRelay<Bool>(value: false)
            boolValues.append(checkValue)
            return .checkbox(
                label: "Checkbox option \(globalIndex)",
                rxVariable: checkValue,
                isEnabled: Observable.just(true),
                identifier: "checkbox_\(globalIndex)"
            )
            
        case 5:
            let dropdownValue = BehaviorRelay<String>(value: "")
            dropdownValues.append(dropdownValue)
            return .dropdown(
                label: "Dropdown \(globalIndex)",
                options: ["Option A", "Option B", "Option C", "Option D"],
                rxVariable: dropdownValue,
                identifier: "dropdown_\(globalIndex)"
            )
            
        case 6:
            let radioValue = BehaviorRelay<String>(value: "")
            dropdownValues.append(radioValue)
            return .radioButton(
                label: "Radio \(globalIndex)",
                options: ["Yes", "No", "Maybe"],
                rxVariable: radioValue,
                identifier: "radio_\(globalIndex)"
            )
            
        case 7:
            let dateValue = BehaviorRelay<Date?>(value: nil)
            dateValues.append(dateValue)
            return .datePicker(
                label: "Date \(globalIndex)",
                rxVariable: dateValue,
                identifier: "date_\(globalIndex)"
            )
            
        case 8:
            let timeValue = BehaviorRelay<Date?>(value: nil)
            dateValues.append(timeValue)
            return .timePicker(
                label: "Time \(globalIndex)",
                rxVariable: timeValue,
                identifier: "time_\(globalIndex)"
            )
            
        case 9:
            return .button(
                label: "Action \(globalIndex)",
                onTap: PublishSubject<Void>(),
                isEnabled: Observable.just(true),
                identifier: "button_\(globalIndex)"
            )
            
        case 10:
            return .label(
                text: "Label field \(globalIndex) with some descriptive text",
                identifier: "label_\(globalIndex)"
            )
            
        case 11:
            return .banner(
                message: "Information banner \(globalIndex): This is a test message for performance measurement",
                type: [.info, .warning, .error, .success][globalIndex % 4],
                identifier: "banner_\(globalIndex)"
            )
            
        case 12:
            let textValue = BehaviorRelay<String>(value: "Default \(globalIndex)")
            textValues.append(textValue)
            return .textField(
                label: "Prefilled \(globalIndex)",
                placeholder: "Already has value",
                rxVariable: textValue,
                identifier: "prefilled_\(globalIndex)"
            )
            
        case 13:
            let checkValue = BehaviorRelay<Bool>(value: true)
            boolValues.append(checkValue)
            return .checkbox(
                label: "Pre-checked \(globalIndex)",
                rxVariable: checkValue,
                isEnabled: Observable.just(globalIndex % 2 == 0),
                identifier: "prechecked_\(globalIndex)"
            )
            
        default:
            return .alertButton(
                label: "Alert \(globalIndex)",
                message: "This is alert message \(globalIndex)",
                onTap: PublishSubject<Void>(),
                identifier: "alert_\(globalIndex)"
            )
        }
    }
    
    // MARK: - Memory Info
    func printMemoryInfo() {
        print("📊 Form Memory Usage:")
        print("   - Text values: \(textValues.count)")
        print("   - Bool values: \(boolValues.count)")
        print("   - Date values: \(dateValues.count)")
        print("   - Dropdown values: \(dropdownValues.count)")
        print("   - Total observables: \(textValues.count + boolValues.count + dateValues.count + dropdownValues.count)")
    }
}