import UIKit
import RxSwift
import RxCocoa

// MARK: - Button Table View Cell
class ButtonTableViewCell: BaseFormTableViewCell {
    
    // MARK: - UI Elements
    private let button = UIButton(type: .system)
    
    // MARK: - Properties
    private var onTap: PublishSubject<Void>?
    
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
        
        button.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            button.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            button.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            button.heightAnchor.constraint(equalToConstant: 44),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 60)
        ])
        
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(.white.withAlphaComponent(0.5), for: .disabled)
        button.layer.cornerRadius = 8
    }
    
    // MARK: - Configuration
    override func configure(_ field: FormField) {
        switch field {
        case .button(let label, let onTap, let isEnabled, _):
            self.onTap = onTap
            button.setTitle(label, for: .normal)
            
            // Bind button tap
            button.rx.tap
                .bind(to: onTap)
                .disposed(by: disposeBag)
            
            // Bind enabled state
            isEnabled
                .bind(to: button.rx.isEnabled)
                .disposed(by: disposeBag)
            
            isEnabled
                .subscribe(onNext: { [weak self] enabled in
                    self?.button.alpha = enabled ? 1.0 : 0.5
                })
                .disposed(by: disposeBag)
            
        case .alertButton(let label, let message, let onTap, _):
            self.onTap = onTap
            button.setTitle(label, for: .normal)
            button.backgroundColor = .systemRed
            
            // Handle alert button tap
            button.rx.tap
                .subscribe(onNext: { [weak self] in
                    // Show alert before triggering onTap
                    self?.showAlert(message: message) {
                        onTap.onNext(())
                    }
                })
                .disposed(by: disposeBag)
            
        default:
            break
        }
    }
    
    private func showAlert(message: String, completion: @escaping () -> Void) {
        guard let viewController = self.window?.rootViewController else { return }
        
        let alert = UIAlertController(title: "Confirm", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion()
        })
        
        viewController.present(alert, animated: true)
    }
    
    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        button.setTitle(nil, for: .normal)
        button.backgroundColor = .systemBlue
        onTap = nil
    }
}