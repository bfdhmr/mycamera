//
//  SettingPageTableViewController.swift
//  mycamera
//
//  Created by zhangjunlong on 2026/1/4.
//

import UIKit
import Foundation

class mysettingcell:UITableViewCell{
    static var identity = "mysettingcell"
    let settingText = UILabel()
    var settinghistoryphoto = UISwitch()
    let defaults = UserDefaults.standard

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
            super.init(style: style, reuseIdentifier: reuseIdentifier)
            setupUI()
        }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI(){
        contentView.addSubview(settingText)
        contentView.addSubview(settinghistoryphoto)
        settinghistoryphoto.addTarget(self, action: #selector(switchsettinghistory), for: .touchUpInside)
        // 设置控件不使用自动布局掩码
        settingText.translatesAutoresizingMaskIntoConstraints = false
        settinghistoryphoto.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            settingText.widthAnchor.constraint(equalToConstant: 200),
            settingText.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            settingText.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 5),
            settinghistoryphoto.widthAnchor.constraint(equalToConstant: 80),
            settinghistoryphoto.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            settinghistoryphoto.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -5)
        ])
    }
    
    @objc func switchsettinghistory(_ sender: UISwitch){
        
        if sender.isOn{
            //print("on")
            photoview.myhistorycansee = true
            defaults.set(true,forKey: "historycansee")
        }else{
            //print("down")
            photoview.myhistorycansee = false
            defaults.set(false,forKey: "historycansee")
        }
    }
}

class SettingPageTableViewController: UITableViewController {
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        
        navigationController?.isNavigationBarHidden = false
    }
    
    private func setupUI(){
        // 对于UITableViewController，默认的tableView已经有了正确的约束，不需要再手动设置
        
        self.tableView.register(mysettingcell.self, forCellReuseIdentifier: mysettingcell.identity)
        
        self.tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 80
        
        self.tableView.dataSource = self
        self.tableView.delegate = self
        
        // 设置tableView的背景色，确保不是透明的
        self.tableView.backgroundColor = .white
    }
    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
    
        return 1
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // 从复用池取单元格
        let cell = tableView.dequeueReusableCell(withIdentifier: mysettingcell.identity, for: indexPath) as! mysettingcell
        // 设置单元格内容
        switch indexPath.item{
        case 0:
            cell.settingText.text = "是否保存历史记录"
            cell.settinghistoryphoto.isOn = photoview.myhistorycansee
        default:
            cell.settingText.text = "未知信息栏"
        }
        return cell
    }
    
    @objc private func backButtonTapped() {
        navigationController?.isNavigationBarHidden = true
        navigationController?.popViewController(animated: true)
    }
}
