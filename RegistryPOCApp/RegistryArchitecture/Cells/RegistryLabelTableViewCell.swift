import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Label Table View Cell
// Registry-specific label cell with public properties for Registry pattern access
public class RegistryLabelTableViewCell: UITableViewCell {
    
    // MARK: - UI Elements (Public for Registry access)
    public let titleLabel = UILabel()
    public let subtitleLabel = UILabel()
    
    // MARK: - Properties
    public let disposeBag = DisposeBag()
    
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
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
        
        // Configure labels
        titleLabel.numberOfLines = 0
        titleLabel.font = .systemFont(ofSize: 16)
        titleLabel.textColor = .label
        
        subtitleLabel.numberOfLines = 0
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = .secondaryLabel
    }
    
    // MARK: - Configuration Methods
    public func configureAsLabel(text: String) {
        titleLabel.text = text
        subtitleLabel.text = nil
        subtitleLabel.isHidden = true
    }
    
    public func configureAsHeader(title: String, subtitle: String? = nil) {
        titleLabel.text = title
        titleLabel.font = .boldSystemFont(ofSize: 20)
        
        if let subtitle = subtitle {
            subtitleLabel.text = subtitle
            subtitleLabel.isHidden = false
        } else {
            subtitleLabel.text = nil
            subtitleLabel.isHidden = true
        }
    }
    
    public func configureAsBanner(message: String, bannerType: RegistryBannerType) {
        titleLabel.text = "\(bannerType.emoji) \(message)"
        titleLabel.numberOfLines = 0
        titleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.isHidden = true
        
        // Set background color based on banner type
        switch bannerType {
        case .info:
            backgroundColor = .systemBlue.withAlphaComponent(0.1)
            titleLabel.textColor = .systemBlue
        case .warning:
            backgroundColor = .systemOrange.withAlphaComponent(0.1)
            titleLabel.textColor = .systemOrange
        case .error:
            backgroundColor = .systemRed.withAlphaComponent(0.1)
            titleLabel.textColor = .systemRed
        case .success:
            backgroundColor = .systemGreen.withAlphaComponent(0.1)
            titleLabel.textColor = .systemGreen
        }
    }
    
    public func configureAsDivider() {
        titleLabel.text = nil
        titleLabel.isHidden = true
        subtitleLabel.text = nil
        subtitleLabel.isHidden = true
        
        // Only add divider view if it doesn't already exist
        let existingDivider = contentView.subviews.first { subview in
            subview !== titleLabel && subview !== subtitleLabel
        }
        
        if existingDivider == nil {
            let dividerView = UIView()
            dividerView.backgroundColor = .separator
            dividerView.translatesAutoresizingMaskIntoConstraints = false
            dividerView.tag = 999 // Tag to identify divider view
            
            contentView.addSubview(dividerView)
            
            NSLayoutConstraint.activate([
                dividerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
                dividerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
                dividerView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
                dividerView.heightAnchor.constraint(equalToConstant: 1),
                contentView.heightAnchor.constraint(equalToConstant: 20)
            ])
        }
    }
    
    // MARK: - Reuse
    public override func prepareForReuse() {
        super.prepareForReuse()
        
        // Reset text content
        titleLabel.text = nil
        subtitleLabel.text = nil
        
        // Reset visibility
        titleLabel.isHidden = false
        subtitleLabel.isHidden = false
        
        // Reset styling
        backgroundColor = .clear
        titleLabel.textColor = .label
        titleLabel.font = .systemFont(ofSize: 16)
        titleLabel.numberOfLines = 0
        
        // Remove any additional views (dividers, etc.)
        contentView.subviews.forEach { subview in
            if subview !== titleLabel && subview !== subtitleLabel {
                subview.removeFromSuperview()
            }
        }
    }
}