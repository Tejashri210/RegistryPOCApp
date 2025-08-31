import UIKit
import RxSwift
import RxCocoa

// MARK: - Date Picker Form Field
public class DatePickerFormField: DateFormFieldBase {
    
    private var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let datePickerCell = cell as? RegistryDatePickerTableViewCell else {
            return
        }
        
        // Configure cell with date picker data
        datePickerCell.titleLabel.text = label
        
        if let date = dateValue {
            datePickerCell.datePicker.date = date
            datePickerCell.valueLabel.text = dateFormatter.string(from: date)
        } else {
            datePickerCell.datePicker.date = Date()
            datePickerCell.valueLabel.text = "Select date"
        }
        
        datePickerCell.datePicker.datePickerMode = .date
        datePickerCell.datePicker.isEnabled = isEnabled
        
        // Setup two-way RxSwift binding
        setupDatePickerBinding(datePickerCell.datePicker, valueLabel: datePickerCell.valueLabel)
    }
    
    // MARK: - Private Methods
    private func setupDatePickerBinding(_ datePicker: UIDatePicker, valueLabel: UILabel) {
        guard let rxVariable = rxDateVariable else { return }
        
        // Bind date picker to RxVariable (two-way binding)
        datePicker.rx.date
            .map { Optional($0) }
            .bind(to: rxVariable)
            .disposed(by: disposeBag)
        
        rxVariable
            .compactMap { $0 }
            .bind(to: datePicker.rx.date)
            .disposed(by: disposeBag)
        
        // Update internal value and label when date changes
        datePicker.rx.date
            .subscribe(onNext: { [weak self] date in
                self?.setValue(date)
                valueLabel.text = self?.dateFormatter.string(from: date)
            })
            .disposed(by: disposeBag)
        
        // Update label when RxVariable changes
        rxVariable
            .subscribe(onNext: { [weak self] date in
                if let date = date {
                    valueLabel.text = self?.dateFormatter.string(from: date)
                } else {
                    valueLabel.text = "Select date"
                }
            })
            .disposed(by: disposeBag)
    }
}

// MARK: - Time Picker Form Field
public class TimePickerFormField: DateFormFieldBase {
    
    private var timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        super.init(parameters: parameters)
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let datePickerCell = cell as? RegistryDatePickerTableViewCell else {
            return
        }
        
        // Configure cell with time picker data
        datePickerCell.titleLabel.text = label
        
        if let date = dateValue {
            datePickerCell.datePicker.date = date
            datePickerCell.valueLabel.text = timeFormatter.string(from: date)
        } else {
            datePickerCell.datePicker.date = Date()
            datePickerCell.valueLabel.text = "Select time"
        }
        
        datePickerCell.datePicker.datePickerMode = .time
        datePickerCell.datePicker.isEnabled = isEnabled
        
        // Setup two-way RxSwift binding
        setupTimePickerBinding(datePickerCell.datePicker, valueLabel: datePickerCell.valueLabel)
    }
    
    // MARK: - Private Methods
    private func setupTimePickerBinding(_ datePicker: UIDatePicker, valueLabel: UILabel) {
        guard let rxVariable = rxDateVariable else { return }
        
        // Bind date picker to RxVariable (two-way binding)
        datePicker.rx.date
            .map { Optional($0) }
            .bind(to: rxVariable)
            .disposed(by: disposeBag)
        
        rxVariable
            .compactMap { $0 }
            .bind(to: datePicker.rx.date)
            .disposed(by: disposeBag)
        
        // Update internal value and label when time changes
        datePicker.rx.date
            .subscribe(onNext: { [weak self] date in
                self?.setValue(date)
                valueLabel.text = self?.timeFormatter.string(from: date)
            })
            .disposed(by: disposeBag)
        
        // Update label when RxVariable changes
        rxVariable
            .subscribe(onNext: { [weak self] date in
                if let date = date {
                    valueLabel.text = self?.timeFormatter.string(from: date)
                } else {
                    valueLabel.text = "Select time"
                }
            })
            .disposed(by: disposeBag)
    }
}