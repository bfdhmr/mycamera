//
//  personandhistory.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/26.
//

//右上角的两个按钮

import UIKit

class personandhistory: UIViewController {

    
    // 容器视图：包裹所有相关元素，统一控制尺寸和位置
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear // 背景透明
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var historyButton:UIButton = UIButton(type: .custom)
    private let historyimageclock = UIImageView(image: UIImage(named: "clock")) // 底图
    private let historyimageclockp = UIImageView(image: UIImage(named: "clockp")) // 叠加图
    private var personButton:UIButton = UIButton(type: .custom)
    private let personImagehead = UIImageView(image: UIImage(named: "personhead"))
    private let personImagebody = UIImageView(image: UIImage(named: "personbody"))
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // 让视图背景透明
        view.backgroundColor = .clear
        
        // 设置视图大小约束为78x32
        view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            view.widthAnchor.constraint(equalToConstant: 78),
            view.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        setupUI() // 统一初始化UI
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 视图已添加到父视图后，设置位置约束
        if let superview = view.superview {
            NSLayoutConstraint.activate([
                view.topAnchor.constraint(equalTo: superview.topAnchor, constant: 54),
                view.leadingAnchor.constraint(equalTo: superview.leadingAnchor, constant: 283)
            ])
        }
    }
    
    // MARK: 统一初始化UI
    private func setupUI() {
        // 1. 添加容器视图到主视图
        view.addSubview(containerView)
        
        // 2. 初始化历史按钮（先初始化按钮，再设置容器约束，逻辑更顺）
        setupHistoryButton()
        setupPersonButton()
        
        historyButton.addTarget(self, action: #selector( historyButtonTapped ), for: .touchUpInside)
        
        personButton.addTarget(self, action: #selector(personButtonTapped), for: .touchUpInside)
        
        // 3. 设置容器视图约束：宽76 高32，居中对齐根视图
        NSLayoutConstraint.activate([
            containerView.widthAnchor.constraint(equalToConstant: 76),
            containerView.heightAnchor.constraint(equalToConstant: 32),
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: 初始化历史按钮（实现图片完全重叠）
    private func setupHistoryButton(){
        // 1. 按钮基础样式
        historyButton.backgroundColor = .white.withAlphaComponent(0.5)
        historyButton.layer.cornerRadius = 7
        historyButton.clipsToBounds = true
        historyButton.contentMode = .scaleAspectFit
        historyButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 2. 添加图片到按钮（先加底图，后加叠加图，默认叠加图在上方）
        historyButton.addSubview(historyimageclock) // 底图：先添加
        historyButton.addSubview(historyimageclockp) // 叠加图：后添加（默认在上方）
        historyimageclock.translatesAutoresizingMaskIntoConstraints = false
        historyimageclockp.translatesAutoresizingMaskIntoConstraints = false
        
        // 3. 可选：手动控制层级（若需调整上下顺序，默认后加的在上面，可省略）
        // historyimageclockp.layer.zPosition = 1 // 叠加图在上方（默认已满足）
        // historyimageclock.layer.zPosition = 0 // 底图在下方（默认已满足）
        
        // 4. 添加按钮到容器视图
        containerView.addSubview(historyButton)
        
        // 5. 按钮约束：左对齐容器，宽32x32，垂直居中（解决布局模糊）
        NSLayoutConstraint.activate([
            historyButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            historyButton.widthAnchor.constraint(equalToConstant: 32),
            historyButton.heightAnchor.constraint(equalToConstant: 32),
            historyButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor) // 补充垂直约束
        ])
        
        // （备选方案：用center+固定尺寸实现重叠，与原逻辑更贴近）
         NSLayoutConstraint.activate([
             historyimageclock.centerXAnchor.constraint(equalTo: historyButton.centerXAnchor),
             historyimageclock.centerYAnchor.constraint(equalTo: historyButton.centerYAnchor),
             historyimageclock.widthAnchor.constraint(equalToConstant: 20.68),
             historyimageclock.heightAnchor.constraint(equalToConstant: 20.68)
         ])
         NSLayoutConstraint.activate([
             historyimageclockp.centerXAnchor.constraint(equalTo: historyimageclock.centerXAnchor, constant: 2),
             historyimageclockp.centerYAnchor.constraint(equalTo: historyimageclock.centerYAnchor,constant: -1),
             historyimageclockp.widthAnchor.constraint(equalToConstant: 5),
             historyimageclockp.heightAnchor.constraint(equalToConstant: 10)
         ])
    }
    
    // MARK: 初始化个人按钮（实现图片完全重叠）
    private func setupPersonButton(){
        // 1. 按钮基础样式
        personButton.backgroundColor = .white.withAlphaComponent(0.5)
        personButton.layer.cornerRadius = 7
        personButton.clipsToBounds = true
        personButton.contentMode = .scaleAspectFit
        personButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 2. 添加图片到按钮（先加底图，后加叠加图，默认叠加图在上方）
        personButton.addSubview(personImagehead) // 底图：先添加
        personButton.addSubview(personImagebody) // 叠加图：后添加（默认在上方）
        personImagehead.translatesAutoresizingMaskIntoConstraints = false
        personImagebody.translatesAutoresizingMaskIntoConstraints = false
        
        // 4. 添加按钮到容器视图
        containerView.addSubview(personButton)
        
        // 5. 按钮约束：右对齐容器，宽32x32，垂直居中（解决布局模糊）
        NSLayoutConstraint.activate([
            personButton.leadingAnchor.constraint(equalTo: containerView.trailingAnchor,constant: -32),
            personButton.widthAnchor.constraint(equalToConstant: 32),
            personButton.heightAnchor.constraint(equalToConstant: 32),
            personButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor) // 补充垂直约束
        ])
        
         NSLayoutConstraint.activate([
            personImagehead.centerXAnchor.constraint(equalTo: personButton.centerXAnchor),
            personImagehead.topAnchor.constraint(equalTo: personButton.topAnchor, constant: 7),
            personImagehead.widthAnchor.constraint(equalToConstant: 9.94),
            personImagehead.heightAnchor.constraint(equalToConstant: 9.94)
         ])
         NSLayoutConstraint.activate([
            personImagebody.centerXAnchor.constraint(equalTo: personImagehead.centerXAnchor),
            // 垂直方向：body在head下方，可自定义间距（比如8pt，你可调整）
            personImagebody.topAnchor.constraint(equalTo: personImagehead.bottomAnchor, constant: 1),
            personImagebody.widthAnchor.constraint(equalToConstant: 19.45),
            personImagebody.heightAnchor.constraint(equalToConstant: 8.35)
         ])
    }
    
    
    // MARK: 跳转事件
    // 使用push导航跳转到mypushuiview
    @objc private func historyButtonTapped(){
        let newVC = mypushuiview()
        //print("button tapped")
        //print("navigationController: \(String(describing: navigationController))")
        navigationController?.pushViewController(newVC, animated: true)
    }
    
    @objc private func personButtonTapped(){
        let newVC = SettingPageTableViewController()
        navigationController?.pushViewController(newVC, animated: true)
    }
}
