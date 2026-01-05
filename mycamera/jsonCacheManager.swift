//
//  jsonCacheManager.swift
//  mycamera
//
//  Created by zhangjunlong on 2025/12/31.
//

import Foundation

// 封装 Caches 目录的 JSON 操作工具类
class JSONCacheManager {
    // 1. 获取 Caches 目录中指定 JSON 文件名的路径
    static func getJSONCacheURL(fileName: String) -> URL? {
        guard let cachesDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            print("获取 Caches 目录失败")
            return nil
        }
        // 建议给JSON文件加 .json 后缀，方便识别
        return cachesDir.appendingPathComponent("\(fileName).json")
    }
    
    // 2. 存储 JSON 数据到 Caches 目录
    // 支持两种入参：字典/数组（JSON原生结构）、Model对象（需遵循Codable）
    static func saveJSONToCache<T: Codable>(data: T, fileName: String) -> Bool {
        guard let jsonURL = getJSONCacheURL(fileName: fileName) else {
            print("JSON缓存路径无效")
            return false
        }
        
        do {
            // 将数据序列化为JSON Data
            let jsonData = try JSONEncoder().encode(data)
            // 写入Caches目录
            try jsonData.write(to: jsonURL, options: .atomic)
            print("JSON保存到Caches成功：\(jsonURL)")
            return true
        } catch {
            print("JSON保存失败：\(error)")
            return false
        }
    }
    
    // 3. 从 Caches 目录读取 JSON 数据
    static func loadJSONFromCache<T: Codable>(fileName: String, type: T.Type) -> T? {
        guard let jsonURL = getJSONCacheURL(fileName: fileName),
              FileManager.default.fileExists(atPath: jsonURL.path) else {
            print("Caches中无该JSON文件")
            return nil
        }
        
        do {
            // 读取文件Data
            let jsonData = try Data(contentsOf: jsonURL)
            // 反序列化为指定类型（字典/数组/Model）
            let decodedData = try JSONDecoder().decode(type, from: jsonData)
            return decodedData
        } catch {
            print("JSON读取/解析失败：\(error)")
            return nil
        }
    }
    
    // 4. 从 Caches 目录删除指定 JSON 文件
    static func deleteJSONFromCache(fileName: String) -> Bool {
        guard let jsonURL = getJSONCacheURL(fileName: fileName),
              FileManager.default.fileExists(atPath: jsonURL.path) else {
            print("Caches中无该JSON文件，无需删除")
            return false
        }
        
        do {
            try FileManager.default.removeItem(at: jsonURL)
            print("JSON文件从Caches删除成功")
            return true
        } catch {
            print("删除JSON文件失败：\(error)")
            return false
        }
    }
}


struct historyphoto: Codable {
    var date: Date
    var photo: String
}
