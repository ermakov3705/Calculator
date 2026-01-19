//
//  HistoryTableViewCell.swift
//  Calculator
//
//  Created by Илья Ермаков on 09.11.2025.
//

import Foundation
import UIKit

class HistoryTableViewCell: UITableViewCell {
    
    @IBOutlet private weak var expressionLabel: UILabel!
    @IBOutlet private weak var resultLable: UILabel!
    
    func configure (with expression: String, result: String) {
        expressionLabel.text = expression
        resultLable.text = result
    }
    
}
