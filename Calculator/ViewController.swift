//
//  ViewController.swift
//  Calculator
//
//  Created by Илья Ермаков on 23.10.2025.
//

import UIKit

enum CalculationError: Error {
    case dividedByZero
}

enum Operation: String {
    case add = "+"
    case subtraction = "–"
    case multiply = "x"
    case divide = "/"
    
    func calculate(_ number1: Double, _ number2: Double) throws  -> Double {
        switch self {
        case .add:
            return number1 + number2
        case .subtraction:
            return number1 - number2
        case .multiply:
            return number1 * number2
        case .divide:
            if number2 == 0 {
                throw CalculationError.dividedByZero
            }
            return number1 / number2
        }
    }
}

enum CalculationHistoryItem {
    case number(Double)
    case operation(Operation)
}

class ViewController: UIViewController {
    
    var calculationHistory: [CalculationHistoryItem] = []
    var calculations: [Calculation] = []
    let calculationHistoryStorage = CalculationHistoryStorage()
    
    private var alertView: AlertView = {
        let screenBounds = UIScreen.main.bounds
        let alertHeight: CGFloat = 100
        let alertWidth: CGFloat = screenBounds.width - 40
        let x: CGFloat = screenBounds.width / 2 - alertWidth / 2
        let y: CGFloat = screenBounds.height / 2 - alertHeight / 2
        let alertFrame = CGRect(x: x, y: y, width: alertWidth, height: alertHeight)
        let alertView = AlertView(frame: alertFrame)
        return alertView
    }()
    
    @IBAction func calculatePiPressed(_ sender: UIButton) {
       
        let piValue = Double.pi
        calculationHistory.removeAll()
        lable.text = numberFormatter.string(from: NSNumber(value: piValue))
    }
    
    
    @IBAction func buttonPressed(_ sender: UIButton) {
        guard let buttonText = sender.currentTitle else { return}
        
        if lable.text == "Ошибка" {
            resetLableText()
            calculationHistory.removeAll()
        }
        
        if buttonText == "," && lable.text?.contains(",") == true {
            return
        }
        
        if lable.text == "0" {
            if buttonText == "," {
                lable.text?.append(buttonText)
            } else {
                lable.text = buttonText
            }
        } else {
            lable.text?.append(buttonText)
        }
        
        if lable.text == "3,141592" {
            animateAlert()
        }
        
        sender.animateTap()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    /* override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }*/
    
    @IBAction func operationButtonPressed(_ sender: UIButton) {
        guard
            let buttonText = sender.currentTitle,
            let buttonOperation = Operation(rawValue: buttonText)
            else { return}
        
        guard
            let lableText = lable.text,
            let lableNumber = numberFormatter.number(from: lableText)?.doubleValue
            else { return}
        
        calculationHistory.append(.number(lableNumber))
        calculationHistory.append(.operation(buttonOperation))
        
        resetLableText()
        
        sender.animateTap()
    }
    
    @IBAction func clearButtonPressed() {
        calculationHistory.removeAll()

        resetLableText()
    }
    
    @IBAction func calculateButtonPressed() {
        guard
            let lableText = lable.text,
            let lableNumber = numberFormatter.number(from: lableText)?.doubleValue
            else { return }
        
        calculationHistory.append(.number(lableNumber))
        do {
            let result = try calculate()
            lable.text = numberFormatter.string(from: NSNumber(value: result))
            let newCalculation = Calculation(expression: calculationHistory, result: result)
            calculations.append(newCalculation)
            calculationHistoryStorage.setHistory(calculation: calculations)
            
        } catch {
            lable.text = "Ошибка"
            lable.shack()
        }
        
        calculationHistory.removeAll()
        
    }
    
    
    @IBOutlet weak var lable: UILabel!
    
    lazy var numberFormatter: NumberFormatter = {
        let numberFormatter = NumberFormatter()
        numberFormatter.usesGroupingSeparator = false
        numberFormatter.locale = Locale(identifier: "ru_RU")
        numberFormatter.numberStyle = .decimal
        numberFormatter.maximumFractionDigits = 10
        return numberFormatter
    } ()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        resetLableText()
        calculations = calculationHistoryStorage.loadHistory()
        view.addSubview(alertView)
        alertView.alpha = 0
        alertView.alertText = "Вы нашли пасхалку"
        
        view.subviews.forEach{
            if type(of: $0) == UIButton.self {
                $0.layer.cornerRadius = 50
            }
        }
    }
    
    
    @IBAction func showCalculationList(_ sender: Any) {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let calculationsListVC = sb.instantiateViewController(identifier: "CalculationListViewController")
        if let vc = calculationsListVC as? CalculationListViewController {
            vc.calculations = calculations
        }
        navigationController?.pushViewController(calculationsListVC, animated: true)
        
         
    }
    
    
    func calculate() throws -> Double {
        guard case .number(let firstNumber) = calculationHistory[0] else { return 0 }
        
        var currentResult = firstNumber
        
        for index in stride(from: 1, to: calculationHistory.count - 1, by: 2) {
                guard
                    case .operation(let operation) = calculationHistory[index],
                    case .number(let number) = calculationHistory[index + 1]
                    else {break}
           
            currentResult = try operation.calculate(currentResult, number)
        }
        
        return currentResult
    }
    
    func resetLableText() {
        lable.text = "0"
    }
    
    func animateAlert () {
        if !view.contains(alertView) {
            alertView.alpha = 0
            alertView.center = view.center
            view.addSubview(alertView)
        }
     
        UIView.animateKeyframes(withDuration: 2.0, delay: 0.5) {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                self.alertView.alpha = 1
            }
            
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                var newCentre = self.lable.center
                newCentre.y -= self.alertView.bounds.height
                self.alertView.center = newCentre
            }
        }
    }
}

extension UILabel {
   
    func shack () {
        let animation = CABasicAnimation(keyPath: "position")
        animation.duration = 0.05
        animation.repeatCount = 3
        animation.autoreverses = true
        animation.fromValue = NSValue(cgPoint: CGPoint(x: center.x - 5, y: center.y))
        animation.toValue = NSValue(cgPoint: CGPoint(x: center.x + 5, y: center.y))
        
        layer.add(animation, forKey: "position")
    }
}

extension UIButton {
    
    func animateTap () {
        
        let scaleAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        scaleAnimation.values = [1, 0.9, 1]
        scaleAnimation.keyTimes = [0, 0.2, 1]
        
        let opacityAnimation = CAKeyframeAnimation(keyPath: "opacity")
        opacityAnimation.values = [0.4, 0.8, 1]
        opacityAnimation.keyTimes = [0, 0.2, 1]
        
        let animationGroup = CAAnimationGroup()
        animationGroup.duration = 1.5
        animationGroup.animations = [scaleAnimation, opacityAnimation]
        
        layer.add(animationGroup, forKey: "groupAnimation")
    }
}
