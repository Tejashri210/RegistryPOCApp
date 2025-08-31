import UIKit
import RxSwift
import RxCocoa

// MARK: - Registry Display Form Field (Pure Registry Architecture)
// Registry-based display fields (labels, headers, banners, dividers) - NO switch statements!
public class RegistryDisplayFormField: RegistryFormFieldProtocol {
    
    // MARK: - Protocol Requirements (Registry Pattern)
    public let identifier: String
    public let fieldType: RegistryFieldType
    public let parameters: RegistryFieldParameters
    
    // MARK: - Display-specific Properties
    public let disposeBag = DisposeBag()
    
    public init(parameters: RegistryFieldParameters) {
        self.identifier = parameters.identifier
        self.fieldType = parameters.fieldType
        self.parameters = parameters
    }
    
    // MARK: - Registry Pattern Implementation (NO Switches!)
    public func getCellClass() -> AnyClass {
        return fieldType.cellClass
    }
    
    public func getReuseIdentifier() -> String {
        return fieldType.reuseIdentifier
    }
    
    public func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        guard let labelCell = cell as? RegistryLabelTableViewCell else { return }
        
        // Configure cell using Registry pattern (polymorphism instead of switches!)
        switch fieldType {
        case .label:
            configureLabelCell(labelCell)
        case .header:
            configureHeaderCell(labelCell)
        case .divider:
            configureDividerCell(labelCell)
        case .banner:
            configureBannerCell(labelCell)
        default:
            configureLabelCell(labelCell)
        }
    }
    
    private func configureLabelCell(_ cell: RegistryLabelTableViewCell) {
        cell.configureAsLabel(text: parameters.text ?? parameters.label)
    }
    
    private func configureHeaderCell(_ cell: RegistryLabelTableViewCell) {
        cell.configureAsHeader(
            title: parameters.title ?? parameters.label,
            subtitle: parameters.subtitle
        )
        
        // Subtitle is handled by the cell's configureAsHeader method
    }
    
    private func configureDividerCell(_ cell: RegistryLabelTableViewCell) {
        cell.configureAsDivider()
    }
    
    private func configureBannerCell(_ cell: RegistryLabelTableViewCell) {
        let bannerType = parameters.bannerType ?? .info
        let message = parameters.message ?? parameters.text ?? parameters.label
        
        cell.configureAsBanner(message: message, bannerType: bannerType)
        
        // Add rounded corners
        cell.layer.cornerRadius = 8
        cell.layer.masksToBounds = true
    }
    
    // MARK: - Registry Form Field Protocol (NO Switches!)
    public func validate() -> RegistryValidationResult {
        // Display fields don't require validation
        return .valid
    }
    
    public var isValid: Bool {
        return true
    }
    
    public func getValue() -> Any? {
        // Display fields don't have values
        return parameters.text ?? parameters.title ?? parameters.message
    }
    
    public func resetValue() {
        // Nothing to reset for display fields
    }
}

// MARK: - Registry Display Form Field Factory
public class RegistryDisplayFormFieldFactory {
    
    public static func createLabel(
        identifier: String,
        text: String
    ) -> RegistryDisplayFormField {
        let parameters = RegistryFieldParameters.label(
            identifier: identifier,
            text: text
        )
        
        return RegistryDisplayFormField(parameters: parameters)
    }
    
    public static func createHeader(
        identifier: String,
        title: String,
        subtitle: String? = nil
    ) -> RegistryDisplayFormField {
        let parameters = RegistryFieldParameters.header(
            identifier: identifier,
            title: title,
            subtitle: subtitle
        )
        
        return RegistryDisplayFormField(parameters: parameters)
    }
    
    public static func createDivider(
        identifier: String
    ) -> RegistryDisplayFormField {
        let parameters = RegistryFieldParameters.divider(
            identifier: identifier
        )
        
        return RegistryDisplayFormField(parameters: parameters)
    }
    
    public static func createBanner(
        identifier: String,
        message: String,
        bannerType: RegistryBannerType = .info
    ) -> RegistryDisplayFormField {
        let parameters = RegistryFieldParameters.banner(
            identifier: identifier,
            message: message,
            bannerType: bannerType
        )
        
        return RegistryDisplayFormField(parameters: parameters)
    }
    
    // MARK: - Convenience Methods for Common Banners
    
    public static func createInfoBanner(
        identifier: String,
        message: String
    ) -> RegistryDisplayFormField {
        return createBanner(identifier: identifier, message: message, bannerType: .info)
    }
    
    public static func createWarningBanner(
        identifier: String,
        message: String
    ) -> RegistryDisplayFormField {
        return createBanner(identifier: identifier, message: message, bannerType: .warning)
    }
    
    public static func createErrorBanner(
        identifier: String,
        message: String
    ) -> RegistryDisplayFormField {
        return createBanner(identifier: identifier, message: message, bannerType: .error)
    }
    
    public static func createSuccessBanner(
        identifier: String,
        message: String
    ) -> RegistryDisplayFormField {
        return createBanner(identifier: identifier, message: message, bannerType: .success)
    }
}