import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Date Picker Table View Cell
// Registry-specific date picker cell with public properties for Registry pattern access
public class RegistryDatePickerTableViewCell: UITableViewCell {
    
    // MARK: - UI Elements (Public for Registry access)
    public let titleLabel = UILabel()
    public let valueLabel = UILabel()
    public let datePicker = UIDatePicker()
    
    // MARK: - Properties
    public let disposeBag = DisposeBag()
    private var isPickerExpanded = false
    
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
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(valueLabel)
        // datePicker hidden initially, shown in modal like existing architecture
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.4),
            
            valueLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            valueLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            valueLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        
        // Configure title label
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 1
        
        // Configure value label
        valueLabel.font = .systemFont(ofSize: 16)
        valueLabel.textColor = .label
        valueLabel.numberOfLines = 1
        
        // Configure date picker
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.locale = Locale.current
    }
    
    // MARK: - Configuration Methods
    public func configureAsDatePicker(title: String, selectedDate: Date?, formatter: DateFormatter) {
        titleLabel.text = title
        datePicker.datePickerMode = .date
        
        if let date = selectedDate {
            datePicker.date = date
            valueLabel.text = formatter.string(from: date)
        } else {
            datePicker.date = Date()
            valueLabel.text = "Select date"
            valueLabel.textColor = .placeholderText
        }
    }
    
    public func configureAsTimePicker(title: String, selectedDate: Date?, formatter: DateFormatter) {
        titleLabel.text = title
        datePicker.datePickerMode = .time
        
        if let date = selectedDate {
            datePicker.date = date
            valueLabel.text = formatter.string(from: date)
        } else {
            datePicker.date = Date()
            valueLabel.text = "Select time"
            valueLabel.textColor = .placeholderText
        }
    }
    
    public func configureAsDateTimePicker(title: String, selectedDate: Date?, formatter: DateFormatter) {
        titleLabel.text = title
        datePicker.datePickerMode = .dateAndTime
        
        if let date = selectedDate {
            datePicker.date = date
            valueLabel.text = formatter.string(from: date)
        } else {
            datePicker.date = Date()
            valueLabel.text = "Select date and time"
            valueLabel.textColor = .placeholderText
        }
    }
    
    // MARK: - Helper Methods
    public func updateValueLabel(with date: Date, formatter: DateFormatter) {
        valueLabel.text = formatter.string(from: date)
        valueLabel.textColor = .label
    }
    
    // MARK: - Reuse
    public override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        valueLabel.text = nil
        valueLabel.textColor = .label
        datePicker.date = Date()
        datePicker.datePickerMode = .date
        isPickerExpanded = false
    }
}