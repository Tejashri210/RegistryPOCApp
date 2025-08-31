import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Text Field Table View Cell
// Registry-specific text field cell with public properties for Registry pattern access
public class RegistryTextFieldTableViewCell: UITableViewCell {
    
    // MARK: - UI Elements (Public for Registry access)
    public let titleLabel = UILabel()
    public let textField = UITextField()
    
    // MARK: - Properties  
    public var disposeBag = DisposeBag() // var instead of let, so we can reset it on reuse
    
    // MARK: - Initialization
    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        selectionStyle = .none
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        textField.translatesAutoresizingMaskIntoConstraints = false
        
        // CRITICAL: Check if views already added (prevent duplicate views)
        if titleLabel.superview == nil {
            contentView.addSubview(titleLabel)
        }
        if textField.superview == nil {
            contentView.addSubview(textField)
        }
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.35),
            
            textField.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            textField.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        // Configure title label
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 1
        
        // DEBUG: Override text setter to track changes
        titleLabel.accessibilityIdentifier = "titleLabel"
        
        // Configure text field
        textField.borderStyle = .roundedRect
        textField.font = .systemFont(ofSize: 16)
        textField.textColor = .label
        textField.backgroundColor = .systemGray6
    }
    
    // MARK: - Configuration Methods
    public func configureAsTextField(label: String, placeholder: String?) {
        titleLabel.text = label
        textField.placeholder = placeholder
        textField.keyboardType = .default
        textField.autocapitalizationType = .sentences
        textField.isSecureTextEntry = false
    }
    
    public func configureAsEmailField(label: String, placeholder: String?) {
        titleLabel.text = label
        textField.placeholder = placeholder
        textField.keyboardType = .emailAddress
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = false
    }
    
    public func configureAsPasswordField(label: String, placeholder: String?) {
        titleLabel.text = label
        textField.placeholder = placeholder
        textField.keyboardType = .default
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = true
    }
    
    public func configureAsPhoneField(label: String, placeholder: String?) {
        titleLabel.text = label
        textField.placeholder = placeholder
        textField.keyboardType = .phonePad
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = false
    }
    
    // MARK: - Reuse
    public override func prepareForReuse() {
        super.prepareForReuse()
        
        // CRITICAL: Reset disposeBag to dispose all RxSwift bindings!
        disposeBag = DisposeBag()
        
        titleLabel.text = nil
        textField.text = nil
        textField.placeholder = nil
        textField.keyboardType = .default
        textField.autocapitalizationType = .sentences
        textField.autocorrectionType = .default
        textField.isSecureTextEntry = false
        textField.isEnabled = true
    }
}