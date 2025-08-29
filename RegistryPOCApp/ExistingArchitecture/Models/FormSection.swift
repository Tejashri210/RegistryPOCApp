import UIKit

// MARK: - Form Section (Simplified from existing)
open class FormSection {
    public var title: String
    public var subtitle: String
    public var items: [FieldProtocol]
    public var hasHeader: Bool
    public var hasFooter: Bool
    
    public init(
        title: String = "",
        subtitle: String = "",
        items: [FieldProtocol],
        hasHeader: Bool = false,
        hasFooter: Bool = false
    ) {
        self.title = title
        self.subtitle = subtitle
        self.items = items
        self.hasHeader = hasHeader
        self.hasFooter = hasFooter
    }
    
    public convenience init(items: [FieldProtocol]) {
        self.init(
            title: "",
            subtitle: "",
            items: items,
            hasHeader: false,
            hasFooter: false
        )
    }
    
    public convenience init(title: String, items: [FieldProtocol]) {
        self.init(
            title: title,
            subtitle: "",
            items: items,
            hasHeader: true,
            hasFooter: false
        )
    }
}