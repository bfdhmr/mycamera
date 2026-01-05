//
//  AllphotoController.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/31.
//

import UIKit

extension Notification.Name {
    static let dataNotification = Notification.Name("togetphoto")
}

protocol AllphotoControllerDelegate  {
    func test()
}
class AllphotoController: UIViewController,AllphotoControllerDelegate {
    func test() {
        print("")
    }
    
    private lazy var back:UIButton = {
        let mybutton = UIButton()
        mybutton.setTitle("<", for: .normal)
        mybutton.backgroundColor = .black
        mybutton.setTitleColor(.white, for: .normal)
        mybutton.layer.cornerRadius = 8
        mybutton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        return mybutton
    }()
    private let myimageview = UIImageView()
    
    var myImage: UIImage?
    
    //block delegate
    
    var myImageBlock: ((_ image: UIImage?, _ num: Int)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        myimageview.image = myImage
        NotificationCenter.default.addObserver(self, selector: #selector(changePhoto), name: .dataNotification, object: nil)

        setupUI()
        
        myImageBlock?(myImage, 1)
    }
    
    // MARK: - UI设置
    private func setupUI() {
        
        
        // 先添加imageView，确保它在底层
        view.addSubview(myimageview)
        
        // 再添加back按钮，确保它在顶层
        view.addSubview(back)
        
        back.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)

        setupConstraints()
    }
    
    @objc private func backButtonTapped() {
        // push  --> pop
        
        //present --> dismiss
        navigationController?.popViewController(animated: true)
        //dismiss(animated: true)
    }
    
    private func setupConstraints() {
        // 设置imageView铺满全屏
        myimageview.snp.makeConstraints { make in
            make.edges.equalTo(view.snp.edges)
        }
        
        // 设置back按钮的约束
        back.snp.makeConstraints { make in
            make.top.equalTo(view.snp.top).offset(47)
            make.left.equalTo(view.snp.left).offset(16)
        }
    }
    
    @objc private func changePhoto(_ notification: Notification){
        if let image = notification.userInfo?["uiimage"] as? UIImage {
            //print("收到通知数据：\(image)")
            myimageview.image = image
        }
    }
    
}
