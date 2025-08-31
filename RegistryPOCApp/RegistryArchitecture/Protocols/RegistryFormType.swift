import RxSwift
import RxCocoa
import UIKit

// MARK: - Registry Form Type Protocol (Pure Registry Architecture)
// Form type protocol specifically designed for Registry Pattern - NO switch statements!
public protocol RegistryFormType {
    var sections: BehaviorRelay<[RegistryFormSection]> { get }
    var allSections: [RegistryFormSection] { get }
}

// MARK: - Registry Form Type Default Implementation
public extension RegistryFormType {
    typealias RegistryCellIdentifier = (className: String, klass: AnyClass, reuseIdentifier: String)
    
    var allSections: [RegistryFormSection] { 
        return sections.value 
    }
    
    /// Get unique cell identifiers for registry fields (NO switch statements needed!)
    var registryCellIdentifiers: [RegistryCellIdentifier] {
        // Get all fields and create unique cell registrations (no duplicates)
        let allFieldCellInfo = allSections
            .flatMap { section in
                return section.items.map { field in
                    // Registry fields provide their own cell information (polymorphism!)
                    return (
                        className: String(describing: field.getCellClass()),
                        klass: field.getCellClass(),
                        reuseIdentifier: field.getReuseIdentifier()
                    )
                }
            }
        
        // Remove duplicates based on reuseIdentifier
        var uniqueCellIdentifiers: [RegistryCellIdentifier] = []
        var seenIdentifiers: Set<String> = []
        
        for cellInfo in allFieldCellInfo {
            if !seenIdentifiers.contains(cellInfo.reuseIdentifier) {
                uniqueCellIdentifiers.append(cellInfo)
                seenIdentifiers.insert(cellInfo.reuseIdentifier)
            }
        }
        
        return uniqueCellIdentifiers
    }
    
    /// Get all fields across all sections
    var allFields: [RegistryFormFieldProtocol] {
        return allSections.flatMap { $0.items }
    }
    
    /// Get total field count
    var totalFieldCount: Int {
        return allFields.count
    }
    
    /// Get fields by type (O(n) but no switches!)
    func fields(ofType type: RegistryFieldType) -> [RegistryFormFieldProtocol] {
        return allFields.filter { $0.fieldType == type }
    }
    
    /// Validate entire form
    func validate() -> [String: RegistryValidationResult] {
        var results: [String: RegistryValidationResult] = [:]
        
        for field in allFields {
            results[field.identifier] = field.validate()
        }
        
        return results
    }
    
    /// Check if entire form is valid
    var isValid: Bool {
        return allFields.allSatisfy { $0.isValid }
    }
    
    /// Get form values as dictionary
    func getValues() -> [String: Any?] {
        var values: [String: Any?] = [:]
        
        for field in allFields {
            values[field.identifier] = field.getValue()
        }
        
        return values
    }
    
    /// Reset all fields to default values
    func resetAllFields() {
        allFields.forEach { $0.resetValue() }
    }
    
    /// Get registry statistics for performance monitoring
    func getRegistryStatistics() -> RegistryStatistics {
        let fieldTypeDistribution = Dictionary(grouping: allFields, by: { $0.fieldType })
            .mapValues { $0.count }
        
        return RegistryStatistics(
            totalFieldsCreated: totalFieldCount,
            fieldTypeDistribution: fieldTypeDistribution,
            averageCreationTime: 0.001, // Would be measured in real implementation
            memoryFootprint: Double(totalFieldCount) * 0.5, // Rough estimate in KB
            registryLookups: totalFieldCount
        )
    }
}

// MARK: - Compatibility Bridge (for integration with existing FormType)
public extension RegistryFormType {
    
    /// Convert to legacy FormType for compatibility
    /// This allows Registry forms to work with existing FormViewControllerProtocol
    func toLegacyFormType() -> LegacyFormTypeWrapper {
        return LegacyFormTypeWrapper(registryForm: self)
    }
}

// MARK: - Legacy Form Type Wrapper
// Wrapper to make Registry forms compatible with existing FormType protocol
public class LegacyFormTypeWrapper: FormType {
    private let registryForm: RegistryFormType
    
    public let sections: BehaviorRelay<[FormSection]>
    
    init(registryForm: RegistryFormType) {
        self.registryForm = registryForm
        
        // Convert RegistryFormSection to FormSection
        let legacySections = registryForm.allSections.map { registrySection in
            return FormSection(
                title: registrySection.title ?? "",
                subtitle: registrySection.subtitle ?? "",
                items: registrySection.items.map { $0 as Any as! FieldProtocol }, // Convert Registry fields to FieldProtocol
                hasHeader: registrySection.hasHeader,
                hasFooter: registrySection.hasFooter
            )
        }
        
        self.sections = BehaviorRelay(value: legacySections)
        
        // Observe changes in registry form and update legacy sections
        registryForm.sections
            .subscribe(onNext: { [weak self] registrySections in
                let updatedLegacySections = registrySections.map { registrySection in
                    return FormSection(
                        title: registrySection.title ?? "",
                        subtitle: registrySection.subtitle ?? "",
                        items: registrySection.items.map { $0 as Any as! FieldProtocol }, // Convert Registry fields to FieldProtocol
                        hasHeader: registrySection.hasHeader,
                        hasFooter: registrySection.hasFooter
                    )
                }
                self?.sections.accept(updatedLegacySections)
            })
            .disposed(by: disposeBag)
    }
    
    private let disposeBag = DisposeBag()
}

// MARK: - Registry Form Builder
// Fluent builder for creating Registry forms
public class RegistryFormBuilder {
    private var sections: [RegistryFormSection] = []
    
    public init() {}
    
    @discardableResult
    public func addSection(_ section: RegistryFormSection) -> RegistryFormBuilder {
        sections.append(section)
        return self
    }
    
    @discardableResult
    public func addSection(
        title: String?,
        fields: [RegistryFormFieldProtocol],
        footerTitle: String? = nil
    ) -> RegistryFormBuilder {
        let section = RegistryFormSection(
            title: title,
            items: fields,
            footerTitle: footerTitle
        )
        return addSection(section)
    }
    
    public func build<T: RegistryFormType>(_ formType: T.Type) -> T {
        // This would be implemented by concrete form types
        fatalError("build() must be implemented by concrete form types")
    }
    
    public func getSections() -> [RegistryFormSection] {
        return sections
    }
}