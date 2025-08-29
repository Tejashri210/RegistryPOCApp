import UIKit
import RxSwift

// MARK: - Base Form Table View Cell
open class BaseFormTableViewCell: UITableViewCell {
    
    public var disposeBag = DisposeBag()
    
    override public func prepareForReuse() {
        super.prepareForReuse()
        disposeBag = DisposeBag()
    }
    
    // Configure method that will be called with FormField
    open func configure(_ field: FormField) {
        // Base implementation - subclasses override
    }
}