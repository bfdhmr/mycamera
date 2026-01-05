//
//  photoview.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/26.
//

//



//  主要学习内容包括：
//  1. UICollectionView的高级用法（多Section、自定义Cell、Section Header）
//  2. 自定义导航栏实现及固定效果
//  3. 滚动视图的约束和内容偏移控制
//  4. Sticky Header实现
//  5. 导航栏透明度随滚动变化的效果

import UIKit

// MARK: 图片Cell - 用于显示网格中的图片
/// 自定义CollectionViewCell，用于在图片网格中显示单张图片
/// 包含一个UIImageView，设置为填充整个Cell并带有圆角效果
class ImageCell: UICollectionViewCell {
    /// 重用标识符，用于CollectionView注册和复用Cell
    static var reuseIdentifier = "imageCell"
    
    /// 图片视图，用于显示图片内容
    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill // 图片填充模式：保持比例填充整个视图
        imageView.clipsToBounds = true // 裁剪超出边界的部分，确保圆角效果
        imageView.layer.cornerRadius = 10 // 设置圆角半径为10px
        imageView.translatesAutoresizingMaskIntoConstraints = false // 允许使用Auto Layout约束
        return imageView
    }()
    
    /// 初始化方法（代码创建）
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI() // 初始化UI
    }
    
    /// 初始化方法（IB创建）- 未实现
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// 设置Cell的UI布局
    private func setupUI() {
        contentView.addSubview(imageView) // 将图片视图添加到Cell的contentView
        
        // 使用Auto Layout约束，将图片视图填充整个Cell
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
}

// MARK: Section Header视图 - 用于分类选择栏
/// 自定义Section Header视图，作为分类选择控制器的容器
/// 用于实现图片网格的Sticky Header效果
class SectionHeaderView: UICollectionReusableView {
    /// 重用标识符，用于CollectionView注册和复用Header
    static var reuseIdentifier = "sectionHeaderView"
    
    /// 初始化方法（代码创建）
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    /// 初始化方法（IB创建）- 未实现
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: 主视图控制器 - 页面核心逻辑
/// 主视图控制器，管理整个页面的布局和交互
/// 实现了图片展示、广告栏、分类选择和自定义导航栏等功能
class photoview: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    // MARK: 属性定义
    /// 主CollectionView，用于展示整个页面的内容（广告栏、图片网格）
    private var mainCollectionView: UICollectionView!
    /// 主CollectionView的布局管理器
    private var mainCollectionViewLayout: UICollectionViewFlowLayout!
    
    /// 分类选择控制器，作为图片网格的Section Header
    private let manychooseVC = mychooseColltroller()
    /// Section Header的固定高度
    private let sectionHeaderHeight: CGFloat = 30
    
    /// 自定义导航栏控制器，显示在页面顶部
    private let tabViewController = thetabview()
    
    static var myjson:[historyphoto] = []
    static let myhistoryfile = "gethistoryphoto"
    static var myhistoryphotocount = 0
    let defaults = UserDefaults.standard
    static var myhistorycansee:Bool = false
    
    // MARK: 视图生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图布局属性
//        edgesForExtendedLayout = .all // 允许内容延伸到状态栏区域
//        automaticallyAdjustsScrollViewInsets = false // 禁止系统自动调整滚动视图的insets
        // 初始化UI组件
        setupMainCollectionView() // 设置主CollectionView
        setupTabViewController() // 设置自定义导航栏
        
        initmyhistoryjson()
        
        // 设置页面标题
        //title = "this page"
    }
    
    /// A viewWillAppear viewDidAppear
    /// viewWillDisappear viewDidDisappear
    ///
    ///
    /// B viewWillAppear viewDidAppear
    /// viewWillDisappear viewDidDisappear
    ///
    
    private func initmyhistoryjson(){
        guard let historyjson = JSONCacheManager.loadJSONFromCache(
            fileName: photoview.myhistoryfile,
            type: [historyphoto].self
        ) else {
            // 处理nil的情况（如打印日志）
            print("未读取到历史数据")
            return
        }
        // 解包后可安全调用append
        photoview.myjson.append(contentsOf: historyjson)
        photoview.myhistoryphotocount = photoview.myjson.count
        photoview.myhistorycansee = defaults.bool(forKey: "historycansee")
    }
    
    
    // MARK: 设置主CollectionView（管理两个大Cell）
    private func setupMainCollectionView() {
        // MARK: 配置布局管理器
        // 初始化流式布局
        mainCollectionViewLayout = UICollectionViewFlowLayout()
        mainCollectionViewLayout.scrollDirection = .vertical // 垂直滚动方向
        mainCollectionViewLayout.minimumLineSpacing = 4 // 垂直方向（同一列）相邻Cell的最小间距
        mainCollectionViewLayout.minimumInteritemSpacing = 4 // 水平方向（同一行）相邻Cell的最小间距
        
        // 启用Sticky Header效果，使分类选择栏在滚动时固定在顶部
        mainCollectionViewLayout.sectionHeadersPinToVisibleBounds = true
        
        // MARK: 初始化CollectionView
        mainCollectionView = UICollectionView(frame: view.bounds, collectionViewLayout: mainCollectionViewLayout)
        mainCollectionView.delegate = self // 设置代理（同时处理UICollectionViewDelegate和UIScrollViewDelegate）
        mainCollectionView.dataSource = self // 设置数据源
        
        // MARK: 注册Cell和Header
        // 注册广告Cell
        mainCollectionView.register(TopContentCell.self, forCellWithReuseIdentifier: TopContentCell.reuseIdentifier)
        // 注册图片Cell
        mainCollectionView.register(ImageCell.self, forCellWithReuseIdentifier: ImageCell.reuseIdentifier)
        // 注册Section Header（用于分类选择栏）
        mainCollectionView.register(SectionHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: SectionHeaderView.reuseIdentifier)
        
//        self.mainCollectionView.contentInsetAdjustmentBehavior = .never
        // MARK: 设置CollectionView属性
        mainCollectionView.showsHorizontalScrollIndicator = false // 隐藏水平滚动指示器
        mainCollectionView.showsVerticalScrollIndicator = false // 隐藏垂直滚动指示器
        mainCollectionView.backgroundColor = .white // 设置背景色
        mainCollectionView.bounces = false // 禁止回弹效果
        
        // 设置contentInset，确保内容从导航栏下方开始显示
        let navigationBarHeight: CGFloat = 90 // 导航栏高度
        mainCollectionView.contentInset = UIEdgeInsets(top: navigationBarHeight, left: 0, bottom: 0, right: 0)
        mainCollectionView.scrollIndicatorInsets = UIEdgeInsets(top: navigationBarHeight, left: 0, bottom: 0, right: 0)
        mainCollectionView.contentOffset = .zero // 初始滚动位置
        mainCollectionView.contentInsetAdjustmentBehavior = .never // 完全忽略安全区域，使用手动计算的内边距
        
        // MARK: 添加到视图层次
        view.addSubview(mainCollectionView)
        mainCollectionView.translatesAutoresizingMaskIntoConstraints = false // 允许使用Auto Layout
        
        // 设置CollectionView的约束，使其填充整个父视图
        NSLayoutConstraint.activate([
            mainCollectionView.topAnchor.constraint(equalTo: view.topAnchor), // 顶部对齐父视图
            mainCollectionView.leftAnchor.constraint(equalTo: view.leftAnchor), // 左侧对齐父视图
            mainCollectionView.rightAnchor.constraint(equalTo: view.rightAnchor), // 右侧对齐父视图
            mainCollectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor) // 底部对齐父视图
        ])
        
        // MARK: 配置分类选择控制器
        // 将分类选择控制器添加为子视图控制器
        addChild(manychooseVC)
        manychooseVC.didMove(toParent: self)
    }
    
    // MARK: 设置自定义导航栏
    /// 初始化并配置自定义导航栏控制器
    private func setupTabViewController() {
        // MARK: 添加子视图控制器
        // 将导航栏控制器添加为当前视图控制器的子控制器
        addChild(tabViewController)
        // 将导航栏视图添加到当前视图层次
        view.addSubview(tabViewController.view)
        // 完成子控制器的生命周期管理
        tabViewController.didMove(toParent: self)
        
        // MARK: 设置导航栏约束
        tabViewController.view.translatesAutoresizingMaskIntoConstraints = false // 允许使用Auto Layout
        NSLayoutConstraint.activate([
            tabViewController.view.topAnchor.constraint(equalTo: view.topAnchor), // 固定在屏幕顶部
            tabViewController.view.leftAnchor.constraint(equalTo: view.leftAnchor), // 左侧对齐
            tabViewController.view.rightAnchor.constraint(equalTo: view.rightAnchor), // 右侧对齐
            tabViewController.view.heightAnchor.constraint(equalToConstant: 78) // 固定高度78pt
        ])
        let tabbar = UITabBarController()
        let home = ViewController()
        let homeNav = UINavigationController(rootViewController: home)
        tabbar.viewControllers = [homeNav]
        
        
        
        // MARK: 确保导航栏显示层级
        // 将导航栏视图置于CollectionView之上，避免被内容遮挡
        view.bringSubviewToFront(tabViewController.view)
    }
    
    
//    window -> uiviewcontroller/uitabbarviewcontroller
    /**
     
     UINavigationController(rootViewController: uitabbarviewcontroller)
     
     
     uitabbarviewcontroller
     首页【团购、直播。。。】uiviewcontroller  UINavigationController(rootViewController: home)
     购物uiviewcontroller
     消息uiviewcontroller
     我的]uiviewcontroller
    */
    
    
    // MARK: CollectionView DataSource方法 - 数据管理
    /// 返回CollectionView的Section数量
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2 // 两个Section：Section 0（广告）和Section 1（图片网格）
    }
    
    /// 返回指定Section的Cell数量
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return 1 // Section 0只有1个广告Cell
        } else {
            return 32 // Section 1有32个图片Cell
        }
    }
    
    /// 返回指定位置的Cell实例
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            // Section 0: 返回广告Cell
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: TopContentCell.reuseIdentifier, for: indexPath)
            return cell
        } else {
            // Section 1: 返回图片Cell
            let imageCell = collectionView.dequeueReusableCell(withReuseIdentifier: ImageCell.reuseIdentifier, for: indexPath) as! ImageCell
            // 根据Cell的索引设置对应的图片
            let imageName = "image-\(indexPath.item)" // 图片命名格式：image-0, image-1, ..., image-15
            imageCell.imageView.image = UIImage(named: imageName)
            return imageCell
        }
    }
    
    // MARK: CollectionView Supplementary View - Section Header配置
    /// 返回指定位置的补充视图（这里用于配置Section Header）
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        // 检查是否是Section Header且属于Section 1
        if kind == UICollectionView.elementKindSectionHeader && indexPath.section == 1 {
            // 从复用队列中获取Section Header视图
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: SectionHeaderView.reuseIdentifier, for: indexPath)
            
            // 确保分类选择控制器的视图已经添加到Section Header
            if manychooseVC.view.superview != headerView {
                // 如果不在当前headerView中，则先移除旧的父视图
                manychooseVC.view.removeFromSuperview()
                // 将分类选择控制器的视图添加到当前headerView
                headerView.addSubview(manychooseVC.view)
            }
            
            // 设置分类选择控制器视图的frame与headerView一致
            manychooseVC.view.frame = headerView.bounds
            
            return headerView
        }
        
        // 如果遇到意外的补充视图类型，则抛出错误
        fatalError("Unexpected supplementary view kind: \(kind)")
    }
    
    // MARK: CollectionView DelegateFlowLayout方法 - 布局配置
    /// 返回指定位置Cell的大小
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if indexPath.section == 0 {
            // Section 0: 广告Cell
            // 宽度：屏幕宽度，高度：固定284pt
            return CGSize(width: view.bounds.width, height: 284)
        } else {
            // Section 1: 图片Cell
            // 计算图片Cell的宽度
            let columns: CGFloat = 2 // 每行显示2个图片Cell
            let leftRightPadding: CGFloat = 8 * 2 // 左右两侧各8pt的内边距
            let middleSpacing: CGFloat = 4 // 两个Cell之间的间距
            
            // 可用宽度 = 屏幕宽度 - 左右内边距
            let availableWidth = view.bounds.width - leftRightPadding
            // 单个Cell宽度 = (可用宽度 - 中间间距) / 列数
            let cellWidth = (availableWidth - middleSpacing) / columns
            
            // 返回图片Cell的尺寸：宽度自适应，高度固定298pt
            return CGSize(width: cellWidth, height: 298)
        }
    }
    
    /// 返回指定Section的内边距
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if section == 0 {
            // Section 0: 广告Section
            // 无内边距，广告Cell直接充满整个Section
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        } else {
            // Section 1: 图片Section
            // 顶部16pt，左右各8pt，底部16pt的内边距
            return UIEdgeInsets(top: 16, left: 8, bottom: 16, right: 8)
        }
    }
    
    /// 返回指定Section的Header大小
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        if section == 1 {
            // Section 1: 图片Section
            // 显示分类选择栏作为Header
            return CGSize(width: view.bounds.width, height: sectionHeaderHeight)
        } else {
            // Section 0: 广告Section
            // 不显示Header
            return CGSize.zero
        }
    }
    
    // MARK: UIScrollViewDelegate - 滚动事件处理
    /// 监听滚动视图的滚动事件，限制向上滚动范围
    /// 防止用户向上滚动看到导航栏下方的区域
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // 定义导航栏高度
        let navigationBarHeight: CGFloat = 90
        
        // 检查当前滚动位置是否小于0（即向上滚动）
        if scrollView.contentOffset.y < 0 {
            // 如果是，强制将滚动位置限制在y=0
            // 这样用户就无法继续向上滚动，防止看到导航栏下方的区域
            scrollView.contentOffset = CGPoint(x: 0, y: 0)
        }
    }
    
    // MARK: UICollectionViewDelegate - Cell点击事件
    /// 处理Cell点击事件，跳转到对应的详情页面
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            // Section 0: 广告Cell - 暂不处理
            print("点击了广告Cell")
        } else {
            // Section 1: 图片Cell - 跳转到图片详情页
            let imageName = "image-\(indexPath.item)"
            let selectedImage = UIImage(named: imageName)
            let imageDetailVC = AllphotoController()
            imageDetailVC.myImage = selectedImage
            imageDetailVC.myImageBlock = { [weak self] image, num in
                print(num)
                self?.manychooseVC.viewDidLoad()
            }
            
            //photoview -> AllphotoController - > photoview
            
            // weak
            
            //数据保存
            if photoview.myhistorycansee{
                let nowdate = Date()
                let user = historyphoto(date: nowdate, photo: imageName)
                photoview.myjson.append(user)
                let isSaveSuccess = JSONCacheManager.saveJSONToCache(data: photoview.myjson.self, fileName: photoview.myhistoryfile)
                photoview.myhistoryphotocount += 1
            }
            
            
            
            //print("image")
           navigationController?.pushViewController(imageDetailVC, animated: true)
//            imageDetailVC.modalPresentationStyle = .fullScreen
//            self.present(imageDetailVC, animated: true)
            
            // 延迟发送通知，确保AllphotoController完成初始化和通知注册
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                // 封装要传递的数据
//                let userInfo: [String: Any] = ["uiimage": selectedImage as Any]
//                // 发送通知
//                NotificationCenter.default.post(name:  .dataNotification, object: nil, userInfo: userInfo)
//            }
        }
    }
}
