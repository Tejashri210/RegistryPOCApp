import UIKit
import RxSwift
import RxCocoa

// MARK: - Button Form Field
public class ButtonFormField: BaseFormField, InteractiveRegistryFormFieldProtocol {
    
    public var onTap: PublishSubject<Void>?
    public var isEnabledObservable: Observable<Bool>?
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.onTap = parameters.rxTapSubject
        self.isEnabledObservable = parameters.rxEnabledObservable
        super.init(parameters: parameters)
        
        // Setup enabled state binding
        setupEnabledBinding()
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let buttonCell = cell as? RegistryButtonTableViewCell else {
            return
        }
        
        // Configure cell with button data
        buttonCell.button.setTitle(label, for: UIControl.State.normal)
        buttonCell.button.isEnabled = isEnabled
        
        // Setup button tap handling
        setupButtonTapBinding(buttonCell.button)
    }
    
    // MARK: - Private Methods
    private func setupButtonTapBinding(_ button: UIButton) {
        guard let tapSubject = onTap else { return }
        
        // Bind button tap to RxSwift subject
        button.rx.tap
            .bind(to: tapSubject)
            .disposed(by: disposeBag)
    }
    
    private func setupEnabledBinding() {
        guard let enabledObservable = isEnabledObservable else { return }
        
        // Bind enabled observable to field state
        enabledObservable
            .subscribe(onNext: { [weak self] enabled in
                self?.isEnabled = enabled
            })
            .disposed(by: disposeBag)
    }
}

// MARK: - Alert Button Form Field
public class AlertButtonFormField: BaseFormField, InteractiveRegistryFormFieldProtocol {
    
    public var onTap: PublishSubject<Void>?
    public var isEnabledObservable: Observable<Bool>?
    
    private let alertMessage: String
    
    // MARK: - Initialization
    public override init(parameters: RegistryFieldParameters) {
        self.onTap = parameters.rxTapSubject
        self.isEnabledObservable = parameters.rxEnabledObservable
        self.alertMessage = parameters.message ?? "Alert"
        super.init(parameters: parameters)
        
        // Setup enabled state binding
        setupEnabledBinding()
    }
    
    // MARK: - Cell Configuration
    public override func configureCell(_ cell: UITableViewCell, at indexPath: IndexPath) {
        super.configureCell(cell, at: indexPath)
        
        guard let buttonCell = cell as? RegistryButtonTableViewCell else {
            return
        }
        
        // Configure cell with alert button data
        buttonCell.button.setTitle(label, for: UIControl.State.normal)
        buttonCell.button.isEnabled = isEnabled
        buttonCell.button.setTitleColor(.systemRed, for: UIControl.State.normal)
        
        // Setup alert button tap handling
        setupAlertButtonTapBinding(buttonCell.button)
    }
    
    // MARK: - Private Methods
    private func setupAlertButtonTapBinding(_ button: UIButton) {
        button.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.showAlert()
                self?.onTap?.onNext(())
            })
            .disposed(by: disposeBag)
    }
    
    private func showAlert() {
        guard let viewController = findViewController() else { return }
        
        let alert = UIAlertController(
            title: label,
            message: alertMessage,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        viewController.present(alert, animated: true)
    }
    
    private func setupEnabledBinding() {
        guard let enabledObservable = isEnabledObservable else { return }
        
        // Bind enabled observable to field state
        enabledObservable
            .subscribe(onNext: { [weak self] enabled in
                self?.isEnabled = enabled
            })
            .disposed(by: disposeBag)
    }
    
    private func findViewController() -> UIViewController? {
        // Helper method to find the current view controller
        // This would be passed in through a delegate or context in a real implementation
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return nil
        }
        
        return window.rootViewController?.topMostViewController()
    }
}

// MARK: - UIViewController Extension for Finding Top ViewController
private extension UIViewController {
    func topMostViewController() -> UIViewController {
        if let presentedViewController = presentedViewController {
            return presentedViewController.topMostViewController()
        }
        
        if let navigationController = self as? UINavigationController {
            return navigationController.visibleViewController?.topMostViewController() ?? self
        }
        
        if let tabBarController = self as? UITabBarController {
            return tabBarController.selectedViewController?.topMostViewController() ?? self
        }
        
        return self
    }
}