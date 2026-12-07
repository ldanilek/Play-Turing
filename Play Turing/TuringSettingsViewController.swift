//
//  TuringSettingsViewController.swift
//  Play Turing
//
//  Created by Lee Danilek on 6/13/15.
//  Copyright (c) 2015 ShipShape. All rights reserved.
//

import UIKit
import StoreKit

class TuringSettingsViewController: UIViewController {

    @IBAction func unlockAllHints(_ sender: UIButton) {
        self.unlockHintsButton.isEnabled = false
        self.unlockHintsButton.setTitle("Buying...", for: .normal)
        Task {
            let result = try? await TuringSettings.sharedInstance.purchaseHints()
            if TuringSettings.sharedInstance.hintsUnlocked {
                self.hintsEntitlementDidChange()
            } else {
                if case .pending = result { return }
                self.unlockHintsButton.setTitle("Buy Failed", for: .normal)
            }
        }
    }

    @objc private func hintsEntitlementDidChange() {
        guard TuringSettings.sharedInstance.hintsUnlocked else { return }
        unlockHintsButton.isEnabled = false
        unlockHintsButton.setTitle("Bought", for: .normal)
        restorePurchaseButton?.isEnabled = false
    }
    @IBAction func restorePurchase(_ sender: UIButton) {
        //
        //self.restorePurchaseButton?.setTitle("Restoring...", forState: .Normal)
        Task {
            try? await TuringSettings.sharedInstance.restoreHints()
            if TuringSettings.sharedInstance.hintsUnlocked {
                self.restorePurchaseButton?.isEnabled = false
                self.restorePurchaseButton?.setTitle("Restored", for: .normal)
                self.unlockHintsButton.isEnabled = false
                self.unlockHintsButton.setTitle("Bought", for: .normal)
            }
        }
    }
    @IBAction func buttonPressed(_ sender: AnyObject) {
        _ = self.navigationController?.popViewController(animated: true)
    }
    @IBOutlet weak var mybutton: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = VIEW_BACKGROUND_COLOR
        aboutTextView.isEditable = false
        aboutTextView.backgroundColor = VIEW_BACKGROUND_COLOR
        unlockHintsButton.setTitle("Loading Price...", for: .normal)
        unlockHintsButton.isEnabled = false
        NotificationCenter.default.addObserver(self, selector: #selector(hintsEntitlementDidChange),
                                               name: TuringSettings.hintsEntitlementDidChange, object: nil)
        if TuringSettings.sharedInstance.hintsUnlocked {
            hintsEntitlementDidChange()
        } else {
            Task {
                let price = await TuringSettings.sharedInstance.loadHintsPrice()
                guard !TuringSettings.sharedInstance.hintsUnlocked else { return }
                if let price {
                    self.unlockHintsButton.setTitle("Buy (\(price))", for: .normal)
                    self.unlockHintsButton.isEnabled = true
                } else {
                    self.unlockHintsButton.setTitle("No Connection", for: .normal)
                }
            }
        }
        self.aboutTextView.attributedText = TuringSettings.sharedInstance.aboutText
        // Do any additional setup after loading the view.
    }

    @IBOutlet weak var restorePurchaseButton: UIButton?
    @IBOutlet weak var unlockHintsButton: UIButton!
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.setToolbarHidden(true, animated: false)
        super.viewWillAppear(animated)
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBOutlet weak var aboutTextView: UITextView!

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepareForSegue(segue: UIStoryboardSegue, sender: AnyObject?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
    }
    */

}
