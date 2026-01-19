//
//  AlertView.swift
//  Calculator
//
//  Created by Илья Ермаков on 27.11.2025.
//

import UIKit

class AlertView: UIView {
    
    var alertText: String? {
        didSet {
            lable.text = alertText
        }
    }
    
    private let lable: UILabel = {
        let lable = UILabel()
        lable.textColor = .white
        lable.textAlignment = .center
        lable.font = .systemFont(ofSize: 20)
        return lable
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        addSubview(lable)
        backgroundColor = .blue
        layer.cornerRadius = 20 
        
        let tap = UITapGestureRecognizer()
        tap.addTarget(self, action: #selector(hide))
        addGestureRecognizer(tap)
    }
    
    @objc private func hide() {
        removeFromSuperview()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        lable.frame = bounds
    }
    
    
}
