import UIKit

// MARK: - Registry Form Section (Pure Registry Architecture)
// Registry-based form section that works with RegistryFormFieldProtocol items ONLY
public class RegistryFormSection {
    public let title: String?
    public let subtitle: String?
    public let footerTitle: String?
    public let items: [RegistryFormFieldProtocol] // ONLY Registry-based fields
    public let hasHeader: Bool
    public let hasFooter: Bool
    
    public init(
        title: String? = nil,
        subtitle: String? = nil,
        items: [RegistryFormFieldProtocol],
        footerTitle: String? = nil,
        hasHeader: Bool = false,
        hasFooter: Bool = false
    ) {
        self.title = title
        self.subtitle = subtitle
        self.footerTitle = footerTitle
        self.items = items
        self.hasHeader = hasHeader || title != nil
        self.hasFooter = hasFooter || footerTitle != nil
    }
    
    // MARK: - Convenience Initializers
    public convenience init(items: [RegistryFormFieldProtocol]) {
        self.init(
            title: nil,
            subtitle: nil,
            items: items,
            footerTitle: nil,
            hasHeader: false,
            hasFooter: false
        )
    }
    
    public convenience init(title: String, items: [RegistryFormFieldProtocol]) {
        self.init(
            title: title,
            subtitle: nil,
            items: items,
            footerTitle: nil,
            hasHeader: true,
            hasFooter: false
        )
    }
    
    public convenience init(title: String, items: [RegistryFormFieldProtocol], footerTitle: String?) {
        self.init(
            title: title,
            subtitle: nil,
            items: items,
            footerTitle: footerTitle,
            hasHeader: true,
            hasFooter: footerTitle != nil
        )
    }
}

// MARK: - Registry Section Extensions
public extension RegistryFormSection {
    
    /// Get total field count
    var fieldCount: Int {
        return items.count
    }
    
    /// Get fields by type
    func fields(ofType type: RegistryFieldType) -> [RegistryFormFieldProtocol] {
        return items.filter { $0.fieldType == type }
    }
    
    /// Validate all fields in this section
    func validate() -> [String: RegistryValidationResult] {
        var results: [String: RegistryValidationResult] = [:]
        
        for field in items {
            results[field.identifier] = field.validate()
        }
        
        return results
    }
    
    /// Check if all fields in section are valid
    var isValid: Bool {
        return items.allSatisfy { $0.isValid }
    }
}

// MARK: - Compatibility Bridge (for integration with existing FormSection)
public extension RegistryFormSection {
    
    /// Convert to FormSection for compatibility with existing FormType protocol
    /// - Returns: FormSection compatible with existing architecture
    func toFormSection() -> FormSection {
        return FormSection(
            title: title ?? "",
            subtitle: subtitle ?? "",
            items: items.map { field -> FieldProtocol in field as Any as! FieldProtocol }, // Bridge to FieldProtocol
            hasHeader: hasHeader,
            hasFooter: hasFooter
        )
    }
    
    /// Create from existing FormSection (if it contains registry fields)
    /// - Parameter formSection: FormSection to convert
    /// - Returns: RegistryFormSection if conversion is possible, nil otherwise
    static func from(_ formSection: FormSection) -> RegistryFormSection? {
        let registryFields = formSection.items.compactMap { $0 as? RegistryFormFieldProtocol }
        
        guard !registryFields.isEmpty else {
            return nil // No registry fields found
        }
        
        return RegistryFormSection(
            title: formSection.title.isEmpty ? nil : formSection.title,
            subtitle: formSection.subtitle.isEmpty ? nil : formSection.subtitle,
            items: registryFields,
            footerTitle: nil, // FormSection doesn't have footerTitle
            hasHeader: formSection.hasHeader,
            hasFooter: formSection.hasFooter
        )
    }
}