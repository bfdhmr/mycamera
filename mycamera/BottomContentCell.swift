//
//  BottomContentCell.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/29.
//

//中间的分类选择栏及下方图片


import UIKit

// MARK: 底部图片网格Cell
class BottomContentCell: UICollectionViewCell {
    static var reuseIdentifier = "bottomContentCell"
    
    // 内部CollectionView组件
    private var collectionView: UICollectionView!
    private var collectionViewLayout: UICollectionViewFlowLayout!
    
    // 图片数据
    private let numberOfImages = 32
    private let columns = 2
    
    // Section Header高度
    private let sectionHeaderHeight: CGFloat = 30
    
    // 使用mychooseColltroller作为Section Header
    private let manychooseVC = mychooseColltroller()
    private var parentViewController: UIViewController? // 用于管理childViewController
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .white
        
        // 配置内部CollectionView布局
        collectionViewLayout = UICollectionViewFlowLayout()
        collectionViewLayout.scrollDirection = .vertical
        collectionViewLayout.minimumLineSpacing = 16
        collectionViewLayout.minimumInteritemSpacing = 4
        collectionViewLayout.sectionInset = UIEdgeInsets(top: 16, left: 8, bottom: 16, right: 8)
        
        // 设置Section Header大小
        collectionViewLayout.headerReferenceSize = CGSize(width: bounds.width, height: sectionHeaderHeight)
        
        // 启用Sticky Header功能，使Header在滚动时固定在顶部
        collectionViewLayout.sectionHeadersPinToVisibleBounds = true
        
        // 初始化内部CollectionView
        collectionView = UICollectionView(frame: bounds, collectionViewLayout: collectionViewLayout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ImageCell.self, forCellWithReuseIdentifier: ImageCell.reuseIdentifier)
        // 注册Section Header
        collectionView.register(SectionHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: SectionHeaderView.reuseIdentifier)
        
        // 设置CollectionView属性
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.backgroundColor = .white
        collectionView.bounces = false
        collectionView.isScrollEnabled = true // 允许内部滚动，以便Sticky Header正常工作
        
        addSubview(collectionView)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        collectionView.frame = bounds
    }
    
    // 当cell被添加到父视图控制器时调用
    func setupWithParentViewController(_ parentVC: UIViewController) {
        parentViewController = parentVC
        
        // 将manychooseVC添加为子视图控制器
        parentVC.addChild(manychooseVC)
        manychooseVC.didMove(toParent: parentVC)
    }
    
    // 当cell从父视图控制器移除时调用
    func removeFromParentViewController() {
        manychooseVC.willMove(toParent: nil)
        manychooseVC.removeFromParent()
        parentViewController = nil
    }
}


// MARK: BottomContentCell的CollectionViewDelegate和DataSource
extension BottomContentCell: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return numberOfImages
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ImageCell.reuseIdentifier, for: indexPath) as! ImageCell
        
        // 设置图片名称
        let imageName = "image-\(indexPath.item)"

        cell.imageView.image = UIImage(named: imageName)
        
        cell.layer.cornerRadius = 16
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 计算图片Cell大小
        let leftRightPadding: CGFloat = 8 * 2
        let middleSpacing: CGFloat = 4
        let availableWidth = bounds.width - leftRightPadding
        let cellWidth = (availableWidth - middleSpacing) / CGFloat(columns)
        return CGSize(width: cellWidth, height: 298)
    }
    
    // 配置Section Header
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: SectionHeaderView.reuseIdentifier, for: indexPath)
            
            // 确保manychooseVC.view已经添加到headerView
            if manychooseVC.view.superview != headerView {
                // 移除旧的父视图
                manychooseVC.view.removeFromSuperview()
                // 添加到headerView
                headerView.addSubview(manychooseVC.view)
            }
            
            // 设置manychooseVC.view的frame与headerView一致
            manychooseVC.view.frame = headerView.bounds
            
            return headerView
        }
        
        fatalError("Unexpected supplementary view kind: \(kind)")
    }
}
