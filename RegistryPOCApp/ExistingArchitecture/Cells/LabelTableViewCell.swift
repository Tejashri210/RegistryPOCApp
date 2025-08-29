import UIKit

// MARK: - Label Table View Cell
class LabelTableViewCell: BaseFormTableViewCell {
    
    override func configure(_ field: FormField) {
        selectionStyle = .none
        
        switch field {
        case .label(let text, _):
            textLabel?.text = text
            textLabel?.font = .systemFont(ofSize: 16)
            textLabel?.textColor = .label
            
        case .header(let title, let subtitle, _):
            textLabel?.text = title
            textLabel?.font = .boldSystemFont(ofSize: 18)
            textLabel?.textColor = .label
            detailTextLabel?.text = subtitle
            
        default:
            break
        }
    }
}

// MARK: - Banner Table View Cell
class BannerTableViewCell: BaseFormTableViewCell {
    
    override func configure(_ field: FormField) {
        selectionStyle = .none
        
        guard case .banner(let message, let type, _) = field else { return }
        
        textLabel?.text = message
        textLabel?.numberOfLines = 0
        textLabel?.font = .systemFont(ofSize: 14)
        
        switch type {
        case .info:
            backgroundColor = .systemBlue.withAlphaComponent(0.1)
            textLabel?.textColor = .systemBlue
        case .warning:
            backgroundColor = .systemOrange.withAlphaComponent(0.1)
            textLabel?.textColor = .systemOrange
        case .error:
            backgroundColor = .systemRed.withAlphaComponent(0.1)
            textLabel?.textColor = .systemRed
        case .success:
            backgroundColor = .systemGreen.withAlphaComponent(0.1)
            textLabel?.textColor = .systemGreen
        }
    }
}

// MARK: - Divider Table View Cell
class DividerTableViewCell: BaseFormTableViewCell {
    
    override func configure(_ field: FormField) {
        selectionStyle = .none
        backgroundColor = .systemGray5
        
        // Create a thin divider line
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        let dividerView = UIView()
        dividerView.backgroundColor = .systemGray3
        dividerView.translatesAutoresizingMaskIntoConstraints = false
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