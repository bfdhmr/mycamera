//
//  myadCollectionViewController.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/29.
//

//滚动栏，3个cell为三个窗口



// MARK: 文件说明
/// 功能概述：
/// - 使用横向滚动的UICollectionView实现广告轮播
/// - 支持自定义Cell，可插入多个图片和文字
/// - 使用SnapKit库进行布局约束
/// - 支持十六进制颜色格式
// 导入UIKit框架，提供iOS开发的基础类
import UIKit

// 导入SnapKit库，用于简化Auto Layout约束的编写
import SnapKit

// MARK: UIColor扩展 - 支持十六进制颜色
/// UIColor扩展，支持十六进制颜色
///
/// 说明：
/// - 使用extension为UIColor添加新的初始化方法
/// - 支持使用十六进制字符串创建颜色（如"#FF5733"）
/// - 自动处理#号和空格
extension UIColor {
    
    /// 使用十六进制字符串初始化颜色
    ///
    /// 参数：
    /// - hex: 十六进制颜色字符串，格式如"#FF5733"或"FF5733"
    convenience init(hex: String) {
        // 去除字符串两端的空白字符和换行符
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // 移除字符串中的#号（如果存在）
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        // 声明一个无符号64位整数，用于存储RGB值
        var rgb: UInt64 = 0
        
        // 使用Scanner将十六进制字符串转换为整数
        // scanHexInt64方法将字符串解析为十六进制整数
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        // 提取红色分量：右移16位，取低8位，然后除以255.0转换为0-1范围
        // 0xFF0000是红色分量的掩码
        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        
        // 提取绿色分量：右移8位，取低8位，然后除以255.0转换为0-1范围
        // 0x00FF00是绿色分量的掩码
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        
        // 提取蓝色分量：直接取低8位，然后除以255.0转换为0-1范围
        // 0x0000FF是蓝色分量的掩码
        let blue = CGFloat(rgb & 0x0000FF) / 255.0
        
        // 调用UIColor的指定初始化方法，创建颜色实例
        // alpha = 1.0表示完全不透明
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

// MARK: 广告Cell类
/// AdCell - 广告轮播的自定义Cell
///
/// 说明：
/// - 继承自UICollectionViewCell
/// - 支持设置背景图片
/// - 支持在Cell中插入多个额外的图片
/// - 使用SnapKit进行布局约束
class AdCell: UICollectionViewCell {
    
    /// Cell的复用标识符
    ///
    /// 说明：
    /// - static属性属于类本身，而不是实例
    /// - 用于在UICollectionView中注册和复用Cell
    static var reuseIdentifier = "myadcollectviewcell"
    
    // MARK: - 属性定义
    
    /// 背景图片视图
    ///
    /// 说明：
    /// - 使用闭包初始化，实现属性的懒加载
    /// - contentMode设置为scaleAspectFill，图片会填充整个视图
    /// - clipsToBounds = true，确保图片不会超出边界
    private let backgroundImageView: UIImageView = {
        // 创建UIImageView实例
        let imageView = UIImageView()
        
        // 设置内容模式为scaleAspectFill（填充整个视图，可能会裁剪）
        imageView.contentMode = .scaleAspectFill
        
        // 启用裁剪，确保图片不会超出视图边界
        imageView.clipsToBounds = true
        
        // 禁用AutoresizingMask转换，启用Auto Layout
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 返回配置好的imageView
        return imageView
    }()
    
    /// 存储所有插入的图片视图
    ///
    /// 说明：
    /// - 用于管理Cell中插入的所有额外图片
    /// - 在Cell复用时需要清除这些图片
    private var insertedImageViews: [UIImageView] = []
    
    // MARK: - 初始化方法
    
    /// 初始化方法（使用frame）
    ///
    /// 参数：
    /// - frame: Cell的初始位置和大小
    override init(frame: CGRect) {
        // 调用父类的初始化方法
        super.init(frame: frame)
        
        // 设置UI界面
        setupUI()
    }
    
    /// 初始化方法（使用Storyboard/Coder）
    ///
    /// 参数：
    /// - coder: NSCoder对象，用于从归档数据解码
    required init?(coder: NSCoder) {
        // 此方法不实现，因为本类不使用Storyboard
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - 私有方法
    
    /// 设置UI界面
    ///
    /// 功能：
    /// - 添加背景图片视图到contentView
    /// - 使用SnapKit设置背景图片的约束
    private func setupUI() {
        // 将背景图片视图添加到Cell的contentView
        contentView.addSubview(backgroundImageView)
        
        // 使用SnapKit设置背景图片的约束
        // $0是SnapKit的约束构建器，表示backgroundImageView
        backgroundImageView.snp.makeConstraints {
            // edges.equalTo(contentView)：背景图片的边缘与contentView的边缘对齐
            // 即背景图片填充整个Cell
            $0.edges.equalTo(contentView)
        }
    }
    
    // MARK: - 公共方法
    
    /// 设置背景图片
    ///
    /// 参数：
    /// - image: 要设置的背景图片，可以为nil
    func setBackgroundImage(_ image: UIImage?) {
        // 设置背景图片视图的图片
        backgroundImageView.image = image
    }
    
    /// 在Cell中插入额外图片
    ///
    /// 功能：
    /// - 创建新的图片视图
    /// - 设置图片视图的样式和约束
    /// - 将图片视图添加到数组中管理
    ///
    /// 参数：
    /// - image: 要插入的图片
    /// - position: 图片的位置（可选），默认居中
    /// - size: 图片的大小（可选），默认100x100
    func insertImage(_ image: UIImage?, at position: CGPoint? = nil, size: CGSize? = nil) {
        // 使用guard检查图片是否存在，如果为nil则直接返回
        guard let image = image else {
            return
        }
        
        // 创建新的图片视图
        let imageView = UIImageView()
        
        // 设置图片视图的图片
        imageView.image = image
        
        // 设置内容模式为scaleAspectFit（保持比例，完整显示）
        imageView.contentMode = .scaleAspectFit
        
        // 启用裁剪，确保图片不会超出视图边界
        imageView.clipsToBounds = true
        
        // 禁用AutoresizingMask转换，启用Auto Layout
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 将图片视图添加到contentView
        contentView.addSubview(imageView)
        
        // 将图片视图添加到数组中，用于后续管理
        insertedImageViews.append(imageView)
        
        // 使用SnapKit设置图片视图的约束
        imageView.snp.makeConstraints {
            // 检查是否指定了位置
            if let position = position {
                // 自定义位置：左边距为position.x，上边距为position.y
                $0.leading.equalTo(contentView).offset(position.x)
                $0.top.equalTo(contentView).offset(position.y)
            } else {
                // 默认居中：图片视图的中心与contentView的中心对齐
                $0.center.equalTo(contentView)
            }
            
            // 检查是否指定了大小
            if let size = size {
                // 自定义大小：宽度和高度为指定值
                $0.size.equalTo(size)
            } else {
                // 默认大小：宽度和高度为100
                $0.size.equalTo(100)
            }
        }
    }
    
    /// 清除所有插入的图片
    ///
    /// 功能：
    /// - 从contentView中移除所有插入的图片视图
    /// - 清空数组
    ///
    /// 使用场景：
    /// - Cell复用前调用，避免旧图片残留
    func clearAllInsertedImages() {
        // 遍历所有插入的图片视图
        for imageView in insertedImageViews {
            // 从父视图中移除图片视图
            imageView.removeFromSuperview()
        }
        
        // 清空数组
        insertedImageViews.removeAll()
    }
}

// MARK: 广告视图控制器类
/// MyAdViewController - 广告轮播视图控制器
///
/// 说明：
/// - 继承自UIViewController
/// - 遵循UICollectionViewDataSource和UICollectionViewDelegateFlowLayout协议
/// - 实现横向滚动的广告轮播
class MyAdViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    // MARK: - 属性定义
    
    /// UICollectionView实例
    ///
    /// 说明：
    /// - 用于显示横向滚动的广告
    /// - 隐式解包可选类型（!），表示初始化后一定有值
    private var collectionView: UICollectionView!
    
    /// UICollectionView的布局对象
    ///
    /// 说明：
    /// - 控制CollectionView的布局方式
    /// - 使用FlowLayout实现网格布局
    private var collectionViewLayout: UICollectionViewFlowLayout!
    
    /// 广告视图的高度（固定为284pt）
    ///
    /// 说明：
    /// - 使用let声明，表示不可变
    /// - 根据需求固定高度为284
    private let adViewHeight: CGFloat = 284
    
    // MARK: - 生命周期方法
    
    /// 视图加载完成后的初始化方法
    override func viewDidLoad() {
        // 调用父类的viewDidLoad方法
        super.viewDidLoad()
        
        // 设置视图的背景色为白色
        view.backgroundColor = .white
        
        // 步骤1：配置布局对象
        collectionViewLayout = UICollectionViewFlowLayout()
        
        // 设置滚动方向为横向
        collectionViewLayout.scrollDirection = .horizontal
        
        // 设置Cell之间的最小间距为0
        collectionViewLayout.minimumLineSpacing = 0
        collectionViewLayout.minimumInteritemSpacing = 0

        // 步骤2：初始化CollectionView
        // 创建CollectionView的frame
        // x=0: 从屏幕左边开始
        // y=0: 从屏幕最顶部（状态栏区域）开始
        // width: 宽度等于视图的宽度（全屏）
        // height: 高度固定为284
        let collectionViewFrame = CGRect(
            x: 0,
            y: 0,  // y=0 从屏幕最顶部（状态栏区域）开始
            width: view.bounds.width,
            height: adViewHeight
        )
        
        // 创建CollectionView实例
        collectionView = UICollectionView(frame: collectionViewFrame, collectionViewLayout: collectionViewLayout)
        
        // 设置代理
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // 步骤3：注册Cell
        // 注册AdCell类，使用reuseIdentifier标识
        collectionView.register(AdCell.self, forCellWithReuseIdentifier: AdCell.reuseIdentifier)
        
        // 步骤4：配置CollectionView属性
        // 启用分页滚动，一次滚动一整页
        collectionView.isPagingEnabled = true
        
        // 隐藏水平滚动指示器
        collectionView.showsHorizontalScrollIndicator = false
        
        // 隐藏垂直滚动指示器
        collectionView.showsVerticalScrollIndicator = false
        
        // 禁用弹性滚动
        collectionView.bounces = false
        
        // 步骤5：将CollectionView添加到视图层级
        view.addSubview(collectionView)
    }
    
    /// 适配布局变化
    ///
    /// 说明：
    /// - 在视图布局变化时调用（如屏幕旋转、尺寸调整）
    /// - 重新设置CollectionView的frame，保持高度284，宽度全屏
    override func viewDidLayoutSubviews() {
        // 调用父类的viewDidLayoutSubviews方法
        super.viewDidLayoutSubviews()
        
        // 重新设置CollectionView的frame
        collectionView.frame = CGRect(
            x: 0,
            y: 0,
            width: view.bounds.width,
            height: adViewHeight
        )
    }
    
    // MARK: - UICollectionViewDataSource方法
    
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
    /// - 宽度等于CollectionView的宽度（全屏）
    /// - 高度固定为284（与CollectionView高度一致）
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: adViewHeight)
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
    /// - 返回3，表示有3个广告页面
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 3
    }
    
    /// 配置Cell的内容
    ///
    /// 参数：
    /// - collectionView: CollectionView对象
    /// - indexPath: Cell的索引路径
    ///
    /// 返回值：
    /// - UICollectionViewCell: 配置好的Cell
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // 从复用池中获取Cell
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: AdCell.reuseIdentifier, for: indexPath) as! AdCell
        
        // 判断是哪个Cell
        if indexPath.item == 0 {
            // ========== 第一个广告Cell ==========
            
            // 创建背景文字标签
            let backgroundtext = UILabel(frame: CGRect(x: -5, y: 92, width: 381, height: 50))
            
            // 设置文字内容为"Blockbuster"
            backgroundtext.text = "Blockbuster"
            
            // 设置字体为"Alex Brush"，大小为200
            backgroundtext.font = UIFont(name: "Alex Brush", size: 200)
            
            // 设置文字颜色和透明度
            // RGB值为(30, 36, 28)，透明度为5%
            backgroundtext.textColor = UIColor(red: 30/255, green: 36/255, blue: 28/255, alpha: 0.05)
            
            // 设置文字对齐方式为居中
            backgroundtext.textAlignment = .center
            
            // 设置行高
            // 创建段落样式对象
            let paragraphStyle = NSMutableParagraphStyle()
            
            // 设置行高倍数为14.0/100.0
            paragraphStyle.lineHeightMultiple = 14.0 / 100.0
            
            // 创建属性字符串，应用段落样式
            backgroundtext.attributedText = NSAttributedString(string: backgroundtext.text ?? "", attributes: [
                .paragraphStyle: paragraphStyle
            ])
            
            // 将背景文字标签添加到Cell的contentView
            cell.contentView.addSubview(backgroundtext)
            
            // 设置第一个广告Cell的背景图片
            // 从Assets中加载名为"AdBackground"的图片
            let backgroundImage = UIImage(named: "AdBackground")
            
            // 设置Cell的背景图片
            cell.setBackgroundImage(backgroundImage)
            
            // 设置Cell的背景色为透明，确保背景图片可以显示
            cell.backgroundColor = .clear
            
            // 插入额外的图片（Logo）
            // 从Assets中加载名为"AdLogo1"的图片
            let additionalImage = UIImage(named: "AdLogo1")
            
            // 设置Logo的位置（左边距17，上边距107）
            let position = CGPoint(x: 17, y: 107)
            
            // 设置Logo的大小（宽度132，高度62）
            let size = CGSize(width: 132, height: 62)
            
            // 将Logo插入到Cell中
            cell.insertImage(additionalImage, at: position, size: size)
            
            // 创建AI提示文字标签
            let AItext = UILabel()
            
            // 设置文字内容
            AItext.text = " 「AI实现写真自由」"
            
            // 设置标签的frame（位置和大小）
            AItext.frame = CGRect(x: 12, y: 178, width: 142, height: 16)
            
            // 设置字体（没有效果，可能字体不存在）
            AItext.font = UIFont(name: "AlibabaPuHuiTi-Regular", size: 8)
            
            // 设置文字颜色为十六进制"#4AA4AA"
            AItext.textColor = UIColor(hex: "#4AA4AA")
            
            // 创建属性字典，包含字体和颜色
            let attributes: [NSAttributedString.Key: Any] = [
                .font: AItext.font!,
                .foregroundColor: AItext.textColor!
            ]
            
            // 应用属性到文字
            AItext.attributedText = NSAttributedString(string: AItext.text!, attributes: attributes)
            
            // 将AI文字标签添加到Cell的contentView
            cell.contentView.addSubview(AItext)
            
            // 创建"立即体验"按钮
            let Adlable = UIButton(frame: CGRect(x: 30, y: 208, width: 106, height: 30))
            
            // 设置按钮标题为"立即体验 >"
            Adlable.setTitle("立即体验 >", for: .normal)
            
            // 设置按钮背景色为十六进制"#B8F35A"
            Adlable.backgroundColor = UIColor(hex: "#B8F35A")
            
            // 设置按钮圆角半径为16
            Adlable.layer.cornerRadius = 16
            
            // 启用裁剪，确保子视图不会超出圆角边界
            Adlable.layer.masksToBounds = true
            
            // 设置按钮标题颜色为十六进制"#30361C"
            Adlable.setTitleColor(UIColor(hex: "#30361C"), for: .normal)
            
            // 将按钮添加到Cell的contentView
            cell.contentView.addSubview(Adlable)
            
            // 插入第一张照片
            let adphoto1 = UIImage(named: "Adphoto1")
            let adphoto1p = CGPoint(x: 217.68, y: 44.23)
            let adphoto1s = CGSize(width: 116.64, height: 122.30)
            cell.insertImage(adphoto1, at: adphoto1p, size: adphoto1s)
            
            // 插入第二张照片
            let adphoto2 = UIImage(named: "Adphoto2")
            let adphoto2p = CGPoint(x: 184.35, y: 118.83)
            let adphoto2s = CGSize(width: 105.57, height: 138.39)
            cell.insertImage(adphoto2, at: adphoto2p, size: adphoto2s)
            
            // 插入第三张照片
            let adphoto3 = UIImage(named: "Adphoto3")
            let adphoto3p = CGPoint(x: 257.71, y: 108.23)
            let adphoto3s = CGSize(width: 130.91, height: 152.56)
            cell.insertImage(adphoto3, at: adphoto3p, size: adphoto3s)
            
        } else if indexPath.item == 1 {
            // ========== 第二个广告Cell ==========
            
            // 设置第二个广告Cell的背景图片
            let backgroundImage = UIImage(named: "AdBackground2")
            cell.setBackgroundImage(backgroundImage)
            
            // 设置Cell的背景色为透明
            cell.backgroundColor = .clear
            
            // 清除所有插入的图片（避免第一个Cell的图片残留）
            cell.clearAllInsertedImages()
            
        } else {
            // ========== 第三个广告Cell ==========
            
            // 设置第三个广告Cell的背景图片
            let backgroundImage = UIImage(named: "AdBackground3")
            cell.setBackgroundImage(backgroundImage)
            
            // 设置Cell的背景色为透明
            cell.backgroundColor = .clear
            
            // 清除所有插入的图片（避免第一个Cell的图片残留）
            cell.clearAllInsertedImages()
        }
        
        // 返回配置好的Cell
        return cell
    }
}
