//
//  mypushuiview.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/30.
//

import UIKit
import SnapKit

class mypushuiview: UIViewController {
    // MARK: - 生命周期方法
    
    private var myhistory = MyhistoryphotoCollectionViewController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.addSubview(myhistory.view)
        
        navigationController?.isNavigationBarHidden = false
        //let appearance = UINavigationBarAppearance()
    }
    

    /// 返回按钮点击事件
    /// 关闭当前页面
    @objc private func backButtonTapped() {
        navigationController?.isNavigationBarHidden = true
        navigationController?.popViewController(animated: true)
    }
    
}
