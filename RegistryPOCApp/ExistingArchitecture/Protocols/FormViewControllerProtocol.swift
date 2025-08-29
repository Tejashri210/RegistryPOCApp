import UIKit
import RxSwift

// MARK: - Form View Controller Protocol (Simplified from existing architecture)
public protocol FormViewControllerProtocol: AnyObject {
    var form: FormType! { get }
    var tableView: UITableView! { get }
    var validateMe: PublishSubject<Void> { get }
    
    func setupTableView()
    func reloadTableView()
}

// MARK: - Default Implementation
public extension FormViewControllerProtocol {
    
    func setupTableView() {
        tableView.backgroundColor = .systemGroupedBackground
        tableView.estimatedRowHeight = 44
        tableView.rowHeight = UITableView.automaticDimension
        
        // Register cells based on form field types
        form.cellNibIdentifiers.forEach { cellNibIdentifier in
            // Register programmatically created cells
            tableView.register(cellNibIdentifier.klass, 
                              forCellReuseIdentifier: cellNibIdentifier.reuseIdentifier)
        }
        
        tableView.reloadData()
    }
    
    func reloadTableView() {
        tableView.reloadData()
    }
    
    // MARK: - Table View Configuration
    func configure(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return form.sections.value[section].items.count
    }
    
    func configureNumberOfSections(in tableView: UITableView) -> Int {
        return form.sections.value.count
    }
    
    func configure(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = form.sections.value[indexPath.section].items[indexPath.row]
        
        guard let field = item as? FormField else {
            return UITableViewCell()
        }
        
        let identifier = field.reuseIdentifier(at: indexPath)
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier, for: indexPath)
        
        // Configure cell based on field type (this is where the switch statement happens)
        configureCell(cell, with: field)
        
        return cell
    }
    
    private func configureCell(_ cell: UITableViewCell, with field: FormField) {
        // This will be implemented in the concrete view controller
        // Demonstrates the switch-based configuration problem
    }
}