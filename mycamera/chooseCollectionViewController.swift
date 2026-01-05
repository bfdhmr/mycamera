//
//  myViewController.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/25.
//

//中间的分类选择栏


import UIKit

class chooseCell:UICollectionViewCell{
    static var reuseIdentifier = "mychoosecollectviewcell"
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
        contentView.layer.cornerRadius = 12
    }
}

class mychooseColltroller: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UICollectionViewDelegate {

    private var collectionView:UICollectionView!
    private var collectionViewLayout:UICollectionViewFlowLayout!
    private var selectedIndex: Int = 0 // 跟踪当前选中的item索引
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // 1. 初始化流式布局，核心：设置水平滚动方向
        collectionViewLayout = UICollectionViewFlowLayout()
        collectionViewLayout.scrollDirection = .horizontal // 水平滚动（决定cell水平排列）
        collectionViewLayout.minimumLineSpacing = 8 // cell之间的水平间距（可调整）
        collectionViewLayout.minimumInteritemSpacing = 0 // 同一行内item的间距（水平布局下无效）
        collectionViewLayout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16) // 左右内边距，优化显示
        
        // 2. 初始化collectionView
        collectionView =  UICollectionView(frame: CGRect.zero, collectionViewLayout: collectionViewLayout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(chooseCell.self, forCellWithReuseIdentifier: chooseCell.reuseIdentifier)
        collectionView.backgroundColor = .clear
        
        // 3. 关闭不必要的属性，优化水平滚动体验
        collectionView.isPagingEnabled = false // 小尺寸cell不需要分页
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        //collectionView.bounces = false // 关闭回弹
        
        view.addSubview(collectionView)
        // 开启自动布局（替代frame），更适配不同屏幕
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: view.topAnchor, constant: 0), // 填充整个view顶部
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0) // 填充整个view底部
        ])
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 60, height: 38)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 6 // 6个cell，会水平排成一行
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: chooseCell.reuseIdentifier, for: indexPath) as! chooseCell
        
        let titles = ["推荐", "热门", "韩杂", "韩系", "汉服", "分类"]
        cell.titleLabel.text = titles[indexPath.item]
        
        // 根据选中状态设置样式
        if indexPath.item == selectedIndex {
            cell.contentView.backgroundColor = UIColor(red: 0.196, green: 0.847, blue: 0.345, alpha: 1.0) // 绿色背景
            cell.titleLabel.textColor = .black // 黑色文字
        } else {
            cell.contentView.backgroundColor = .white // 白色背景
            cell.titleLabel.textColor = .black // 黑色文字
        }
        
        return cell
    }
    
    // 处理cell点击事件
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 更新选中索引
        selectedIndex = indexPath.item
        // 刷新collectionView以更新选中状态
        collectionView.reloadData()
    }
}
