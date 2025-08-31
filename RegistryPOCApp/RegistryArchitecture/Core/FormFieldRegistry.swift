import Foundation
import UIKit

// MARK: - Form Field Registry
// Thread-safe registry for form field factories using the Registry Pattern
// Eliminates switch statements and enables O(1) field creation
public class FormFieldRegistry {
    
    // MARK: - Type Definitions
    /// Factory closure type for creating form fields
    public typealias FieldFactory = (RegistryFieldParameters) -> RegistryFormFieldProtocol
    
    // MARK: - Private Properties
    /// Storage for registered field factories
    private var factories: [RegistryFieldType: FieldFactory] = [:]
    
    /// Thread-safe queue for registry operations
    private let queue = DispatchQueue(label: "com.registrypoc.formfieldregistry", attributes: .concurrent)
    
    // MARK: - Initialization
    /// Initialize empty registry - fields are registered externally
    public init() {
        // Registry starts empty
        // Fields will be registered via RegistryConfiguration
    }
    
    // MARK: - Registration Methods
    
    /// Register a field factory for a given type
    /// - Parameters:
    ///   - type: The field type identifier
    ///   - factory: Factory closure that creates field instances
    public func register(type: RegistryFieldType, factory: @escaping FieldFactory) {
        queue.async(flags: .barrier) {
            self.factories[type] = factory
        }
    }
    
    /// Register multiple field types at once
    /// - Parameter registrations: Dictionary of type to factory mappings
    public func registerMultiple(_ registrations: [RegistryFieldType: FieldFactory]) {
        queue.async(flags: .barrier) {
            for (type, factory) in registrations {
                self.factories[type] = factory
            }
        }
    }
    
    // MARK: - Field Creation
    
    /// Create a field instance for the given type
    /// - Parameters:
    ///   - type: The field type to create
    ///   - parameters: Configuration parameters for the field
    /// - Returns: Field instance if type is registered, nil otherwise
    public func createField(type: RegistryFieldType, parameters: RegistryFieldParameters) -> RegistryFormFieldProtocol? {
        var factory: FieldFactory?
        
        // Thread-safe read operation
        queue.sync {
            factory = self.factories[type]
        }
        
        // Execute factory closure to create field
        return factory?(parameters)
    }
    
    /// Create multiple fields from parameters array
    /// - Parameter parametersList: Array of field parameters
    /// - Returns: Array of created fields (nil entries filtered out)
    public func createFields(_ parametersList: [RegistryFieldParameters]) -> [RegistryFormFieldProtocol] {
        return parametersList.compactMap { parameters in
            return createField(type: parameters.fieldType, parameters: parameters)
        }
    }
    
    // MARK: - Registry Inspection
    
    /// Check if a field type is registered
    /// - Parameter type: The field type to check
    /// - Returns: true if the type is registered
    public func isRegistered(type: RegistryFieldType) -> Bool {
        var registered = false
        
        queue.sync {
            registered = self.factories[type] != nil
        }
        
        return registered
    }
    
    /// Get all registered field types
    /// - Returns: Array of registered type identifiers
    public func registeredTypes() -> [RegistryFieldType] {
        var types: [RegistryFieldType] = []
        
        queue.sync {
            types = Array(self.factories.keys)
        }
        
        return types.sorted { $0.rawValue < $1.rawValue }
    }
    
    /// Get count of registered field types
    /// - Returns: Number of registered field types
    public func registrationCount() -> Int {
        var count = 0
        
        queue.sync {
            count = self.factories.count
        }
        
        return count
    }
    
    // MARK: - Registry Management
    
    /// Unregister a field type
    /// - Parameter type: The field type to unregister
    public func unregister(type: RegistryFieldType) {
        queue.async(flags: .barrier) {
            self.factories.removeValue(forKey: type)
        }
    }
    
    /// Clear all registered field types
    public func clearAll() {
        queue.async(flags: .barrier) {
            self.factories.removeAll()
        }
    }
    
    // MARK: - Performance Monitoring
    
    /// Create field with performance timing
    /// - Parameters:
    ///   - type: The field type to create
    ///   - parameters: Configuration parameters
    ///   - completion: Completion with field and creation time
    public func createFieldWithTiming(
        type: RegistryFieldType,
        parameters: RegistryFieldParameters,
        completion: @escaping (RegistryFormFieldProtocol?, TimeInterval) -> Void
    ) {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let field = createField(type: type, parameters: parameters)
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let creationTime = endTime - startTime
        
        completion(field, creationTime)
    }
}

// MARK: - Registry Statistics
public extension FormFieldRegistry {
    
    /// Get registry statistics for performance monitoring
    struct RegistryStatistics {
        public let totalRegistrations: Int
        public let registeredTypes: [RegistryFieldType]
        public let memoryFootprint: Int // Rough estimate
    }
    
    /// Get current registry statistics
    /// - Returns: Statistics object with current registry state
    func getStatistics() -> RegistryStatistics {
        let types = registeredTypes()
        let memoryEstimate = types.count * MemoryLayout<FieldFactory>.size
        
        return RegistryStatistics(
            totalRegistrations: types.count,
            registeredTypes: types,
            memoryFootprint: memoryEstimate
        )
    }
}