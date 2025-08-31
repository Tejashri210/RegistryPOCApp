import Foundation

// MARK: - Registry Configuration
// Centralized configuration for all form field registrations
// This eliminates the need for massive switch statements
public class RegistryConfiguration {
    
    // MARK: - Configuration Methods
    
    /// Configure all field types in the registry
    /// - Parameter registry: The registry to configure
    /// - Returns: Configured registry with all field types registered
    public static func configureRegistry() -> FormFieldRegistry {
        let registry = FormFieldRegistry()
        
        // Register all field types using factory closures
        registerTextFields(in: registry)
        registerSelectionFields(in: registry)
        registerDateFields(in: registry)
        registerActionFields(in: registry)
        registerDisplayFields(in: registry)
        
        return registry
    }
    
    // MARK: - Private Registration Methods
    
    private static func registerTextFields(in registry: FormFieldRegistry) {
        // Text Field
        registry.register(type: .textField) { parameters in
            return TextFormField(parameters: parameters)
        }
        
        // Email Field
        registry.register(type: .emailField) { parameters in
            return EmailFormField(parameters: parameters)
        }
        
        // Password Field
        registry.register(type: .passwordField) { parameters in
            return PasswordFormField(parameters: parameters)
        }
        
        // Phone Field
        registry.register(type: .phoneField) { parameters in
            return PhoneFormField(parameters: parameters)
        }
    }
    
    private static func registerSelectionFields(in registry: FormFieldRegistry) {
        // Checkbox
        registry.register(type: .checkbox) { parameters in
            return CheckboxFormField(parameters: parameters)
        }
        
        // Dropdown
        registry.register(type: .dropdown) { parameters in
            return DropdownFormField(parameters: parameters)
        }
        
        // Radio Button
        registry.register(type: .radioButton) { parameters in
            return RadioButtonFormField(parameters: parameters)
        }
    }
    
    private static func registerDateFields(in registry: FormFieldRegistry) {
        // Date Picker
        registry.register(type: .datePicker) { parameters in
            return DatePickerFormField(parameters: parameters)
        }
        
        // Time Picker
        registry.register(type: .timePicker) { parameters in
            return TimePickerFormField(parameters: parameters)
        }
    }
    
    private static func registerActionFields(in registry: FormFieldRegistry) {
        // Button
        registry.register(type: .button) { parameters in
            return ButtonFormField(parameters: parameters)
        }
        
        // Alert Button
        registry.register(type: .alertButton) { parameters in
            return AlertButtonFormField(parameters: parameters)
        }
    }
    
    private static func registerDisplayFields(in registry: FormFieldRegistry) {
        // Label
        registry.register(type: .label) { parameters in
            return LabelFormField(parameters: parameters)
        }
        
        // Header
        registry.register(type: .header) { parameters in
            return HeaderFormField(parameters: parameters)
        }
        
        // Divider
        registry.register(type: .divider) { parameters in
            return DividerFormField(parameters: parameters)
        }
        
        // Banner
        registry.register(type: .banner) { parameters in
            return BannerFormField(parameters: parameters)
        }
    }
}

// MARK: - Performance Testing Configuration
public extension RegistryConfiguration {
    
    /// Configure registry with performance monitoring
    /// - Returns: Registry configured for performance testing
    static func configureForPerformanceTesting() -> FormFieldRegistry {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let registry = configureRegistry()
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let configurationTime = endTime - startTime
        
        print("🔧 Registry Configuration Time: \(String(format: "%.4f", configurationTime))s")
        print("📊 Registered Field Types: \(registry.registrationCount())")
        
        return registry
    }
}

// MARK: - Registry Validation
public extension RegistryConfiguration {
    
    /// Validate that all expected field types are registered
    /// - Parameter registry: The registry to validate
    /// - Returns: Validation result with details
    struct RegistryValidationResult {
        public let isValid: Bool
        public let registeredTypes: Set<RegistryFieldType>
        public let missingTypes: Set<RegistryFieldType>
        public let extraTypes: Set<RegistryFieldType>
    }
    
    static func validateRegistry(_ registry: FormFieldRegistry) -> RegistryValidationResult {
        let expectedTypes = Set(RegistryFieldType.allCases)
        let registeredTypes = Set(registry.registeredTypes())
        
        let missingTypes = expectedTypes.subtracting(registeredTypes)
        let extraTypes = registeredTypes.subtracting(expectedTypes)
        
        let isValid = missingTypes.isEmpty && extraTypes.isEmpty
        
        return RegistryValidationResult(
            isValid: isValid,
            registeredTypes: registeredTypes,
            missingTypes: missingTypes,
            extraTypes: extraTypes
        )
    }
}