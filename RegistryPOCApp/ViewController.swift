//
//  ViewController.swift
//  RegistryPOCApp
//
//  Created by tejashri rote on 29/08/25.
//

import UIKit

class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Registry POC - Phase 1.1"
        
        // Create button to show demo form
        let showFormButton = UIButton(type: .system)
        showFormButton.setTitle("Show Registration Form (15 fields)", for: .normal)
        showFormButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        showFormButton.backgroundColor = .systemBlue
        showFormButton.setTitleColor(.white, for: .normal)
        showFormButton.layer.cornerRadius = 8
        showFormButton.translatesAutoresizingMaskIntoConstraints = false
        showFormButton.addTarget(self, action: #selector(showDemoForm), for: .touchUpInside)
        
        // Create button for performance test
        let performanceButton = UIButton(type: .system)
        performanceButton.setTitle("Performance Test (1000+ fields)", for: .normal)
        performanceButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .medium)
        performanceButton.backgroundColor = .systemOrange
        performanceButton.setTitleColor(.white, for: .normal)
        performanceButton.layer.cornerRadius = 8
        performanceButton.translatesAutoresizingMaskIntoConstraints = false
        performanceButton.addTarget(self, action: #selector(showPerformanceTest), for: .touchUpInside)
        
        // Create info label
        let infoLabel = UILabel()
        infoLabel.text = "Phase 1.1: Protocol Layer Enhancement\nDemonstrating existing switch-based architecture"
        infoLabel.numberOfLines = 0
        infoLabel.textAlignment = .center
        infoLabel.font = .systemFont(ofSize: 14)
        infoLabel.textColor = .secondaryLabel
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Add to view
        view.addSubview(infoLabel)
        view.addSubview(showFormButton)
        view.addSubview(performanceButton)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            infoLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            infoLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -100),
            infoLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            infoLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            showFormButton.topAnchor.constraint(equalTo: infoLabel.bottomAnchor, constant: 30),
            showFormButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            showFormButton.widthAnchor.constraint(equalToConstant: 300),
            showFormButton.heightAnchor.constraint(equalToConstant: 50),
            
            performanceButton.topAnchor.constraint(equalTo: showFormButton.bottomAnchor, constant: 15),
            performanceButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            performanceButton.widthAnchor.constraint(equalToConstant: 300),
            performanceButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    // MARK: - Actions
    @objc private func showDemoForm() {
        let demoVC = DemoFormViewController()
        let navController = UINavigationController(rootViewController: demoVC)
        navController.navigationBar.prefersLargeTitles = true
        present(navController, animated: true)
    }
    
    @objc private func showPerformanceTest() {
        let performanceVC = PerformanceTestViewController(numberOfSections: 50, fieldsPerSection: 20)
        let navController = UINavigationController(rootViewController: performanceVC)
        navController.navigationBar.prefersLargeTitles = false
        present(navController, animated: true)
    }
}