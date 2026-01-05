//
//  GetJsonTime.swift
//  mycamera
//
//  Created by zhangjunlong on 2026/1/4.
//

import Foundation

func Getjsontime(_ mydata:Date) -> String{
    let formatter = DateFormatter()
    
    formatter.timeStyle = .short
    
    let calendar = Calendar.current
    let components = calendar.dateComponents([.day], from: mydata, to: Date())
    guard let dayDiff = components.day else {
        return "未知时间"
    }
    
    switch dayDiff {
    case 0:
        // 设置时区（避免显示 UTC 时间，用当前时区）
        formatter.timeZone = TimeZone.current
        // 设置语言（比如中文）
        formatter.locale = Locale(identifier: "zh_CN")
        
        let nowString = formatter.string(from: mydata)
        
        return nowString
    case 1...:
        return "\(dayDiff)天前"
    default:
        return "未知时间"
    }

}
