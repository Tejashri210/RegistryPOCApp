import RxSwift
import RxCocoa
import UIKit

// MARK: - Form Type Protocol (From existing architecture)
public protocol FormType {
    var sections: BehaviorRelay<[FormSection]> { get }
    var allSections: [FormSection] { get }
}

public extension FormType {
    typealias CellNibIdentifier = (className: String, klass: AnyClass, reuseIdentifier: String)
    
    var allSections: [FormSection] { 
        return sections.value 
    }
    
    var cellNibIdentifiers: [CellNibIdentifier] {
        return allSections
            .enumerated()
            .flatMap { sectionIndex, section in
                return section.items
                    .enumerated()
                    .map { rowIndex, item in
                        let path = IndexPath(row: rowIndex, section: sectionIndex)
                        return (item.className(), item.klass(), item.reuseIdentifier(at: path))
                }
        }
    }
}
