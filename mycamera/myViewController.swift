//
//  myViewController.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/29.
//

//开始界面，控制首页左右滑动




// MARK: 文件说明
/// 本文件实现了应用的"我的"页面视图控制器
///
/// 功能概述：
/// - 实现类似微信底部标签页的切换效果
/// - 使用横向滚动的UICollectionView实现页面切换
/// - 支持嵌入子视图控制器（首页和写真页面）
/// - 实现悬浮式Tab栏，支持点击切换和滑动切换

import UIKit

// MARK: 页面Cell
/// TabCellPage - 用于嵌入子视图控制器的自定义Cell
///
/// 说明：
/// - 继承自UICollectionViewCell，作为页面容器
/// - 负责管理嵌入的子视图控制器的生命周期
/// - 实现Cell复用时的清理逻辑
class TabCellPage: UICollectionViewCell {
    
    /// Cell的复用标识符
    ///
    /// 说明：
    /// - static属性属于类本身，而不是实例
    /// - 用于在UICollectionView中注册和复用Cell
    static var reuseIdentifier = "mycollectviewcell"
    
    /// 存储嵌入的子视图控制器
    private var embeddedVC: UIViewController?
    
    /// 初始化方法（使用frame）
    ///
    /// 参数：
    /// - frame: Cell的初始位置和大小
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    /// 初始化方法（使用Storyboard/Coder）
    ///
    /// 参数：
    /// - coder: NSCoder对象，用于从归档数据解码
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// 嵌入子视图控制器的方法
    ///
    /// 功能：
    /// 1. 移除旧的子视图控制器（避免复用冲突）
    /// 2. 添加新的子视图控制器
    /// 3. 将子VC的view添加到Cell的contentView
    /// 4. 配置子VC的view布局
    ///
    /// 参数：
    /// - vc: 要嵌入的子视图控制器
    /// - parentVC: 父视图控制器（通常是myViewController）
    func embedViewController(_ vc: UIViewController, parentVC: UIViewController) {
        // 步骤1：先移除旧的子VC（避免复用冲突）
        // 使用if let安全解包optional类型
        // Swift的optional解包比C++的指针检查更安全
        if let oldVC = embeddedVC {
            // 通知父控制器即将移除子控制器
            oldVC.willMove(toParent: nil)
            
            // 从视图层级中移除子VC的view
            oldVC.view.removeFromSuperview()
            
            // 从父控制器中移除子控制器
            oldVC.removeFromParent()
        }
        
        // 步骤2：添加新的子VC
        // 保存新的子VC引用
        embeddedVC = vc
        
        // 将子VC添加到父VC的子控制器列表中
        // 类似C++的parent->addChild(child)
        parentVC.addChild(vc)
        
        // 将子VC的view添加到Cell的contentView
        contentView.addSubview(vc.view)
        
        // 步骤3：配置子VC的view布局
        // VC的view铺满cell的contentView
        vc.view.frame = contentView.bounds
        
        // 设置自动调整掩码，适配cell尺寸变化
        // flexibleWidth和flexibleHeight表示view会随父view调整大小
        // 类似C++的布局策略
        vc.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // 通知父控制器子控制器已添加完成
        vc.didMove(toParent: parentVC)
    }
    
    /// Cell复用前的清理方法
    ///
    /// 说明：
    /// - UICollectionView在复用Cell前会调用此方法
    /// - 用于清理Cell的状态，避免复用冲突
    /// - 移除嵌入的子VC，释放资源
    override func prepareForReuse() {
        super.prepareForReuse()
        
        // 检查是否有嵌入的子VC
        if let vc = embeddedVC {
            // 通知父控制器即将移除子控制器
            vc.willMove(toParent: nil)
            
            // 从视图层级中移除子VC的view
            vc.view.removeFromSuperview()
            
            // 从父控制器中移除子控制器
            vc.removeFromParent()
            
            // 清空引用，让ARC自动释放内存
            embeddedVC = nil
        }
    }
}

// MARK: 主页面
/// myViewController - "我的"页面主视图控制器
///
/// 说明：
/// - 继承自UIViewController，实现"我的"页面
/// - 遵循多个协议：UICollectionViewDataSource、UICollectionViewDelegateFlowLayout、UIScrollViewDelegate
/// - 实现横向滚动的页面切换效果
class myViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    // MARK: - 属性定义
    
    /// UICollectionView实例
    private var collectionView: UICollectionView!
    
    /// UICollectionView的布局对象
    private var collectionViewLayout: UICollectionViewFlowLayout!
    
    // MARK: - 紧凑悬浮Tab栏属性
    
    /// Tab栏容器视图
    private let tabContainer = UIView()
    
    /// Tab按钮数组
    private var tabButtons: [UIButton] = []
    
    /// Tab标题数组
    private let tabTitles = ["首页", "写真"]
    
    /// Tab图标数组
    private let tabIcons = ["house.fill", "camera"]
    
    // MARK: - 生命周期方法
    
    /// 视图加载完成后的初始化方法
    ///
    /// 说明：
    /// - 在视图加载完成后自动调用
    /// - 执行一次性初始化操作
    /// - 设置CollectionView和悬浮Tab栏
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 隐藏导航栏，因为页面有自己的悬浮Tab栏
        navigationController?.isNavigationBarHidden = true
        
        // 设置CollectionView
        setupCollectionView()
        
        // 设置悬浮Tab栏
        setupFloatingTabBar()
        
        // 默认选中第一个Tab（首页）
        selectTab(at: 0, animated: false)
    }
    
    /// 视图将要显示时调用
    ///
    /// 说明：
    /// - 每次页面即将显示时都会调用
    /// - 确保导航栏始终保持隐藏状态
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.isNavigationBarHidden = true
    }
    
    // MARK: - 初始化CollectionView
    
    /// 初始化CollectionView（保持全屏）
    ///
    /// 功能：
    /// 1. 创建FlowLayout布局对象
    /// 2. 配置横向滚动
    /// 3. 创建CollectionView实例
    /// 4. 注册自定义Cell
    /// 5. 配置CollectionView属性
    /// 6. 添加到视图层级并设置约束
    private func setupCollectionView() {
        // 步骤1：创建FlowLayout布局对象
        collectionViewLayout = UICollectionViewFlowLayout()
        
        // 设置滚动方向为横向
        // .horizontal表示横向滚动，.vertical表示纵向滚动
        collectionViewLayout.scrollDirection = .horizontal
        
        // 设置Cell之间的最小间距
        // minimumLineSpacing：同一行（横向滚动时）相邻Cell的间距
        // minimumInteritemSpacing：同一列相邻Cell的间距
        // 设置为0表示Cell之间没有间距
        collectionViewLayout.minimumLineSpacing = 0
        collectionViewLayout.minimumInteritemSpacing = 0
        
        // 步骤2：创建CollectionView实例
        // frame: view.bounds - 使用父视图的bounds作为初始frame
        // collectionViewLayout: 使用上面创建的FlowLayout
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: collectionViewLayout)
        
        // 步骤3：设置代理
        // delegate: 处理CollectionView的交互事件（如点击、滚动）
        // dataSource: 提供CollectionView的数据（Cell数量、Cell内容）
        // Swift的代理模式类似C++的观察者模式
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // 步骤4：注册自定义Cell
        // 注册TabCellPage类，使用reuseIdentifier标识
        // 类似C++的对象池模式，提高性能
        collectionView.register(TabCellPage.self, forCellWithReuseIdentifier: TabCellPage.reuseIdentifier)
        
        // 步骤5：配置CollectionView属性
        // isPagingEnabled: 启用分页滚动，一次滚动一整页
        collectionView.isPagingEnabled = true
        collectionView.isScrollEnabled = false
        // 隐藏滚动指示器
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        
        // 禁用弹性滚动
        collectionView.bounces = false
        
        // 步骤6：添加到视图层级
        view.addSubview(collectionView)
        
        // 步骤7：设置Auto Layout约束
        // 禁用AutoresizingMask转换，启用Auto Layout
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        // 激活约束，让CollectionView铺满屏幕
        NSLayoutConstraint.activate([
            // 顶部与父视图顶部对齐
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            // 左侧与父视图左侧对齐
            collectionView.leftAnchor.constraint(equalTo: view.leftAnchor),
            // 右侧与父视图右侧对齐
            collectionView.rightAnchor.constraint(equalTo: view.rightAnchor),
            // 底部与父视图底部对齐
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // MARK: - 悬浮Tab栏
    
    /// 设置悬浮Tab栏（保持原有逻辑）
    ///
    /// 功能：
    /// 1. 创建胶囊状容器（半透明背景、圆角、阴影）
    /// 2. 配置容器布局（底部居中）
    /// 3. 创建Tab按钮（图标+文字）
    /// 4. 配置按钮布局和交互
    private func setupFloatingTabBar() {
        // 步骤1：胶囊容器样式（半透明）
        // 设置背景色为白色，透明度为0.6
        // withAlphaComponent(0.6)表示60%不透明度
        tabContainer.backgroundColor = .white.withAlphaComponent(0.6)
        
        // 设置圆角半径为25，实现胶囊形状
        // layer.cornerRadius是CALayer的属性，用于实现圆角
        tabContainer.layer.cornerRadius = 25
        
        // 设置阴影效果
        // shadowColor: 阴影颜色（黑色）
        tabContainer.layer.shadowColor = UIColor.black.cgColor
        
        // shadowOffset: 阴影偏移量（向下偏移2像素）
        tabContainer.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        // shadowOpacity: 阴影透明度（15%）
        tabContainer.layer.shadowOpacity = 0.15
        
        // shadowRadius: 阴影模糊半径（4像素）
        tabContainer.layer.shadowRadius = 4
        
        // 将容器添加到视图层级
        view.addSubview(tabContainer)
        
        // 步骤2：容器布局
        // 禁用AutoresizingMask转换，启用Auto Layout
        tabContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // 激活约束
        NSLayoutConstraint.activate([
            // 水平居中对齐
            tabContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            // 底部约束：距离安全区域底部15像素
            // safeAreaLayoutGuide: 考虑刘海屏和底部指示器
            tabContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -15),
            
            // 高度固定为50像素
            tabContainer.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        // 步骤3：Tab按钮
        let buttonWidth: CGFloat = 100 // 每个按钮的宽度
        
        // 遍历tabTitles数组，创建对应的按钮
        // enumerated()返回(index, element)元组
        // Swift的for-in循环比C++的for循环更简洁
        for (index, title) in tabTitles.enumerated() {
            // 创建自定义按钮
            let button = UIButton(type: .custom)
            
            // 设置圆角半径为25，实现圆形按钮
            button.layer.cornerRadius = 25
            
            // 启用裁剪，确保子视图不会超出圆角边界
            button.clipsToBounds = true
            
            // 配置按钮样式
            // UIButton.Configuration是iOS 15+的新API
            var config = UIButton.Configuration.plain()
            
            // 设置图标（使用SF Symbols）
            config.image = UIImage(systemName: tabIcons[index])
            
            // 设置图标和文字的间距
            config.imagePadding = 4
            
            // 设置标题
            config.title = title
            
            // 设置默认文字颜色
            config.baseForegroundColor = .darkGray
            
            // 应用配置
            button.configuration = config
            
            // 设置不同状态下的文字颜色
            // .normal: 默认状态
            button.setTitleColor(.darkGray, for: .normal)
            
            // .selected: 选中状态
            button.setTitleColor(.black, for: .selected)
            
            // 设置按钮的tag，用于标识是哪个按钮
            // 类似C++的ID或索引
            button.tag = index
            
            // 添加点击事件
            // #selector: Swift的选择器语法，类似C++的函数指针
            button.addTarget(self, action: #selector(tabButtonTapped(_:)), for: .touchUpInside)
            
            // 将按钮添加到容器
            tabContainer.addSubview(button)
            
            // 按钮布局
            button.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                // 左侧约束：根据索引计算位置
                button.leftAnchor.constraint(equalTo: tabContainer.leftAnchor, constant: CGFloat(index) * buttonWidth),
                
                // 顶部与容器顶部对齐
                button.topAnchor.constraint(equalTo: tabContainer.topAnchor),
                
                // 宽度固定为100像素
                button.widthAnchor.constraint(equalToConstant: buttonWidth),
                
                // 高度与容器高度一致
                button.heightAnchor.constraint(equalTo: tabContainer.heightAnchor)
            ])
            
            // 将按钮添加到数组
            tabButtons.append(button)
        }
        
        // 步骤4：设置容器宽度
        // 容器宽度 = 按钮宽度 × 按钮数量
        tabContainer.widthAnchor.constraint(equalToConstant: buttonWidth * CGFloat(tabTitles.count)).isActive = true
    }
    
    // MARK: - CollectionView数据源
    
    /// 计算Cell的尺寸
    ///
    /// 参数：
    /// - collectionView: CollectionView对象
    /// - collectionViewLayout: 布局对象
    /// - indexPath: Cell的索引路径
    ///
    /// 返回值：
    /// - CGSize: Cell的尺寸
    ///
    /// 说明：
    /// - 返回CollectionView的bounds.size，使Cell尺寸等于CollectionView尺寸
    /// - 实现全屏Cell的效果
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Cell尺寸 = CollectionView尺寸（全屏）
        return collectionView.bounds.size
    }
    
    /// 返回Cell的数量
    ///
    /// 参数：
    /// - collectionView: CollectionView对象
    /// - section: 分区索引
    ///
    /// 返回值：
    /// - Int: Cell的数量
    ///
    /// 说明：
    /// - 返回tabTitles.count，即Tab的数量
    /// - 本例中返回2（首页+写真）
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return tabTitles.count // 2个cell（首页+写真）
    }
    
    /// 配置Cell的内容
    ///
    /// 参数：
    /// - collectionView: CollectionView对象
    /// - indexPath: Cell的索引路径
    ///
    /// 返回值：
    /// - UICollectionViewCell: 配置好的Cell
    ///
    /// 说明：
    /// - 根据indexPath.item判断是哪个Cell
    /// - item == 0: 首页（随机背景）
    /// - item == 1: 写真（嵌入photoview）
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // 从复用池中获取Cell
        // as!强制类型转换为TabCellPage
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: TabCellPage.reuseIdentifier, for: indexPath) as! TabCellPage
        
        if indexPath.item == 0 {
            // 左侧cell（首页）：保留原有随机背景样式
            cell.backgroundColor = UIColor.randomColor
            
            // 清空可能存在的嵌入VC，避免复用冲突
            // 创建一个空的VC作为占位符
            cell.embedViewController(UIViewController(), parentVC: self)
        } else if indexPath.item == 1 {
            // 右侧cell：嵌入你写好的photoview
            // 创建photoview实例
            let photoVC = photoview()
            
            // 嵌入到cell中
            cell.embedViewController(photoVC, parentVC: self)
        }
        
        return cell
    }
    
    // MARK: - 滚动约束+Tab联动逻辑
    
    /// 监听滚动事件，限制滚动范围
    ///
    /// 参数：
    /// - scrollView: 滚动视图对象
    ///
    /// 功能：
    /// - 限制CollectionView的滚动范围
    /// - 防止用户滚动到边界之外
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // 计算最大水平偏移量
        // bounds.width: CollectionView的宽度
        // numberOfItems: Cell的数量
        // maxOffsetX = 宽度 × (Cell数量 - 1)
        let maxOffsetX = collectionView.bounds.width * CGFloat(collectionView.numberOfItems(inSection: 0) - 1)
        
        // 保存当前的垂直偏移量，避免水平滚动时影响垂直位置
        let currentY = scrollView.contentOffset.y
        
        // 检查是否向左滚动超出边界
        if scrollView.contentOffset.x < 0 {
            // 强制将水平偏移量设置为0，保持垂直偏移量不变
            scrollView.contentOffset = CGPoint(x: 0, y: currentY)
        } else if scrollView.contentOffset.x > maxOffsetX {
            // 检查是否向右滚动超出边界
            // 强制将水平偏移量设置为最大值，保持垂直偏移量不变
            scrollView.contentOffset = CGPoint(x: maxOffsetX, y: currentY)
        }
        
        // 垂直滚动限制（如果有必要）
        if scrollView.contentOffset.y < -40.75 {
            // 只限制垂直方向，保持水平位置不变
            scrollView.contentOffset = CGPoint(x: scrollView.contentOffset.x, y: -40.75)
        }
    }
    
    /// 滚动减速完成后，更新Tab选中状态
    ///
    /// 参数：
    /// - scrollView: 滚动视图对象
    ///
    /// 功能：
    /// - 计算当前显示的页面索引
    /// - 更新Tab按钮的选中状态
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        // 计算当前页面索引
        // contentOffset.x: 当前水平偏移量
        // bounds.width: 每页的宽度
        // 相除得到当前页面的索引
        let currentIndex = Int(collectionView.contentOffset.x / collectionView.bounds.width)
        
        // 更新Tab选中状态
        selectTab(at: currentIndex, animated: true)
    }
    
    /// Tab按钮点击事件
    ///
    /// 参数：
    /// - sender: 被点击的按钮
    ///
    /// 功能：
    /// - 滚动到对应的页面
    /// - 更新Tab按钮的选中状态
    @objc private func tabButtonTapped(_ sender: UIButton) {
        // 获取目标页面的索引
        let targetIndex = sender.tag
        
        // 计算目标页面的水平偏移量
        let targetOffsetX = collectionView.bounds.width * CGFloat(targetIndex)
        
        // 保存当前的垂直偏移量，避免水平滚动时影响垂直位置
        let currentY = collectionView.contentOffset.y
        
        // 滚动到目标页面，保持垂直偏移量不变
        collectionView.setContentOffset(CGPoint(x: targetOffsetX, y: currentY), animated: true)
        
        // 更新Tab选中状态
        selectTab(at: targetIndex, animated: true)
    }
    
    /// 更新Tab按钮的选中状态
    ///
    /// 参数：
    /// - index: 要选中的Tab索引
    /// - animated: 是否使用动画
    ///
    /// 功能：
    /// - 遍历所有Tab按钮
    /// - 根据索引设置按钮的选中状态
    /// - 更新按钮的背景色
    private func selectTab(at index: Int, animated: Bool) {
        // 遍历所有Tab按钮
        for (btnIndex, button) in tabButtons.enumerated() {
            // 判断是否是当前选中的按钮
            let isSelected = btnIndex == index
            
            if animated {
                // 使用动画更新状态
                // duration: 动画持续时间（0.2秒）
                UIView.animate(withDuration: 0.2) {
                    // 设置按钮的选中状态
                    button.isSelected = isSelected
                    
                    // 更新背景色
                    // 选中时：浅灰色背景（70%不透明度）
                    // 未选中时：透明背景
                    button.backgroundColor = isSelected ? UIColor.systemGray6.withAlphaComponent(0.7) : .clear
                }
            } else {
                // 不使用动画，直接更新状态
                button.isSelected = isSelected
                button.backgroundColor = isSelected ? UIColor.systemGray6.withAlphaComponent(0.7) : .clear
            }
        }
    }
}

// MARK: - 随机颜色扩展
/// UIColor扩展 - 生成随机颜色
extension UIColor {
    /// 随机颜色属性
    /// 返回值：
    /// - UIColor: 随机生成的颜色
    class var randomColor: UIColor {
        get {
            // 生成随机红色值（0-255）并转换为0-1
            let red = CGFloat(arc4random()%256)/255.0
            
            // 生成随机绿色值（0-255）并转换为0-1
            let green = CGFloat(arc4random()%256)/255.0
            
            // 生成随机蓝色值（0-255）并转换为0-1
            let blue = CGFloat(arc4random()%256)/255.0
            
            // 创建并返回RGB颜色
            // alpha = 1.0表示完全不透明
            return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
        }
    }
}
