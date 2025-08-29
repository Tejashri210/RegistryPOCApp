import UIKit
import RxSwift
import RxCocoa

// MARK: - Dropdown Table View Cell
class DropdownTableViewCell: BaseFormTableViewCell {
    
    // MARK: - UI Elements
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let disclosureImageView = UIImageView()
    
    // MARK: - Properties
    private var options: [String] = []
    private var rxVariable: BehaviorRelay<String>?
    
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
        selectionStyle = .default
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        disclosureImageView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(valueLabel)
        contentView.addSubview(disclosureImageView)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.4),
            
            valueLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: disclosureImageView.leadingAnchor, constant: -8),
            valueLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            disclosureImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            disclosureImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            disclosureImageView.widthAnchor.constraint(equalToConstant: 12),
            disclosureImageView.heightAnchor.constraint(equalToConstant: 20),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        titleLabel.font = .systemFont(ofSize: 16)
        valueLabel.font = .systemFont(ofSize: 16)
        valueLabel.textColor = .systemGray
        valueLabel.textAlignment = .right
        
        disclosureImageView.image = UIImage(systemName: "chevron.right")
        disclosureImageView.tintColor = .systemGray3
    }
    
    // MARK: - Configuration
    override func configure(_ field: FormField) {
        switch field {
        case .dropdown(let label, let options, let rxVariable, _):
            self.options = options
            self.rxVariable = rxVariable
            titleLabel.text = label
            
            // Bind selected value
            rxVariable
                .subscribe(onNext: { [weak self] value in
                    if value.isEmpty {
                        self?.valueLabel.text = "Select..."
                        self?.valueLabel.textColor = .systemGray
                    } else {
                        self?.valueLabel.text = value
                        self?.valueLabel.textColor = .label
                    }
                })
                .disposed(by: disposeBag)
            
            // Set initial value
            if rxVariable.value.isEmpty {
                valueLabel.text = "Select..."
                valueLabel.textColor = .systemGray
            } else {
                valueLabel.text = rxVariable.value
                valueLabel.textColor = .label
            }
            
        case .radioButton(let label, let options, let rxVariable, _):
            self.options = options
            self.rxVariable = rxVariable
            titleLabel.text = label
            
            // Similar binding for radio button
            rxVariable
                .subscribe(onNext: { [weak self] value in
                    self?.valueLabel.text = value.isEmpty ? "Select..." : value
                    self?.valueLabel.textColor = value.isEmpty ? .systemGray : .label
                })
                .disposed(by: disposeBag)
            
        default:
            break
        }
    }
    
    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        valueLabel.text = nil
        options.removeAll()
        rxVariable = nil
    }
}