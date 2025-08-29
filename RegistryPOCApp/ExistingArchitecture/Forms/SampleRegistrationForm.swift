import UIKit
import RxSwift
import RxCocoa

// MARK: - Sample Registration Form
// Demonstrates a typical form using the existing switch-based architecture
class SampleRegistrationForm: FormType {
    
    // MARK: - FormType Protocol
    let sections: BehaviorRelay<[FormSection]>
    
    // MARK: - Form Field Values (RxSwift observables)
    private let firstNameValue = BehaviorRelay<String>(value: "")
    private let lastNameValue = BehaviorRelay<String>(value: "")
    private let emailValue = BehaviorRelay<String>(value: "")
    private let passwordValue = BehaviorRelay<String>(value: "")
    private let phoneValue = BehaviorRelay<String>(value: "")
    private let countryValue = BehaviorRelay<String>(value: "")
    private let birthDateValue = BehaviorRelay<Date?>(value: nil)
    private let genderValue = BehaviorRelay<String>(value: "")
    private let newsletterValue = BehaviorRelay<Bool>(value: false)
    private let termsValue = BehaviorRelay<Bool>(value: false)
    
    private let submitTapped = PublishSubject<Void>()
    private let cancelTapped = PublishSubject<Void>()
    
    private let disposeBag = DisposeBag()
    
    // MARK: - Initialization
    init() {
        // Build form sections
        let personalSection = FormSection(
            title: "Personal Information",
            items: [
                FormField.header(title: "Create Your Account", subtitle: "Please fill in your details", identifier: "header"),
                FormField.textField(label: "First Name", placeholder: "Enter first name", rxVariable: firstNameValue, identifier: "firstName"),
                FormField.textField(label: "Last Name", placeholder: "Enter last name", rxVariable: lastNameValue, identifier: "lastName"),
                FormField.emailField(label: "Email", rxVariable: emailValue, identifier: "email"),
                FormField.passwordField(label: "Password", rxVariable: passwordValue, identifier: "password"),
                FormField.phoneField(label: "Phone", rxVariable: phoneValue, identifier: "phone")
            ],
            hasHeader: true
        )
        
        let additionalSection = FormSection(
            title: "Additional Details",
            items: [
                FormField.dropdown(label: "Country", options: ["USA", "Canada", "UK", "Germany", "France", "Japan", "Australia"], rxVariable: countryValue, identifier: "country"),
                FormField.datePicker(label: "Birth Date", rxVariable: birthDateValue, identifier: "birthDate"),
                FormField.radioButton(label: "Gender", options: ["Male", "Female", "Other"], rxVariable: genderValue, identifier: "gender"),
                FormField.divider(identifier: "divider1")
            ],
            hasHeader: true
        )
        
        let preferencesSection = FormSection(
            title: "Preferences",
            items: [
                FormField.checkbox(label: "Subscribe to newsletter", rxVariable: newsletterValue, isEnabled: Observable.just(true), identifier: "newsletter"),
                FormField.checkbox(label: "I agree to the terms and conditions", rxVariable: termsValue, isEnabled: Observable.just(true), identifier: "terms"),
                FormField.banner(message: "By creating an account, you agree to our privacy policy and terms of service.", type: .info, identifier: "banner")
            ],
            hasHeader: true
        )
        
        let actionSection = FormSection(
            items: [
                FormField.button(label: "Create Account", onTap: submitTapped, isEnabled: Observable.just(true), identifier: "submit"),
                FormField.alertButton(label: "Cancel", message: "Are you sure you want to cancel?", onTap: cancelTapped, identifier: "cancel")
            ]
        )
        
        self.sections = BehaviorRelay(value: [
            personalSection,
            additionalSection,
            preferencesSection,
            actionSection
        ])
        
        setupBindings()
    }
    
    // MARK: - Bindings
    private func setupBindings() {
        // Handle submit
        submitTapped
            .subscribe(onNext: { [weak self] in
                self?.handleSubmit()
            })
            .disposed(by: disposeBag)
        
        // Handle cancel
        cancelTapped
            .subscribe(onNext: {
                print("Registration cancelled")
            })
            .disposed(by: disposeBag)
        
        // You could add form validation here
        Observable.combineLatest(
            firstNameValue,
            lastNameValue,
            emailValue,
            passwordValue,
            termsValue
        )
        .map { firstName, lastName, email, password, terms in
            return !firstName.isEmpty && 
                   !lastName.isEmpty && 
                   !email.isEmpty && 
                   !password.isEmpty && 
                   terms
        }
        .subscribe(onNext: { isValid in
            // Update submit button enabled state
            // In real app, would update the button's isEnabled observable
            print("Form is valid: \(isValid)")
        })
        .disposed(by: disposeBag)
    }
    
    // MARK: - Actions
    private func handleSubmit() {
        print("=== Registration Form Submitted ===")
        print("First Name: \(firstNameValue.value)")
        print("Last Name: \(lastNameValue.value)")
        print("Email: \(emailValue.value)")
        print("Phone: \(phoneValue.value)")
        print("Country: \(countryValue.value)")
        print("Birth Date: \(String(describing: birthDateValue.value))")
        print("Gender: \(genderValue.value)")
        print("Newsletter: \(newsletterValue.value)")
        print("Terms Accepted: \(termsValue.value)")
        print("===================================")
    }
}