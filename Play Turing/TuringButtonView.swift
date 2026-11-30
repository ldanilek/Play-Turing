//
//  TuringButtonView.swift
//  Play Turing
//
//  Created by Lee Danilek on 6/13/15.
//  Copyright (c) 2015 ShipShape. All rights reserved.
//

import UIKit

let DARK_ORANGE_COLOR = UIColor(red: 140.0/255.0, green: 63.0/255.0, blue: 28.0/255.0, alpha: 1)
let ORANGE_COLOR = UIColor(red: 232.0/255.0, green: 117.0/255.0, blue: 0, alpha: 1)

let BUTTON_BG_COLOR = ORANGE_COLOR//UIColor.orangeColor()//UIColor(red: 0.3, green: 1, blue: 0.3, alpha: 1)
let BUTTON_TEXT_COLOR = UIColor.white

let BUTTON_FONT_SIZE: CGFloat = 25
let BUTTON_FONT = UIFont(name: MAIN_FONT_NAME, size: BUTTON_FONT_SIZE)

class TuringButtonView: UIButton {
    var title: String? {
        didSet {
            setTitle(title, for: .normal)
        }
    }

    var action: ()->Void = {}

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 8
        backgroundColor = BUTTON_BG_COLOR
        titleLabel?.font = BUTTON_FONT
        setTitleColor(BUTTON_TEXT_COLOR, for: .normal)
        setTitleColor(BUTTON_TEXT_COLOR.withAlphaComponent(0.4), for: .disabled)
        setTitleColor(BUTTON_TEXT_COLOR.withAlphaComponent(0.4), for: .highlighted)
        addAction(UIAction { [weak self] _ in self?.action() }, for: .primaryActionTriggered)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }


    /*
    // Only override drawRect: if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func drawRect(rect: CGRect) {
        // Drawing code
    }
    */

}
