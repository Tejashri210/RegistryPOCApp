import UIKit
import RxSwift
import RxCocoa

// MARK: - Field Protocol (From existing architecture)
public protocol FieldProtocol {
    func className() -> String
    func klass() -> AnyClass
    func reuseIdentifier(at: IndexPath) -> String
    func getParameters() -> FormFieldParameters
    func getFormField() -> FormField?
    var fieldIdentifier: String? { get }
}

public extension FieldProtocol {
    func className() -> String {
        return "\(self.klass())"
    }
    
    func getFormField() -> FormField? {
        return nil
    }
    
    var fieldIdentifier: String? {
        return nil
    }
}