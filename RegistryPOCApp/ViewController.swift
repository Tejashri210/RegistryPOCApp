//
//  ViewController.swift
//  RegistryPOCApp
//
//  Created by tejashri rote on 29/08/25.
//

import UIKit
import RxSwift
import RxCocoa

class ViewController: UIViewController {
    private let disposeBag = DisposeBag()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Test RxSwift is working
        print("RxSwift successfully integrated! 🎉")
        
        // Simple test observable
        Observable.just("Registry POC Ready")
            .subscribe(onNext: { message in
                print(message)
            })
            .disposed(by: disposeBag)
        // Do any additional setup after loading the view.
    }


}

