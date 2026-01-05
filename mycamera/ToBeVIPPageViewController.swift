//
//  ToBeVIPPageViewController.swift
//  mycamera
//
//  Created by zhangjunlong on 2026/1/4.
//

import UIKit
import SnapKit

protocol ToBeVIPPageViewControllerDelegate: AnyObject {
    // 声明传值方法：可传递任意类型的数据（这里以 String + Int 为例）
    func secondVC(_ vc: ToBeVIPPageViewController, didSendMessage message: Bool)
    // 可选方法：如需定义，协议和方法都要加 @objc
    //func secondVCDidCancel(vc: ToBeVIPPageViewController)
}

class ToBeVIPPageViewController: UIViewController {

    weak var delegate: ToBeVIPPageViewControllerDelegate?

    let titleforvip = UILabel()
    let saleimage = UIImageView()
    var vipback = UIButton()
    var getvipandback = UIButton()
    
    // 容器视图，用于控制页面大小
    private let contentContainer = UIView()
    
    // 初始化时设置模态显示样式
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .coverVertical // 从下向上滑出
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .coverVertical // 从下向上滑出
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        titleforvip.text = "成为VIP，解锁更多内容"
        saleimage.image = UIImage(named: "salevip")
        saleimage.contentMode = .scaleAspectFit
        
        titleforvip.textColor = .white
        
        // 设置根视图背景为半透明黑色，营造弹窗效果
        view.backgroundColor = .clear
        
        // 添加容器视图到根视图
        view.addSubview(contentContainer)
        // 设置容器视图样式
        contentContainer.backgroundColor = .black
        
        // 将所有子视图添加到容器视图
        contentContainer.addSubview(titleforvip)
        contentContainer.addSubview(saleimage)
        contentContainer.addSubview(vipback)
        contentContainer.addSubview(getvipandback)
            
        // 设置按钮属性
        vipback.setImage(UIImage(named: "getvipback"), for: .normal)
        vipback.addTarget(self, action: #selector(dismissSelf), for: .touchUpInside)
        getvipandback.addTarget(self, action: #selector(getvipdismissSelf), for: .touchUpInside)
        
        getvipandback.setTitle("开通", for: .normal)
        getvipandback.setTitleColor(.black, for: .normal)
        getvipandback.backgroundColor = .yellow
        getvipandback.layer.cornerRadius = 25
            
        // 设置根视图大小约束
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // 设置容器视图大小和位置（与屏幕同宽，紧贴底部）
        contentContainer.snp.makeConstraints{make in
            make.width.equalTo(UIScreen.main.bounds.width)
            make.height.equalTo(380)
            make.bottom.equalToSuperview()
            make.centerX.equalToSuperview()
        }
        
        // 在视图布局完成后设置约束，确保superview存在
        titleforvip.snp.makeConstraints{make in
            make.width.equalTo(343)
            make.height.equalTo(30)
            make.top.equalToSuperview().offset(20)
            make.centerX.equalToSuperview()
        }
        
        saleimage.snp.makeConstraints{make in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleforvip.snp.bottomMargin).offset(30)
            make.width.equalTo(343)
            make.height.equalTo(164)
        }
        
        // 右上角关闭按钮约束
        vipback.snp.makeConstraints{make in
            make.top.equalToSuperview().offset(10)
            make.trailing.equalToSuperview().offset(-10)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
        
        // 底部保存按钮约束
        getvipandback.snp.makeConstraints{make in
            make.bottom.equalToSuperview().offset(-30)
            make.leading.equalToSuperview().offset(30)
            make.trailing.equalToSuperview().offset(-30)
            make.height.equalTo(50)
        }
    }
    
    @objc private func dismissSelf() {
        self.delegate?.secondVC(self, didSendMessage:false)
        dismiss(animated: true) {
            print("send false")
            
        }
    }
    
    @objc private func getvipdismissSelf() {
        self.delegate?.secondVC(self, didSendMessage:true)
        dismiss(animated: true) {
            print("send true")
            
        }
    }
}
