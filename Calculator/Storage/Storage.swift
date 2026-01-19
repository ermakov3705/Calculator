//
//  Storage.swift
//  Calculator
//
//  Created by Илья Ермаков on 13.11.2025.
//

import Foundation

struct Calculation {
    let expression: [CalculationHistoryItem]
    let result: Double
}

extension Calculation: Codable {}

extension CalculationHistoryItem: Codable {
    enum CodingKeys: String, CodingKey {
    case number
    case operation
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case .number(let value):
            try container.encode(value, forKey: CodingKeys.number)
        case .operation(let value):
            try container.encode(value.rawValue, forKey: CodingKeys.operation)
        }
    }
    
    enum CalculationHistoryItemError: Error {
        case itemNotFound
    }
    
    init(from decoder: any Decoder) throws {
        let contaier = try decoder.container(keyedBy: CodingKeys.self)
        
        if let number = try contaier.decodeIfPresent(Double.self, forKey: .number) {
            self = .number(number)
            return
        }
        
        if let rawOperation = try contaier.decodeIfPresent(String.self, forKey: .operation),
           let operation = Operation(rawValue: rawOperation) {
            self = .operation(operation)
            return
        }
        
        throw CalculationHistoryItemError.itemNotFound
    }
}

class CalculationHistoryStorage {
    static let calculationHistoryKey = "calculationHistoryKey"
    
    func setHistory (calculation: [Calculation]) {
        if let encoder = try? JSONEncoder().encode(calculation){
            UserDefaults.standard.set(encoder, forKey: CalculationHistoryStorage.calculationHistoryKey)
        }
    }
    
    func loadHistory() -> [Calculation] {
        if let data = UserDefaults.standard.data(forKey: CalculationHistoryStorage.calculationHistoryKey) {
            return (try? JSONDecoder().decode([Calculation].self, from: data)) ?? []
        }
        return []
    }
}
