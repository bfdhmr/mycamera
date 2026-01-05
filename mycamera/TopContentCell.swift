//
//  TopContentCell.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/29.
//

import UIKit

// MARK: 顶部内容Cell
class TopContentCell: UICollectionViewCell {
    static var reuseIdentifier = "topContentCell"
    
    private let adImageView = UIImageView(image: UIImage(named: "AdBackground"))
    // 广告栏
    private let adVC = MyAdViewController()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .white
        
        // 设置广告栏，从屏幕最顶部（包括状态栏区域）开始
        addSubview(adVC.view)
        adVC.view.frame = CGRect(
            x: 0,
            y: 0,
            width: bounds.width,
            height: 284
        )
        
//        // 设置分类选择器
//        addSubview(manychooseVC.view)
//        manychooseVC.view.frame = CGRect(
//            x: 0,
//            y: 300,
//            width: bounds.width,
//            height: 30
//        )
    }
}
