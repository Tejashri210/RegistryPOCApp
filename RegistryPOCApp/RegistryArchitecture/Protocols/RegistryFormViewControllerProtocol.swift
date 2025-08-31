import UIKit
import RxSwift

// MARK: - Registry Form View Controller Protocol (Pure Registry Architecture)
// Protocol designed specifically for Registry Pattern - NO switch statements anywhere!
public protocol RegistryFormViewControllerProtocol: AnyObject {
    var registryForm: RegistryFormType! { get }
    var registry: FormFieldRegistry! { get }
    var tableView: UITableView! { get }
    var validateMe: PublishSubject<Void> { get }
    
    func setupRegistryTableView()
    func reloadRegistryTableView()
}

// MARK: - Registry Default Implementation (Pure Registry - NO Switches!)
public extension RegistryFormViewControllerProtocol {
    
    func setupRegistryTableView() {
        tableView.backgroundColor = .systemGroupedBackground
        tableView.estimatedRowHeight = 44
        tableView.rowHeight = UITableView.automaticDimension
        
        // Register cells using Registry pattern (NO switches needed!)
        registryForm.registryCellIdentifiers.forEach { cellIdentifier in
            tableView.register(cellIdentifier.klass, 
                              forCellReuseIdentifier: cellIdentifier.reuseIdentifier)
        }
        
        tableView.reloadData()
    }
    
    func reloadRegistryTableView() {
        tableView.reloadData()
    }
    
    // MARK: - Registry Table View Configuration (Pure Registry)
    func configureRegistry(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return registryForm.sections.value[section].items.count
    }
    
    func configureRegistryNumberOfSections(in tableView: UITableView) -> Int {
        return registryForm.sections.value.count
    }
    
    func configureRegistry(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let section = registryForm.sections.value[indexPath.section]
        let field = section.items[indexPath.row]
        
        print("🎯 Configuring cell for field: \(field.fieldType.rawValue) - \(field.identifier)")
        
        // Registry-based field configuration - NO switch statements needed!
        // Each field knows how to configure its own cell (polymorphism!)
        let identifier = field.getReuseIdentifier()
        print("🔧 Using cell identifier: \(identifier)")
        
        // Use same dequeue pattern as switch-based version with fallback
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier) ?? UITableViewCell()
        print("📱 Dequeued cell type: \(type(of: cell))")
        
//        // Field configures its own cell - this is the magic of Registry Pattern!
        field.configureCell(cell, at: indexPath)
        print("✅ Field configured cell successfully")
        
//        // Configure cell based on field type (this is where the switch statement happens)
//        configureCell(cell, with: field)
        
        return cell
    }
    
//    private func configureCell(_ cell: UITableViewCell, with field: RegistryFormFieldProtocol) {
//        // This will be implemented in the concrete view controller
//        // TODO: Demonstrates the switch-based configuration problem. This can be refactored.
//    }
    
    
    func configureRegistryTitleForHeader(in tableView: UITableView, section: Int) -> String? {
        guard section < registryForm.sections.value.count else { return nil }
        return registryForm.sections.value[section].title
    }
    
    func configureRegistryTitleForFooter(in tableView: UITableView, section: Int) -> String? {
        guard section < registryForm.sections.value.count else { return nil }
        return registryForm.sections.value[section].footerTitle
    }
    
    // MARK: - Registry Form Validation (No Switches!)
    func validateRegistryForm() -> [String: RegistryValidationResult] {
        return registryForm.validate()
    }
    
    func isRegistryFormValid() -> Bool {
        return registryForm.isValid
    }
    
    // MARK: - Registry Form Values (No Switches!)
    func getRegistryFormValues() -> [String: Any?] {
        return registryForm.getValues()
    }
    
    func resetRegistryForm() {
        registryForm.resetAllFields()
    }
    
    // MARK: - Registry Performance Monitoring
    func getRegistryPerformanceStats() -> RegistryStatistics {
        return registryForm.getRegistryStatistics()
    }
}

// MARK: - Registry Table View Data Source Helper
public extension RegistryFormViewControllerProtocol {
    
    func setupRegistryDataSource() -> RegistryTableViewDataSource {
        return RegistryTableViewDataSource(registryForm: registryForm)
    }
}

// MARK: - Registry Table View Data Source
// Clean data source implementation for Registry Pattern
public class RegistryTableViewDataSource: NSObject, UITableViewDataSource {
    private let registryForm: RegistryFormType
    
    init(registryForm: RegistryFormType) {
        self.registryForm = registryForm
    }
    
    public func numberOfSections(in tableView: UITableView) -> Int {
        return registryForm.sections.value.count
    }
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return registryForm.sections.value[section].items.count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let section = registryForm.sections.value[indexPath.section]
        let field = section.items[indexPath.row]
        
        // Registry Pattern in action - NO switches!
        let identifier = field.getReuseIdentifier()
        // Use same dequeue pattern as switch-based version with fallback
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier) ?? UITableViewCell()
        
        // Polymorphism instead of switch statements
        field.configureCell(cell, at: indexPath)
        
        return cell
    }
    
    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard section < registryForm.sections.value.count else { return nil }
        return registryForm.sections.value[section].title
    }
    
    public func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        guard section < registryForm.sections.value.count else { return nil }
        return registryForm.sections.value[section].footerTitle
    }
}

// MARK: - Registry Table View Delegate Helper
public class RegistryTableViewDelegate: NSObject, UITableViewDelegate {
    private let registryForm: RegistryFormType
    
    init(registryForm: RegistryFormType) {
        self.registryForm = registryForm
    }
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let section = registryForm.sections.value[indexPath.section]
        let field = section.items[indexPath.row]
        
        // Handle field interaction - Registry Pattern style (no switches!)
        if let interactiveField = field as? InteractiveRegistryFormFieldProtocol {
            interactiveField.onTap?.onNext(())
        }
    }
    
    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    public func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
}
