import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Form View Controller (Pure Registry Architecture)
// Base view controller for registry-based forms - NO switch statements!
public class RegistryFormViewController: UIViewController, RegistryFormViewControllerProtocol {
    
    // MARK: - Protocol Properties
    public var registryForm: RegistryFormType!
    public var registry: FormFieldRegistry!
    public var validateMe = PublishSubject<Void>()
    
    // MARK: - UI Components
    public var tableView: UITableView!
    
    // MARK: - Private Properties
    private let disposeBag = DisposeBag()
    private var isInitialLoad = true
    
    // MARK: - Initialization
    init(registry: FormFieldRegistry) {
        self.registry = registry
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        // Registry will be injected externally
    }
    
    // MARK: - Lifecycle
    public override func viewDidLoad() {
        print("🏛️ PARENT RegistryFormViewController.viewDidLoad() started")
        print("📋 registryForm status: \(registryForm != nil ? "SET" : "NIL")")
        
        super.viewDidLoad()
        setupUI()
        
        // Setup table view only if form is already available
        if registryForm != nil {
            print("✅ registryForm is available, calling setupRegistryTableView()")
            setupRegistryTableView()
        } else {
            print("⚠️ registryForm is NIL, skipping setupRegistryTableView()")
        }
        
        print("🔗 Calling bindRegistryForm()")
        bindRegistryForm()
        
        print("✅ PARENT RegistryFormViewController.viewDidLoad() completed")
    }
    
    // MARK: - Form Setup
    public func configureWithForm(_ form: RegistryFormType) {
        self.registryForm = form
        
        // If view is loaded, setup table view now
        if isViewLoaded {
            setupRegistryTableView()
            bindRegistryForm()
        }
    }
    
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print("👁️ viewDidAppear - Skipping reload (table already loaded in viewDidLoad)")
        // Removed unnecessary reload that was causing duplicate fields
        // reloadRegistryTableView()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        print("🎨 PARENT setupUI() started")
        view.backgroundColor = .systemGroupedBackground
        title = "Registry Form"
        
        // Always create table view programmatically
        print("🏗️ About to create table view programmatically")
        setupTableViewProgrammatically()
        print("✅ PARENT setupUI() completed")
    }
    
    private func setupTableViewProgrammatically() {
        print("🏗️ Creating new UITableView programmatically")
        tableView = UITableView(frame: view.bounds, style: .grouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // Set delegate and data source
        tableView.delegate = self
        tableView.dataSource = self
        print("✅ UITableView created with delegate/dataSource set")
    }
    
    // MARK: - Override Protocol Methods for Safety
    public func setupRegistryTableView() {
        guard let registryForm = registryForm else { 
            print("⚠️ Registry form not set yet, skipping table setup")
            return 
        }
        
        print("🔧 Setting up Registry table view...")
        print("📊 Sections count: \(registryForm.sections.value.count)")
        print("🎯 Total fields: \(registryForm.totalFieldCount)")
        
        tableView.backgroundColor = .systemGroupedBackground
        tableView.estimatedRowHeight = 44
        tableView.rowHeight = UITableView.automaticDimension
        
        // Register cells using Registry pattern (NO switches needed!)
        let cellIdentifiers = registryForm.registryCellIdentifiers
        print("🔧 Registering \(cellIdentifiers.count) cell types:")
        
        cellIdentifiers.forEach { cellIdentifier in
            print("   - \(cellIdentifier.reuseIdentifier) -> \(cellIdentifier.className)")
            tableView.register(cellIdentifier.klass, 
                              forCellReuseIdentifier: cellIdentifier.reuseIdentifier)
        }
        
        // Delegate and dataSource already set in setupTableViewProgrammatically()
        tableView.reloadData()
        
        print("✅ Registry table view setup complete!")
    }
    
    public func reloadRegistryTableView() {
        guard registryForm != nil else { return }
        print("🔄 Reloading Registry table view...")
        if let registryForm = registryForm {
            print("📊 Current sections: \(registryForm.sections.value.count), total items: \(registryForm.sections.value.reduce(0) { $0 + $1.items.count })")
        }
        tableView?.reloadData()
    }
    
    // MARK: - Registry Form Binding
    private func bindRegistryForm() {
        guard let registryForm = registryForm else { return }
        
        print("🔗 Setting up reactive binding for form sections")
        
        // Observe form changes and reload table view
        registryForm.sections
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] sections in
                // Skip the initial load since setupRegistryTableView already called reloadData()
                if self?.isInitialLoad == true {
                    print("🚫 Skipping initial reactive binding reload - table already loaded")
                    self?.isInitialLoad = false
                    return
                }
                print("📡 Reactive binding triggered - sections changed: \(sections.count) sections")
                self?.reloadRegistryTableView()
            })
            .disposed(by: disposeBag)
        
        print("✅ Reactive binding setup complete")
        
        // Validation trigger
        validateMe
            .subscribe(onNext: { [weak self] in
                self?.performRegistryFormValidation()
            })
            .disposed(by: disposeBag)
    }
    
    // MARK: - Registry Form Validation
    private func performRegistryFormValidation() {
        let validationResults = validateRegistryForm()
        let isValid = isRegistryFormValid()
        
        if isValid {
            showValidationSuccess()
        } else {
            showRegistryValidationErrors(validationResults)
        }
    }
    
    private func showRegistryValidationErrors(_ results: [String: RegistryValidationResult]) {
        let errorMessages = results.compactMap { (identifier, result) -> String? in
            if case .invalid(let message) = result {
                return "• \(message)"
            }
            return nil
        }
        
        let alert = UIAlertController(
            title: "Registry Form Validation",
            message: "Please fix the following errors:\n\n" + errorMessages.joined(separator: "\n"),
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showValidationSuccess() {
        let alert = UIAlertController(
            title: "Form Valid",
            message: "All fields are valid! ✅",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Great!", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - Registry Table View Data Source
extension RegistryFormViewController: UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int {
        let count = configureRegistryNumberOfSections(in: tableView)
        print("📊 numberOfSections called: \(count)")
        return count
    }
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let count = configureRegistry(tableView, numberOfRowsInSection: section)
        print("📊 numberOfRowsInSection \(section): \(count)")
        return count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        print("🔧 cellForRowAt [\(indexPath.section),\(indexPath.row)] called")
        let cell = configureRegistry(tableView, cellForRowAt: indexPath)
        print("✅ cellForRowAt [\(indexPath.section),\(indexPath.row)] returned: \(type(of: cell))")
        return cell
    }
    
    public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return configureRegistryTitleForHeader(in: tableView, section: section)
    }
    
    public func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        return configureRegistryTitleForFooter(in: tableView, section: section)
    }
}

// MARK: - Registry Table View Delegate
extension RegistryFormViewController: UITableViewDelegate {
    
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let section = registryForm.sections.value[indexPath.section]
        let field = section.items[indexPath.row]
        
        // Handle field selection based on type (Registry-based approach)
        handleFieldSelection(field, at: indexPath)
    }
    
    private func handleFieldSelection(_ field: RegistryFormFieldProtocol, at indexPath: IndexPath) {
        // Registry pattern: Let field handle its own selection (no switches!)
        if let interactiveField = field as? InteractiveRegistryFormFieldProtocol {
            interactiveField.onTap?.onNext(())
        }
        
        // Handle specific field types that need picker presentation
        switch field.fieldType {
        case .dropdown:
            if let dropdownField = field as? RegistryDropdownFormField {
                showDropdownPicker(field: dropdownField)
            }
        case .datePicker:
            if let dateField = field as? RegistryDateFormField {
                showDatePicker(field: dateField)
            }
        default:
            break
        }
    }
    
    // MARK: - Pickers (Same as switch-based version)
    private func showDropdownPicker(field: RegistryDropdownFormField) {
        guard let rxVariable = field.rxStringVariable else { return }
        let options = field.options // options is not optional, it's [String]
        
        let alert = UIAlertController(title: field.parameters.label, message: nil, preferredStyle: .actionSheet)
        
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
    
    private func showDatePicker(field: RegistryDateFormField) {
        guard let rxVariable = field.rxDateVariable else { return }
        
        // In real app, would show a proper date picker
        // For POC, just set current date (same as switch-based version)
        rxVariable.accept(Date())
    }
    
    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    public func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
}

// MARK: - Registry Performance Monitoring
extension RegistryFormViewController {
    
    /// Show registry performance statistics
    @IBAction public func showRegistryPerformanceStats(_ sender: Any) {
        let stats = getRegistryPerformanceStats()
        showPerformanceStatsAlert(stats)
    }
    
    private func showPerformanceStatsAlert(_ stats: RegistryStatistics) {
        let message = """
        📊 Registry Performance Stats:
        
        Total Fields: \(stats.totalFieldsCreated)
        Most Used Type: \(stats.mostUsedFieldType?.displayName ?? "N/A")
        Creation Time: \(String(format: "%.3f", stats.averageCreationTime))s
        Memory: \(String(format: "%.1f", stats.memoryFootprint))MB
        Performance: \(stats.performanceRating.emoji) \(stats.performanceRating.rawValue)
        """
        
        let alert = UIAlertController(
            title: "Registry Performance",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}