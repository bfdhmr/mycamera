//
//  thetabview.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/29.
//

//整个页面的导航栏


// MARK: 文件说明
/// 本文件实现了应用的主标签页视图控制器
import UIKit

// MARK: 标签页视图控制器
/// 主标签页视图控制器类
///
/// 继承自UIViewController，作为应用的主容器视图控制器
/// 负责管理全局导航栏和子视图控制器的显示
class thetabview: UIViewController,ToBeVIPPageViewControllerDelegate {
    private var isvip = false
    
    // MARK: - 属性定义
    
    /// 右上角个人/历史按钮的视图控制器
    ///
    /// 说明：
    /// - personandhistory是一个独立的视图控制器，包含个人中心和历史记录入口
    /// - 将其视图添加到导航栏容器中，实现功能模块化
    private let personandhistoryVC = personandhistory()
    
    /// VIP会员按钮
    private var vipButton: UIButton = UIButton(type: .custom)
    
    /// VIP按钮中的钻石图标视图
    ///
    /// 说明：
    /// - 显示钻石图标，表示VIP会员身份
    /// - 使用scaleAspectFit模式保持图标比例
    /// - 图标大小为16x16像素
    private let vipImageView = UIImageView(image: UIImage(named: "砖石"))
    
    // MARK: - 导航栏容器
    
    /// 导航栏容器视图
    private let navigationBarContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .white // 导航栏背景色（可修改为.clear实现透明）
        return view
    }()
    
    // MARK: - 生命周期方法
    
    /// 视图加载完成后的初始化方法
    /// - 所有UI初始化应在此方法或辅助方法中完成
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBarContainer()
    }
    
    // MARK: - 私有方法
    
    /// 设置导航栏容器的布局和子视图
    ///
    /// 功能：
    /// 1. 将导航栏容器添加到主视图
    /// 2. 配置导航栏容器的Auto Layout约束
    /// 3. 设置VIP按钮的样式和位置
    /// 4. 添加个人/历史按钮到导航栏
    private func setupNavigationBarContainer() {
        // 步骤1：添加导航栏容器到视图
        view.addSubview(navigationBarContainer)
        
        // 启用Auto Layout，禁用AutoresizingMask转换
        // 这一步很重要，否则Auto Layout约束不会生效
        navigationBarContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置背景色为透明，支持滚动时的透明度变化
        navigationBarContainer.backgroundColor = .clear
        
        // 激活导航栏容器的约束
        NSLayoutConstraint.activate([
            // 顶部约束：与父视图顶部对齐
            navigationBarContainer.topAnchor.constraint(equalTo: view.topAnchor),
            // 左侧约束：与父视图左侧对齐
            navigationBarContainer.leftAnchor.constraint(equalTo: view.leftAnchor),
            // 右侧约束：与父视图右侧对齐
            navigationBarContainer.rightAnchor.constraint(equalTo: view.rightAnchor),
            // 高度约束：固定为90像素（44导航栏 + 46状态栏）
            navigationBarContainer.heightAnchor.constraint(equalToConstant: 90)
        ])
        
        // 步骤2：设置VIP按钮
        // 使用frame布局设置按钮位置和大小
        // x=16：距离左边16像素
        // y=44：距离顶部44像素（状态栏高度），确保按钮在状态栏下方
        // width=78：按钮宽度
        // height=34：按钮高度
        vipButton.frame = CGRect(x: 16, y: 44, width: 78, height: 34)
        
        // 设置按钮标题为"PRO"
        vipButton.setTitle("PRO", for: .normal)
        
        // 设置标题颜色为白色
        vipButton.setTitleColor(.white, for: .normal)
        
        // 设置标题字体大小为14
        vipButton.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        
        // 设置按钮背景色为黑色
        vipButton.backgroundColor = .black
        
        // 设置圆角半径为16，实现圆角按钮效果
        // 圆角半径为高度的一半（34/2=17），接近16，实现半圆形效果
        vipButton.layer.cornerRadius = 16
        
        // 启用裁剪，确保子视图不会超出圆角边界
        vipButton.clipsToBounds = true
        
        // 配置钻石图标
        // scaleAspectFit：保持图标比例，完整显示在指定区域内
        vipImageView.contentMode = .scaleAspectFit
        
        // 将图标添加到按钮中
        vipButton.addSubview(vipImageView)
        vipButton.addTarget(self, action: #selector(vipbuttontapped), for: .touchUpInside)
        
        // 启用Auto Layout
        vipImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 激活图标的约束
        NSLayoutConstraint.activate([
            // 垂直居中对齐
            vipImageView.centerYAnchor.constraint(equalTo: vipButton.centerYAnchor),
            // 左侧距离按钮左边15像素
            vipImageView.leadingAnchor.constraint(equalTo: vipButton.leadingAnchor, constant: 15),
            // 宽度固定为16像素
            vipImageView.widthAnchor.constraint(equalToConstant: 16),
            // 高度固定为16像素
            vipImageView.heightAnchor.constraint(equalToConstant: 16)
        ])
        
        // 调整按钮文字的内边距
        // top=0, left=22, bottom=0, right=0
        // left=22确保文字不会与图标重叠（图标宽度16 + 左边距15 = 31，文字从22开始）
        vipButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 22, bottom: 0, right: 0)
        
        // 将VIP按钮添加到导航栏容器
        navigationBarContainer.addSubview(vipButton)
        
        // 步骤3：设置右上角个人/历史按钮
        // 将personandhistoryVC添加为正式的子视图控制器
        addChild(personandhistoryVC)
        // 将personandhistoryVC的视图添加到导航栏容器
        navigationBarContainer.addSubview(personandhistoryVC.view)
        // 完成子视图控制器的添加
        personandhistoryVC.didMove(toParent: self)
        
        
        // 移除frame设置，使用personandhistoryVC内部的Auto Layout约束来控制位置和大小
        
//        NSLayoutConstraint.activate([
//            personandhistoryVC.view.widthAnchor.constraint(equalToConstant: 88),
//            personandhistoryVC.view.heightAnchor.constraint(equalToConstant: 100)
//            personandhistoryVC.view.trailingAnchor.constraint(equalTo: view)
//        ])
    }
    
    // MARK: - 公共方法
    
    /// 获取导航栏容器的引用
    ///
    /// 功能：
    /// - 提供对导航栏容器的访问接口
    /// - 供子视图控制器使用，实现导航栏的动态控制
    ///
    /// 使用场景：
    /// - 子视图控制器需要修改导航栏透明度时
    /// - 需要在滚动时动态调整导航栏样式时
    ///
    /// 返回值：
    /// - UIView：导航栏容器的引用
    ///
    /// 示例用法：
    /// ```swift
    /// // 在子视图控制器中
    /// if let tabVC = self.parent as? thetabview {
    ///     let navBar = tabVC.getNavigationBarContainer()
    ///     // 修改导航栏背景色或透明度
    ///     navBar.backgroundColor = UIColor(white: 1, alpha: 0.8)
    /// }
    /// ```
    func getNavigationBarContainer() -> UIView {
        return navigationBarContainer
    }
    
    @objc func vipbuttontapped(){
        //print("vip tapped")
        if !isvip{
            let getvip = ToBeVIPPageViewController()
            getvip.delegate = self
            present(getvip,animated: true)
        }else{
            print("你已经是vip了")
        }
    }
    
    func secondVC(_ vc: ToBeVIPPageViewController, didSendMessage message: Bool) {
        print(message)
        isvip = message
    }
    
}

