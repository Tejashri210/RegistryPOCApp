import UIKit
import RxSwift
import RxCocoa

// MARK: - Checkbox Table View Cell
class CheckboxTableViewCell: BaseFormTableViewCell {
    
    // MARK: - UI Elements
    private let checkboxImageView = UIImageView()
    private let titleLabel = UILabel()
    
    // MARK: - Properties
    private var rxVariable: BehaviorRelay<Bool>?
    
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
        
        checkboxImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(checkboxImageView)
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            checkboxImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            checkboxImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkboxImageView.widthAnchor.constraint(equalToConstant: 24),
            checkboxImageView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: checkboxImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        titleLabel.numberOfLines = 0
        
        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cellTapped))
        contentView.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    @objc private func cellTapped() {
        guard let rxVariable = rxVariable else { return }
        rxVariable.accept(!rxVariable.value)
    }
    
    private func updateCheckboxImage(_ isChecked: Bool) {
        let imageName = isChecked ? "checkmark.square.fill" : "square"
        checkboxImageView.image = UIImage(systemName: imageName)
        checkboxImageView.tintColor = isChecked ? .systemBlue : .systemGray3
    }
    
    // MARK: - Configuration
    override func configure(_ field: FormField) {
        guard case .checkbox(let label, let rxVariable, let isEnabled, _) = field else {
            return
        }
        
        self.rxVariable = rxVariable
        titleLabel.text = label
        
        // Bind checkbox state
        rxVariable
            .subscribe(onNext: { [weak self] isChecked in
                self?.updateCheckboxImage(isChecked)
            })
            .disposed(by: disposeBag)
        
        // Bind enabled state
        isEnabled
            .subscribe(onNext: { [weak self] enabled in
                self?.isUserInteractionEnabled = enabled
                self?.alpha = enabled ? 1.0 : 0.5
            })
            .disposed(by: disposeBag)
        
        // Set initial state
        updateCheckboxImage(rxVariable.value)
    }
    
    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        rxVariable = nil
        titleLabel.text = nil
        updateCheckboxImage(false)
    }
}