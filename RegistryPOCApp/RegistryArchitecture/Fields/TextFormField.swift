import UIKit
import RxSwift
import RxCocoa

// MARK: - Text Form Field
public class TextFormField: StringFormFieldBase {
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let textFieldCell = cell as? RegistryTextFieldTableViewCell else {
            return
        }
        
        // Configure cell with field data
        textFieldCell.titleLabel.text = label
        textFieldCell.textField.placeholder = placeholder
        textFieldCell.textField.text = stringValue
        textFieldCell.textField.isEnabled = isEnabled
        
        // Setup two-way RxSwift binding
        setupTextFieldBinding(textFieldCell.textField)
    }
    
    // MARK: - Private Methods
    private func setupTextFieldBinding(_ textField: UITextField) {
        guard let rxVariable = rxStringVariable else { return }
        
        // Bind text field to RxVariable (two-way binding)
        textField.rx.text.orEmpty
            .bind(to: rxVariable)
            .disposed(by: disposeBag)
        
        rxVariable
            .bind(to: textField.rx.text)
            .disposed(by: disposeBag)
        
        // Update internal value when text changes
        textField.rx.text.orEmpty
            .subscribe(onNext: { [weak self] text in
                self?.setValue(text)
            })
            .disposed(by: disposeBag)
    }
}

// MARK: - Email Form Field
public class EmailFormField: StringFormFieldBase {
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        super.init(parameters: parameters)
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // First check base validation (required field)
        let baseResult = super.validate()
        if !baseResult.isValid {
            return baseResult
        }
        
        // Email-specific validation
        let email = stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !email.isEmpty && !isValidEmail(email) {
            return .invalid("Please enter a valid email address")
        }
        
        return .valid
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let textFieldCell = cell as? RegistryTextFieldTableViewCell else {
            return
        }
        
        // Configure cell with email-specific settings
        textFieldCell.titleLabel.text = label
        textFieldCell.textField.placeholder = placeholder ?? "Enter email address"
        textFieldCell.textField.text = stringValue
        textFieldCell.textField.isEnabled = isEnabled
        textFieldCell.textField.keyboardType = .emailAddress
        textFieldCell.textField.autocapitalizationType = .none
        textFieldCell.textField.autocorrectionType = .no
        
        // Setup two-way RxSwift binding
        setupEmailFieldBinding(textFieldCell.textField)
    }
    
    // MARK: - Private Methods
    private func setupEmailFieldBinding(_ textField: UITextField) {
        guard let rxVariable = rxStringVariable else { return }
        
        // Bind text field to RxVariable (two-way binding)
        textField.rx.text.orEmpty
            .bind(to: rxVariable)
            .disposed(by: disposeBag)
        
        rxVariable
            .bind(to: textField.rx.text)
            .disposed(by: disposeBag)
        
        // Update internal value when text changes
        textField.rx.text.orEmpty
            .subscribe(onNext: { [weak self] text in
                self?.setValue(text)
            })
            .disposed(by: disposeBag)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

// MARK: - Password Form Field
public class PasswordFormField: StringFormFieldBase {
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let textFieldCell = cell as? RegistryTextFieldTableViewCell else {
            return
        }
        
        // Configure cell with password-specific settings
        textFieldCell.titleLabel.text = label
        textFieldCell.textField.placeholder = placeholder ?? "Enter password"
        textFieldCell.textField.text = stringValue
        textFieldCell.textField.isEnabled = isEnabled
        textFieldCell.textField.isSecureTextEntry = true
        textFieldCell.textField.textContentType = .password
        
        // Setup two-way RxSwift binding
        setupPasswordFieldBinding(textFieldCell.textField)
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // First check base validation (required field)
        let baseResult = super.validate()
        if !baseResult.isValid {
            return baseResult
        }
        
        // Password-specific validation (minimum length)
        let password = stringValue
        
        if !password.isEmpty && password.count < 6 {
            return .invalid("Password must be at least 6 characters long")
        }
        
        return .valid
    }
    
    // MARK: - Private Methods
    private func setupPasswordFieldBinding(_ textField: UITextField) {
        guard let rxVariable = rxStringVariable else { return }
        
        // Bind text field to RxVariable (two-way binding)
        textField.rx.text.orEmpty
            .bind(to: rxVariable)
            .disposed(by: disposeBag)
        
        rxVariable
            .bind(to: textField.rx.text)
            .disposed(by: disposeBag)
        
        // Update internal value when text changes
        textField.rx.text.orEmpty
            .subscribe(onNext: { [weak self] text in
                self?.setValue(text)
            })
            .disposed(by: disposeBag)
    }
}

// MARK: - Phone Form Field
public class PhoneFormField: StringFormFieldBase {
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let textFieldCell = cell as? RegistryTextFieldTableViewCell else {
            return
        }
        
        // Configure cell with phone-specific settings
        textFieldCell.titleLabel.text = label
        textFieldCell.textField.placeholder = placeholder ?? "Enter phone number"
        textFieldCell.textField.text = stringValue
        textFieldCell.textField.isEnabled = isEnabled
        textFieldCell.textField.keyboardType = .phonePad
        textFieldCell.textField.textContentType = .telephoneNumber
        
        // Setup two-way RxSwift binding
        setupPhoneFieldBinding(textFieldCell.textField)
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // First check base validation (required field)
        let baseResult = super.validate()
        if !baseResult.isValid {
            return baseResult
        }
        
        // Phone-specific validation
        let phone = stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !phone.isEmpty && !isValidPhoneNumber(phone) {
            return .invalid("Please enter a valid phone number")
        }
        
        return .valid
    }
    
    // MARK: - Private Methods
    private func setupPhoneFieldBinding(_ textField: UITextField) {
        guard let rxVariable = rxStringVariable else { return }
        
        // Bind text field to RxVariable (two-way binding)
        textField.rx.text.orEmpty
            .bind(to: rxVariable)
            .disposed(by: disposeBag)
        
        rxVariable
            .bind(to: textField.rx.text)
            .disposed(by: disposeBag)
        
        // Update internal value when text changes
        textField.rx.text.orEmpty
            .subscribe(onNext: { [weak self] text in
                self?.setValue(text)
            })
            .disposed(by: disposeBag)
    }
    
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        // Simple phone validation (digits only, 10-15 characters)
        let phoneRegex = "^[0-9]{10,15}$"
        let cleanPhone = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: cleanPhone)
    }
}