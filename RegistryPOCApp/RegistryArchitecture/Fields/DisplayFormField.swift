import UIKit
import RxSwift
import RxCocoa

// MARK: - Label Form Field
public class LabelFormField: BaseFormField {
    
    private let displayText: String
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.displayText = parameters.text ?? parameters.label
        super.init(parameters: parameters)
        setValue(displayText)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let labelCell = cell as? RegistryLabelTableViewCell else {
            return
        }
        
        // Configure cell with label data
        labelCell.titleLabel.text = displayText
        labelCell.titleLabel.numberOfLines = 0
        labelCell.selectionStyle = .none
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // Labels don't require validation
        return .valid
    }
}

// MARK: - Header Form Field
public class HeaderFormField: BaseFormField {
    
    private let headerTitle: String
    private let headerSubtitle: String?
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.headerTitle = parameters.title ?? parameters.label
        self.headerSubtitle = parameters.subtitle
        super.init(parameters: parameters)
        setValue(headerTitle)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let labelCell = cell as? RegistryLabelTableViewCell else {
            return
        }
        
        // Configure cell with header data
        labelCell.titleLabel.text = headerTitle
        labelCell.titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        labelCell.titleLabel.numberOfLines = 0
        
        if let subtitle = headerSubtitle {
            labelCell.subtitleLabel.text = subtitle
            labelCell.subtitleLabel.font = UIFont.systemFont(ofSize: 14)
            labelCell.subtitleLabel.textColor = .secondaryLabel
            labelCell.subtitleLabel.numberOfLines = 0
        }
        
        labelCell.selectionStyle = .none
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // Headers don't require validation
        return .valid
    }
}

// MARK: - Divider Form Field
public class DividerFormField: BaseFormField {
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let labelCell = cell as? RegistryLabelTableViewCell else {
            return
        }
        
        // Configure cell as divider
        labelCell.titleLabel.text = ""
        labelCell.backgroundColor = .systemGroupedBackground
        labelCell.contentView.backgroundColor = .systemGroupedBackground
        labelCell.selectionStyle = .none
        
        // Add a visual divider line
        let dividerView = UIView()
        dividerView.backgroundColor = .separator
        dividerView.translatesAutoresizingMaskIntoConstraints = false
        
        labelCell.contentView.addSubview(dividerView)
        NSLayoutConstraint.activate([
            dividerView.leadingAnchor.constraint(equalTo: labelCell.contentView.leadingAnchor, constant: 16),
            dividerView.trailingAnchor.constraint(equalTo: labelCell.contentView.trailingAnchor, constant: -16),
            dividerView.centerYAnchor.constraint(equalTo: labelCell.contentView.centerYAnchor),
            dividerView.heightAnchor.constraint(equalToConstant: 1)
        ])
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // Dividers don't require validation
        return .valid
    }
}

// MARK: - Banner Form Field
public class BannerFormField: BaseFormField {
    
    private let bannerMessage: String
    private let bannerType: RegistryBannerType
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.bannerMessage = parameters.message ?? parameters.label
        self.bannerType = parameters.bannerType ?? .info
        super.init(parameters: parameters)
        setValue(bannerMessage)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let labelCell = cell as? RegistryLabelTableViewCell else {
            return
        }
        
        // Configure cell with banner data
        labelCell.titleLabel.text = bannerMessage
        labelCell.titleLabel.numberOfLines = 0
        labelCell.titleLabel.font = UIFont.systemFont(ofSize: 14)
        
        // Configure banner appearance based on type
        configureBannerAppearance(labelCell)
        
        labelCell.selectionStyle = .none
    }
    
    // MARK: - Private Methods
    private func configureBannerAppearance(_ cell: RegistryLabelTableViewCell) {
        switch bannerType {
        case .info:
            cell.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
            cell.titleLabel.textColor = .systemBlue
            
        case .warning:
            cell.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.1)
            cell.titleLabel.textColor = .systemOrange
            
        case .error:
            cell.backgroundColor = UIColor.systemRed.withAlphaComponent(0.1)
            cell.titleLabel.textColor = .systemRed
            
        case .success:
            cell.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.1)
            cell.titleLabel.textColor = .systemGreen
        }
        
        // Add rounded corners
        cell.layer.cornerRadius = 8
        cell.layer.masksToBounds = true
    }
    
    // MARK: - Validation
    public override func validate() -> RegistryValidationResult {
        // Banners don't require validation
        return .valid
    }
}