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

    private let settings = TuringSettings.sharedInstance
    private var price: String?
    private var purchasePending = false

    @IBAction func unlockAllHints(_ sender: UIButton) {
        setPurchaseControlsEnabled(false)
        unlockHintsButton.setTitle("Buying...", for: .normal)
        Task {
            do {
                switch try await settings.purchaseHints() {
                case .pending:
                    purchasePending = true
                case .userCancelled:
                    break
                default:
                    if !settings.hintsUnlocked {
                        showPurchaseMessage("Could not verify the purchase.")
                    }
                }
            } catch {
                showPurchaseMessage("Could not complete the purchase.")
            }
            updatePurchaseControls()
        }
    }

    @IBAction func restorePurchase(_ sender: UIButton) {
        setPurchaseControlsEnabled(false)
        Task {
            do {
                try await settings.restoreHints()
                if !settings.hintsUnlocked {
                    showPurchaseMessage("No hint purchase was found.")
                }
            } catch {
                showPurchaseMessage("Could not restore the purchase.")
            }
            updatePurchaseControls()
        }
    }

    private func setPurchaseControlsEnabled(_ enabled: Bool) {
        unlockHintsButton.isEnabled = enabled
        restorePurchaseButton?.isEnabled = enabled
    }

    private func updatePurchaseControls() {
        restorePurchaseButton?.isEnabled = !settings.hintsUnlocked
        unlockHintsButton.isEnabled = !settings.hintsUnlocked && !purchasePending && price != nil
        if settings.hintsUnlocked {
            unlockHintsButton.setTitle("Bought", for: .normal)
        } else if purchasePending {
            unlockHintsButton.setTitle("Purchase Pending", for: .normal)
        } else if let price {
            unlockHintsButton.setTitle("Buy (\(price))", for: .normal)
        } else {
            unlockHintsButton.setTitle("Unavailable", for: .normal)
        }
    }

    private func showPurchaseMessage(_ title: String) {
        guard viewIfLoaded?.window != nil else { return }
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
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
        if settings.hintsUnlocked {
            updatePurchaseControls()
        } else {
            Task {
                price = await settings.loadHintsPrice()
                updatePurchaseControls()
            }
        }
        self.aboutTextView.attributedText = settings.aboutText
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
