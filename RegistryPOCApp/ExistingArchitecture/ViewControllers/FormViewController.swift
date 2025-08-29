import UIKit
import RxSwift
import RxCocoa

// MARK: - Form View Controller (Base class following existing pattern)
open class FormViewController: UIViewController, FormViewControllerProtocol {
    
    // MARK: - Properties
    public var form: FormType!
    public var tableView: UITableView!
    public let validateMe = PublishSubject<Void>()
    private let disposeBag = DisposeBag()
    
    // MARK: - Lifecycle
    override open func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        bindForm()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Create table view
        tableView = UITableView(frame: view.bounds, style: .grouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // Set delegates
        tableView.delegate = self
        tableView.dataSource = self
    }
    
    private func bindForm() {
        // Observe form sections changes
        form.sections
            .subscribe(onNext: { [weak self] _ in
                self?.reloadTableView()
            })
            .disposed(by: disposeBag)
    }
    
    // MARK: - Cell Configuration (Demonstrates switch problem)
    private func configureCell(_ cell: UITableViewCell, with field: FormField) {
        // This is where the massive switch happens in existing architecture
        // Each cell type needs to be configured based on the field type
        
        // Cast to base cell and configure
        if let formCell = cell as? BaseFormTableViewCell {
            formCell.configure(field)
        }
    }
}

// MARK: - UITableViewDataSource
extension FormViewController: UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int {
        return configureNumberOfSections(in: tableView)
    }
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return configure(tableView, numberOfRowsInSection: section)
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = form.sections.value[indexPath.section].items[indexPath.row]
        
        guard let field = item as? FormField else {
            return UITableViewCell()
        }
        
        let identifier = field.reuseIdentifier(at: indexPath)
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier) ?? UITableViewCell()
        
        configureCell(cell, with: field)
        
        return cell
    }
    
    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        let formSection = form.sections.value[section]
        return formSection.hasHeader ? formSection.title : nil
    }
}

// MARK: - UITableViewDelegate  
extension FormViewController: UITableViewDelegate {
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let item = form.sections.value[indexPath.section].items[indexPath.row]
        
        guard let field = item as? FormField else { return }
        
        // Handle field selection based on type (another switch)
        handleFieldSelection(field, at: indexPath)
    }
    
    private func handleFieldSelection(_ field: FormField, at indexPath: IndexPath) {
        switch field {
        case .dropdown(let label, let options, let rxVariable, _):
            showDropdownPicker(title: label, options: options, rxVariable: rxVariable)
            
        case .datePicker(let label, let rxVariable, _):
            showDatePicker(title: label, rxVariable: rxVariable)
            
        case .timePicker(let label, let rxVariable, _):
            showTimePicker(title: label, rxVariable: rxVariable)
            
        default:
            break
        }
    }
    
    // MARK: - Pickers
    private func showDropdownPicker(title: String, options: [String], rxVariable: BehaviorRelay<String>) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .actionSheet)
        
        for option in options {
            alert.addAction(UIAlertAction(title: option, style: .default) { _ in
                rxVariable.accept(option)
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        present(alert, animated: true)
    }
    
    private func showDatePicker(title: String, rxVariable: BehaviorRelay<Date?>) {
        // In real app, would show a proper date picker
        // For POC, just set current date
        rxVariable.accept(Date())
    }
    
    private func showTimePicker(title: String, rxVariable: BehaviorRelay<Date?>) {
        // In real app, would show a proper time picker
        // For POC, just set current time
        rxVariable.accept(Date())
    }
}