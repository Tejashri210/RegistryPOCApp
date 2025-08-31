import Foundation
import RxSwift
import RxCocoa

/*
// MARK: - Registry Sample Form (Pure Registry Architecture)
// Sample form using pure Registry Pattern - NO switch statements anywhere!
public class RegistrySampleForm: RegistryFormType {
    
    public let sections: BehaviorRelay<[RegistryFormSection]>
    
    // MARK: - Form Data (RxSwift Variables)
    private let firstName = BehaviorRelay<String>(value: "")
    private let lastName = BehaviorRelay<String>(value: "")
    private let email = BehaviorRelay<String>(value: "")
    private let phone = BehaviorRelay<String>(value: "")
    private let password = BehaviorRelay<String>(value: "")
    private let agreeToTerms = BehaviorRelay<Bool>(value: false)
    private let newsletter = BehaviorRelay<Bool>(value: false)
    private let country = BehaviorRelay<String>(value: "")
    private let birthDate = BehaviorRelay<Date?>(value: nil)
    private let appointmentTime = BehaviorRelay<Date?>(value: nil)
    private let priority = BehaviorRelay<String>(value: "")
    
    // Action subjects
    private let submitTap = PublishSubject<Void>()
    private let resetTap = PublishSubject<Void>()
    private let helpTap = PublishSubject<Void>()
    
    private let disposeBag = DisposeBag()
    
    public init() {
        self.sections = BehaviorRelay(value: [])
        
        let formSections = self.createRegistryFormSections()
        self.sections.accept(formSections)
        
        setupFormBindings()
    }
    
    private func setupFormBindings() {
        // Handle form actions
        submitTap
            .subscribe(onNext: { [weak self] in
                self?.handleSubmit()
            })
            .disposed(by: disposeBag)
        
        resetTap
            .subscribe(onNext: { [weak self] in
                self?.handleReset()
            })
            .disposed(by: disposeBag)
        
        helpTap
            .subscribe(onNext: { [weak self] in
                self?.handleHelp()
            })
            .disposed(by: disposeBag)
    }
    
    // MARK: - Registry Form Section Creation (NO Switches!)
    
    private func createRegistryFormSections() -> [RegistryFormSection] {
        return [
            createWelcomeSection(),
            createPersonalInfoSection(),
            createContactSection(),
            createSecuritySection(),
            createPreferencesSection(),
            createSchedulingSection(),
            createSettingsSection(),
            createActionsSection()
        ]
    }
    
    private func createWelcomeSection() -> RegistryFormSection {
        let fields: [RegistryFormFieldProtocol] = [
            RegistryDisplayFormFieldFactory.createHeader(
                identifier: "welcome_header",
                title: "Registry Pattern Demo",
                subtitle: "Experience the power of O(1) field lookup!"
            ),
            RegistryDisplayFormFieldFactory.createInfoBanner(
                identifier: "info_banner",
                message: "This form is built using the Registry Pattern - no switch statements anywhere! 🚀"
            )
        ]
        
        return RegistryFormSection(items: fields)
    }
    
    private func createPersonalInfoSection() -> RegistryFormSection {
        let fields: [RegistryFormFieldProtocol] = [
            RegistryDisplayFormFieldFactory.createHeader(
                identifier: "personal_header",
                title: "Personal Information"
            ),
            RegistryTextFormFieldFactory.createTextField(
                identifier: "first_name",
                label: "First Name",
                placeholder: "Enter your first name",
                rxVariable: firstName,
                isRequired: true
            ),
            RegistryTextFormFieldFactory.createTextField(
                identifier: "last_name",
                label: "Last Name",
                placeholder: "Enter your last name",
                rxVariable: lastName,
                isRequired: true
            ),
            RegistryDateFormFieldFactory.createDatePicker(
                identifier: "birth_date",
                label: "Date of Birth",
                rxVariable: birthDate
            )
        ]
        
        return RegistryFormSection(
            title: "Personal Information",
            items: fields,
            footerTitle: "This information helps us personalize your experience"
        )
    }
    
    private func createContactSection() -> RegistryFormSection {
        let fields: [RegistryFormFieldProtocol] = [
            RegistryTextFormFieldFactory.createEmailField(
                identifier: "email",
                label: "Email Address",
                rxVariable: email,
                isRequired: true
            ),
            RegistryTextFormFieldFactory.createPhoneField(
                identifier: "phone",
                label: "Phone Number",
                rxVariable: phone
            ),
            RegistryDropdownFormFieldFactory.createDropdown(
                identifier: "country",
                label: "Country",
                options: ["United States", "Canada", "United Kingdom", "Australia", "Germany", "France", "Japan", "Brazil"],
                rxVariable: country,
                placeholder: "Select your country",
                isRequired: true
            )
        ]
        
        return RegistryFormSection(
            title: "Contact Information",
            items: fields,
            footerTitle: "We'll use this to send important updates"
        )
    }
    
    private func createSecuritySection() -> RegistryFormSection {
        let fields: [RegistryFormFieldProtocol] = [
            RegistryDisplayFormFieldFactory.createWarningBanner(
                identifier: "security_warning",
                message: "Please choose a strong password with at least 6 characters"
            ),
            RegistryTextFormFieldFactory.createPasswordField(
                identifier: "password",
                label: "Password",
                rxVariable: password,
                isRequired: true
            )
        ]
        
        return RegistryFormSection(
            title: "Security",
            items: fields
        )
    }
    
    private func createPreferencesSection() -> RegistryFormSection {
        let fields: [RegistryFormFieldProtocol] = [
            RegistryCheckboxFormFieldFactory.createCheckbox(
                identifier: "newsletter",
                label: "Subscribe to newsletter",
                rxVariable: newsletter
            ),
            RegistryCheckboxFormFieldFactory.createCheckbox(
                identifier: "agree_terms",
                label: "I agree to the Terms and Conditions",
                rxVariable: agreeToTerms,
                isRequired: true
            ),
            RegistryDropdownFormFieldFactory.createRadioButton(
                identifier: "priority",
                label: "Account Priority",
                options: ["Standard", "Premium", "Enterprise"],
                rxVariable: priority
            )
        ]
        
        return RegistryFormSection(
            title: "Preferences",
            items: fields,
            footerTitle: "These settings can be changed later in your account"
        )
    }
    
    private func createSchedulingSection() -> RegistryFormSection {
        let fields: [RegistryFormFieldProtocol] = [
            RegistryDisplayFormFieldFactory.createLabel(
                identifier: "schedule_info",
                text: "Schedule an optional consultation call with our team"
            ),
            RegistryDateFormFieldFactory.createTimePicker(
                identifier: "appointment_time",
                label: "Preferred Time",
                rxVariable: appointmentTime
            )
        ]
        
        return RegistryFormSection(
            title: "Scheduling (Optional)",
            items: fields
        )
    }
    
    private func createSettingsSection() -> RegistryFormSection {
        let fields: [RegistryFormFieldProtocol] = [
            RegistryDisplayFormFieldFactory.createDivider(identifier: "settings_divider"),
            RegistryDisplayFormFieldFactory.createLabel(
                identifier: "settings_info",
                text: "Additional options and settings"
            ),
            RegistryDisplayFormFieldFactory.createSuccessBanner(
                identifier: "success_banner",
                message: "All your data is encrypted and secure! 🔒"
            )
        ]
        
        return RegistryFormSection(
            title: "Settings",
            items: fields
        )
    }
    
    private func createActionsSection() -> RegistryFormSection {
        // Create form validation observable
        let formValidation = Observable.combineLatest(
            firstName.map { !$0.isEmpty },
            lastName.map { !$0.isEmpty },
            email.map { !$0.isEmpty },
            agreeToTerms
        ) { firstName, lastName, email, terms in
            return firstName && lastName && email && terms
        }
        
        let fields: [RegistryFormFieldProtocol] = [
            RegistryDisplayFormFieldFactory.createDivider(identifier: "actions_divider"),
            RegistryButtonFormFieldFactory.createSubmitButton(
                identifier: "submit",
                label: "Create Account",
                onTap: submitTap,
                formValidationObservable: formValidation
            ),
            RegistryButtonFormFieldFactory.createButton(
                identifier: "reset",
                label: "Reset Form",
                onTap: resetTap
            ),
            RegistryButtonFormFieldFactory.createAlertButton(
                identifier: "help",
                label: "Need Help?",
                message: "Contact our support team for assistance",
                onTap: helpTap
            )
        ]
        
        return RegistryFormSection(items: fields)
    }
    
    // MARK: - Form Action Handlers
    
    private func handleSubmit() {
        print("🚀 Registry Form Submit - Processing registration...")
        print("👤 User: \(firstName.value) \(lastName.value)")
        print("📧 Email: \(email.value)")
        print("🌍 Country: \(country.value)")
        print("✅ Terms Accepted: \(agreeToTerms.value)")
    }
    
    private func handleReset() {
        print("🔄 Registry Form Reset - Clearing all fields...")
        resetAllFields()
    }
    
    private func handleHelp() {
        print("❓ Registry Form Help - Showing help information...")
    }
    
    private func resetAllFields() {
        firstName.accept("")
        lastName.accept("")
        email.accept("")
        phone.accept("")
        password.accept("")
        agreeToTerms.accept(false)
        newsletter.accept(false)
        country.accept("")
        birthDate.accept(nil)
        appointmentTime.accept(nil)
        priority.accept("")
    }
}
*/
// MARK: - Registry Form Statistics
extension RegistrySampleForm {
    
    public func getFormStatistics() -> RegistryFormStatistics {
        let allSections = sections.value
        let allFields = allSections.flatMap { $0.items }
        let fieldTypeDistribution = Dictionary(grouping: allFields, by: { $0.fieldType })
            .mapValues { $0.count }
        
        return RegistryFormStatistics(
            totalFields: allFields.count,
            totalSections: allSections.count,
            fieldTypeDistribution: fieldTypeDistribution,
            interactiveFields: allFields.compactMap { $0 as? InteractiveRegistryFormFieldProtocol }.count,
            validationFields: allFields.filter { $0.isValid }.count
        )
    }
    
    public struct RegistryFormStatistics {
        public let totalFields: Int
        public let totalSections: Int
        public let fieldTypeDistribution: [RegistryFieldType: Int]
        public let interactiveFields: Int
        public let validationFields: Int
        
        public var averageFieldsPerSection: Double {
            guard totalSections > 0 else { return 0 }
            return Double(totalFields) / Double(totalSections)
        }
        
        public var mostUsedFieldType: RegistryFieldType? {
            return fieldTypeDistribution.max(by: { $0.value < $1.value })?.key
        }
    }
}
// MARK: - Registry Sample Form
// Registry-based form with same 15 field types as switch-based version
class RegistryDemoForm: RegistryFormType {
    
    // MARK: - Properties
    let sections = BehaviorRelay<[RegistryFormSection]>(value: [])
    private let registry: FormFieldRegistry
    private let disposeBag = DisposeBag()
    
    // MARK: - Form Data (Same as switch-based version)
    private let firstNameRelay = BehaviorRelay<String>(value: "")
    private let lastNameRelay = BehaviorRelay<String>(value: "")
    private let emailRelay = BehaviorRelay<String>(value: "")
    private let passwordRelay = BehaviorRelay<String>(value: "")
    private let phoneRelay = BehaviorRelay<String>(value: "")
    private let agreeTermsRelay = BehaviorRelay<Bool>(value: false)
    private let receiveNewsletterRelay = BehaviorRelay<Bool>(value: false)
    private let countryRelay = BehaviorRelay<String>(value: "")
    private let genderRelay = BehaviorRelay<String>(value: "")
    private let birthDateRelay = BehaviorRelay<Date?>(value: nil)
    private let submitSubject = PublishSubject<Void>()
    private let cancelSubject = PublishSubject<Void>()
    private let helpSubject = PublishSubject<Void>()
    
    // MARK: - Initialization
    init(registry: FormFieldRegistry) {
        print("🏗️ RegistryDemoForm.init() called with registry")
        print("🏭 Registry has \(registry.registrationCount()) registered field types")
        self.registry = registry
        
        print("📋 About to create form sections")
        createFormSections()
        
        print("🔗 About to setup form bindings")
        setupFormBindings()
        
        print("✅ RegistryDemoForm.init() completed")
    }
    
    // MARK: - Form Creation (Registry-based - NO switches!)
    private func createFormSections() {
        print("🔨 RegistryDemoForm.createFormSections() called - Creating sections...")
        
        let personalInfoSection = createPersonalInfoSection()
        let preferencesSection = createPreferencesSection()
        let actionsSection = createActionsSection()
        let infoSection = createInfoSection()
        
        let allSections = [
            personalInfoSection,
            preferencesSection,
            actionsSection,
            infoSection
        ].compactMap { $0 }
        
        print("📊 Created \(allSections.count) sections with total \(allSections.reduce(0) { $0 + $1.items.count }) fields")
        
        // Debug: Print each section's fields
        for (sectionIndex, section) in allSections.enumerated() {
            print("📋 Section \(sectionIndex): '\(section.title ?? "No Title")' (\(section.items.count) items)")
            for (itemIndex, field) in section.items.enumerated() {
                print("  📄 Item \(itemIndex): \(field.fieldType.rawValue) - \(field.identifier)")
            }
        }
        
        sections.accept(allSections)
        print("✅ Sections accepted into BehaviorRelay")
    }
    
    // MARK: - Section Creation Methods
    private func createPersonalInfoSection() -> RegistryFormSection? {
        let registryFields: [RegistryFormFieldProtocol?] = [
            // First Name
            registry.createField(
                type: .textField,
                parameters: .textField(
                    identifier: "first_name",
                    label: "First Name",
                    placeholder: "Enter your first name",
                    rxVariable: firstNameRelay,
                    isRequired: true
                )
            ),
            
            // Last Name
            registry.createField(
                type: .textField,
                parameters: .textField(
                    identifier: "last_name",
                    label: "Last Name",
                    placeholder: "Enter your last name",
                    rxVariable: lastNameRelay,
                    isRequired: true
                )
            ),
            
            // Email
            registry.createField(
                type: .emailField,
                parameters: .emailField(
                    identifier: "email",
                    label: "Email Address",
                    rxVariable: emailRelay,
                    isRequired: true
                )
            ),
            
            // Password
            registry.createField(
                type: .passwordField,
                parameters: RegistryFieldParameters(
                    identifier: "password",
                    fieldType: .passwordField,
                    label: "Password",
                    placeholder: "Enter secure password",
                    isRequired: true,
                    rxStringVariable: passwordRelay
                )
            ),
            
            // Phone
            registry.createField(
                type: .phoneField,
                parameters: RegistryFieldParameters(
                    identifier: "phone",
                    fieldType: .phoneField,
                    label: "Phone Number",
                    placeholder: "Enter phone number",
                    rxStringVariable: phoneRelay
                )
            ),
            
            // Birth Date
            registry.createField(
                type: .datePicker,
                parameters: .datePicker(
                    identifier: "birth_date",
                    label: "Date of Birth",
                    rxVariable: birthDateRelay
                )
            ),
            
            // Country Dropdown
            registry.createField(
                type: .dropdown,
                parameters: .dropdown(
                    identifier: "country",
                    label: "Country",
                    options: ["United States", "Canada", "United Kingdom", "Germany", "France", "Japan"],
                    rxVariable: countryRelay
                )
            )
        ]
        
        let validFields = registryFields.compactMap { $0 }
        
        return RegistryFormSection(
            title: "Personal Information",
            items: validFields
        )
    }
    
    private func createPreferencesSection() -> RegistryFormSection? {
        let registryFields: [RegistryFormFieldProtocol?] = [
            // Agree to Terms (Required)
            registry.createField(
                type: .checkbox,
                parameters: .checkbox(
                    identifier: "agree_terms",
                    label: "I agree to the Terms of Service",
                    rxVariable: agreeTermsRelay
                )
            ),
            
            // Newsletter Subscription
            registry.createField(
                type: .checkbox,
                parameters: .checkbox(
                    identifier: "receive_newsletter",
                    label: "Receive newsletter updates",
                    rxVariable: receiveNewsletterRelay
                )
            ),
            
            // Gender Radio Buttons
            registry.createField(
                type: .radioButton,
                parameters: RegistryFieldParameters(
                    identifier: "gender",
                    fieldType: .radioButton,
                    label: "Gender",
                    rxStringVariable: genderRelay,
                    options: ["Male", "Female", "Non-binary", "Prefer not to say"]
                )
            ),
            
            // Info Banner
            registry.createField(
                type: .banner,
                parameters: RegistryFieldParameters(
                    identifier: "privacy_banner",
                    fieldType: .banner,
                    label: "",
                    message: "Your privacy is important to us. We will never share your personal information.",
                    bannerType: .info
                )
            )
        ]
        
        let validFields = registryFields.compactMap { $0 }
        
        return RegistryFormSection(
            title: "Preferences",
            items: validFields
        )
    }
    
    private func createActionsSection() -> RegistryFormSection? {
        let enabledObservable = agreeTermsRelay.map { $0 }
        
        let registryFields: [RegistryFormFieldProtocol?] = [
            // Submit Button
            registry.createField(
                type: .button,
                parameters: .button(
                    identifier: "submit",
                    label: "Create Account",
                    onTap: submitSubject,
                    rxEnabledObservable: enabledObservable
                )
            ),
            
            // Cancel Button
            registry.createField(
                type: .button,
                parameters: .button(
                    identifier: "cancel",
                    label: "Cancel",
                    onTap: cancelSubject
                )
            ),
            
            // Help Alert Button
            registry.createField(
                type: .alertButton,
                parameters: RegistryFieldParameters(
                    identifier: "help",
                    fieldType: .alertButton,
                    label: "Need Help?",
                    rxTapSubject: helpSubject,
                    message: "Contact our support team at support@example.com"
                )
            )
        ]
        
        let validFields = registryFields.compactMap { $0 }
        
        return RegistryFormSection(
            title: "Actions",
            items: validFields
        )
    }
    
    private func createInfoSection() -> RegistryFormSection? {
        let registryFields: [RegistryFormFieldProtocol?] = [
            // Divider
            registry.createField(
                type: .divider,
                parameters: RegistryFieldParameters(
                    identifier: "divider",
                    fieldType: .divider,
                    label: ""
                )
            ),
            
            // Info Label
            registry.createField(
                type: .label,
                parameters: .label(
                    identifier: "info_label",
                    text: "This form demonstrates the Registry Pattern in action. Notice how clean the code is without switch statements!"
                )
            )
        ]
        
        let validFields = registryFields.compactMap { $0 }
        
        return RegistryFormSection(
            title: "Information",
            items: validFields
        )
    }
    
    // MARK: - Form Bindings
    private func setupFormBindings() {
        // Submit button handling
        submitSubject
            .subscribe(onNext: { [weak self] in
                self?.handleSubmit()
            })
            .disposed(by: disposeBag)
        
        // Cancel button handling
        cancelSubject
            .subscribe(onNext: { [weak self] in
                self?.handleCancel()
            })
            .disposed(by: disposeBag)
        
        // Help button handled by AlertButtonFormField automatically
    }
    
    private func handleSubmit() {
        print("🎉 Registry Form Submit Tapped!")
        print("First Name: \(firstNameRelay.value)")
        print("Last Name: \(lastNameRelay.value)")
        print("Email: \(emailRelay.value)")
        print("Country: \(countryRelay.value)")
        print("Terms Agreed: \(agreeTermsRelay.value)")
    }
    
    private func handleCancel() {
        print("❌ Registry Form Cancelled")
        // Reset all form values
        firstNameRelay.accept("")
        lastNameRelay.accept("")
        emailRelay.accept("")
        passwordRelay.accept("")
        phoneRelay.accept("")
        agreeTermsRelay.accept(false)
        receiveNewsletterRelay.accept(false)
        countryRelay.accept("")
        genderRelay.accept("")
        birthDateRelay.accept(nil)
    }
    
    // MARK: - Performance Metrics
    var totalFieldCount: Int {
        return sections.value.reduce(into: 0) { total, section in
            total += section.fieldCount
        }
    }
}
