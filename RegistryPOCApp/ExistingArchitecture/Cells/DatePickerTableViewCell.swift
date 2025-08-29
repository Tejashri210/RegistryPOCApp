import UIKit
import RxSwift
import RxCocoa

// MARK: - Date Picker Table View Cell
class DatePickerTableViewCell: BaseFormTableViewCell {
    
    // MARK: - UI Elements
    private let titleLabel = UILabel()
    private let dateLabel = UILabel()
    private let calendarImageView = UIImageView()
    
    // MARK: - Properties
    private let dateFormatter = DateFormatter()
    private let timeFormatter = DateFormatter()
    private var rxVariable: BehaviorRelay<Date?>?
    private var isTimePicker = false
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupFormatters()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        setupFormatters()
    }
    
    // MARK: - Setup
    private func setupUI() {
        selectionStyle = .default
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        calendarImageView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(dateLabel)
        contentView.addSubview(calendarImageView)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.4),
            
            dateLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            dateLabel.trailingAnchor.constraint(equalTo: calendarImageView.leadingAnchor, constant: -8),
            dateLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            calendarImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            calendarImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            calendarImageView.widthAnchor.constraint(equalToConstant: 24),
            calendarImageView.heightAnchor.constraint(equalToConstant: 24),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        titleLabel.font = .systemFont(ofSize: 16)
        dateLabel.font = .systemFont(ofSize: 16)
        dateLabel.textColor = .systemBlue
        dateLabel.textAlignment = .right
        
        calendarImageView.tintColor = .systemBlue
    }
    
    private func setupFormatters() {
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        
        timeFormatter.dateStyle = .none
        timeFormatter.timeStyle = .short
    }
    
    // MARK: - Configuration
    override func configure(_ field: FormField) {
        switch field {
        case .datePicker(let label, let rxVariable, _):
            self.rxVariable = rxVariable
            self.isTimePicker = false
            titleLabel.text = label
            calendarImageView.image = UIImage(systemName: "calendar")
            
            // Bind date value
            rxVariable
                .subscribe(onNext: { [weak self] date in
                    if let date = date {
                        self?.dateLabel.text = self?.dateFormatter.string(from: date)
                        self?.dateLabel.textColor = .label
                    } else {
                        self?.dateLabel.text = "Select Date"
                        self?.dateLabel.textColor = .systemBlue
                    }
                })
                .disposed(by: disposeBag)
            
        case .timePicker(let label, let rxVariable, _):
            self.rxVariable = rxVariable
            self.isTimePicker = true
            titleLabel.text = label
            calendarImageView.image = UIImage(systemName: "clock")
            
            // Bind time value
            rxVariable
                .subscribe(onNext: { [weak self] date in
                    if let date = date {
                        self?.dateLabel.text = self?.timeFormatter.string(from: date)
                        self?.dateLabel.textColor = .label
                    } else {
                        self?.dateLabel.text = "Select Time"
                        self?.dateLabel.textColor = .systemBlue
                    }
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
        dateLabel.text = nil
        rxVariable = nil
        isTimePicker = false
    }
}