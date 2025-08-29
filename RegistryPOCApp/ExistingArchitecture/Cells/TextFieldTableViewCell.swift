import UIKit
import RxSwift
import RxCocoa

// MARK: - Text Field Table View Cell
class TextFieldTableViewCell: BaseFormTableViewCell {
    
    // MARK: - UI Elements
    private let titleLabel = UILabel()
    private let textField = UITextField()
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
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
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(textField)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.35),
            
            textField.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            textField.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        textField.borderStyle = .roundedRect
    }
    
    // MARK: - Configuration (Switch-based)
    override func configure(_ field: FormField) {
        let params = field.getParameters()
        titleLabel.text = params.titleString
        textField.placeholder = params.placeholder
        
        // Configure based on field type (another switch)
        switch field {
        case .textField(_, _, let rxVariable, _):
            textField.text = rxVariable.value
            textField.keyboardType = .default
            
            textField.rx.text.orEmpty
                .bind(to: rxVariable)
                .disposed(by: disposeBag)
            
        case .emailField(_, let rxVariable, _):
            textField.text = rxVariable.value
            textField.keyboardType = .emailAddress
            textField.autocapitalizationType = .none
            
            textField.rx.text.orEmpty
                .bind(to: rxVariable)
                .disposed(by: disposeBag)
            
        case .passwordField(_, let rxVariable, _):
            textField.text = rxVariable.value
            textField.isSecureTextEntry = true
            
            textField.rx.text.orEmpty
                .bind(to: rxVariable)
                .disposed(by: disposeBag)
            
        case .phoneField(_, let rxVariable, _):
            textField.text = rxVariable.value
            textField.keyboardType = .phonePad
            
            textField.rx.text.orEmpty
                .bind(to: rxVariable)
                .disposed(by: disposeBag)
            
        default:
            break
        }
        
        // Bind enabled state
        params.isEnabled
            .bind(to: textField.rx.isEnabled)
            .disposed(by: disposeBag)
    }
    
    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        textField.text = nil
        textField.isSecureTextEntry = false
        textField.keyboardType = .default
        titleLabel.text = nil
    }
}