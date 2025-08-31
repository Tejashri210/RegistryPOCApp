import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Dropdown Table View Cell
// Registry-specific dropdown cell with public properties for Registry pattern access
public class RegistryDropdownTableViewCell: UITableViewCell {
    
    // MARK: - UI Elements (Public for Registry access)
    public let titleLabel = UILabel()
    public let valueLabel = UILabel()
    public let disclosureIndicator = UIImageView()
    
    // MARK: - Properties
    public let disposeBag = DisposeBag()
    public var tapHandler: (() -> Void)?
    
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
        selectionStyle = .default
        accessoryType = .none // We'll use custom disclosure indicator
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        disclosureIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(valueLabel)
        contentView.addSubview(disclosureIndicator)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.4),
            
            valueLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: disclosureIndicator.leadingAnchor, constant: -8),
            valueLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            disclosureIndicator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            disclosureIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            disclosureIndicator.widthAnchor.constraint(equalToConstant: 12),
            disclosureIndicator.heightAnchor.constraint(equalToConstant: 12),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        // Configure title label
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 1
        
        // Configure value label
        valueLabel.font = .systemFont(ofSize: 16)
        valueLabel.textColor = .secondaryLabel
        valueLabel.numberOfLines = 1
        
        // Configure disclosure indicator
        disclosureIndicator.image = UIImage(systemName: "chevron.right")
        disclosureIndicator.tintColor = .tertiaryLabel
        
        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cellTapped))
        contentView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    @objc private func cellTapped() {
        tapHandler?()
    }
    
    // MARK: - Configuration Methods
    public func configureAsDropdown(title: String, selectedValue: String?, placeholder: String) {
        titleLabel.text = title
        
        if let value = selectedValue, !value.isEmpty {
            valueLabel.text = value
            valueLabel.textColor = .label
        } else {
            valueLabel.text = placeholder
            valueLabel.textColor = .placeholderText
        }
    }
    
    public func configureAsRadioButton(title: String, selectedValue: String?, options: [String]) {
        titleLabel.text = title
        
        if let value = selectedValue, !value.isEmpty {
            valueLabel.text = value
            valueLabel.textColor = .label
        } else if let firstOption = options.first {
            valueLabel.text = firstOption
            valueLabel.textColor = .placeholderText
        } else {
            valueLabel.text = "Select an option"
            valueLabel.textColor = .placeholderText
        }
    }
    
    // MARK: - Reuse
    public override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        valueLabel.text = nil
        valueLabel.textColor = .secondaryLabel
    }
}