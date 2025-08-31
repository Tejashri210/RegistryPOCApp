import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Checkbox Table View Cell
// Registry-specific checkbox cell with public properties for Registry pattern access
public class RegistryCheckboxTableViewCell: UITableViewCell {
    
    // MARK: - UI Elements (Public for Registry access)
    public let checkboxImageView = UIImageView()
    public let titleLabel = UILabel()
    public let checkmarkLabel = UILabel()  // For Registry pattern binding
    public let checkboxSwitch = UISwitch()  // Alternative control option
    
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
        
        checkboxImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        checkmarkLabel.translatesAutoresizingMaskIntoConstraints = false
        checkboxSwitch.translatesAutoresizingMaskIntoConstraints = false
        
        // CRITICAL: Check if views already added (prevent duplicate views)
        if checkboxImageView.superview == nil {
            contentView.addSubview(checkboxImageView)
        }
        if titleLabel.superview == nil {
            contentView.addSubview(titleLabel)
        }
        if checkmarkLabel.superview == nil {
            contentView.addSubview(checkmarkLabel)
        }
        if checkboxSwitch.superview == nil {
            contentView.addSubview(checkboxSwitch)
        }
        
        NSLayoutConstraint.activate([
            checkboxImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            checkboxImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkboxImageView.widthAnchor.constraint(equalToConstant: 24),
            checkboxImageView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: checkboxImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: checkmarkLabel.leadingAnchor, constant: -8),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            checkmarkLabel.trailingAnchor.constraint(equalTo: checkboxSwitch.leadingAnchor, constant: -8),
            checkmarkLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkmarkLabel.widthAnchor.constraint(equalToConstant: 30),
            
            checkboxSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            checkboxSwitch.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        titleLabel.numberOfLines = 0
        titleLabel.font = .systemFont(ofSize: 16)
        titleLabel.textColor = .label
        
        checkmarkLabel.font = .systemFont(ofSize: 20)
        checkmarkLabel.textAlignment = .center
        checkmarkLabel.text = "☐"  // Default unchecked state
        
        // Setup initial checkbox image
        updateCheckboxImage(false)
    }
    
    private func updateCheckboxImage(_ isChecked: Bool) {
        let imageName = isChecked ? "checkmark.square.fill" : "square"
        checkboxImageView.image = UIImage(systemName: imageName)
        checkboxImageView.tintColor = isChecked ? .systemBlue : .systemGray3
    }
    
    // MARK: - Reuse
    public override func prepareForReuse() {
        super.prepareForReuse()
        
        // CRITICAL: Reset disposeBag to dispose all RxSwift bindings!
        disposeBag = DisposeBag()
        
        titleLabel.text = nil
        checkmarkLabel.text = "☐"
        updateCheckboxImage(false)
    }
}