//
//  ViewController.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/25.

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }

    func pushAction() {
        let vc = UIViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}

