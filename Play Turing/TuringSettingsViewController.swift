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
    private var loadingPrice = false
    private var purchaseInProgress = false

    @IBAction func unlockAllHints(_ sender: UIButton) {
        beginPurchaseOperation()
        unlockHintsButton.setTitle("Buying...", for: .normal)
        Task {
            defer { endPurchaseOperation() }
            do {
                switch try await settings.purchaseHints() {
                case .pending:
                    if !settings.hintsUnlocked {
                        showPurchaseMessage("Purchase is pending approval.")
                    }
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
        }
    }

    @objc private func hintsEntitlementDidChange() {
        if !settings.hintsUnlocked && price == nil && !loadingPrice {
            loadingPrice = true
            Task {
                price = await settings.loadHintsPrice()
                loadingPrice = false
                updatePurchaseControls()
            }
        }
        updatePurchaseControls()
    }

    @IBAction func restorePurchase(_ sender: UIButton) {
        beginPurchaseOperation()
        Task {
            defer { endPurchaseOperation() }
            do {
                try await settings.restoreHints()
                if !settings.hintsUnlocked {
                    showPurchaseMessage("No hint purchase was found.")
                }
            } catch {
                showPurchaseMessage("Could not restore the purchase.")
            }
        }
    }

    private func beginPurchaseOperation() {
        purchaseInProgress = true
        unlockHintsButton.isEnabled = false
        restorePurchaseButton?.isEnabled = false
    }

    private func endPurchaseOperation() {
        purchaseInProgress = false
        updatePurchaseControls()
    }

    private func updatePurchaseControls() {
        guard !purchaseInProgress else { return }
        restorePurchaseButton?.isEnabled = !settings.hintsUnlocked
        unlockHintsButton.isEnabled = !settings.hintsUnlocked && price != nil
        if settings.hintsUnlocked {
            unlockHintsButton.setTitle("Bought", for: .normal)
        } else if let price {
            unlockHintsButton.setTitle("Buy (\(price))", for: .normal)
        } else if loadingPrice {
            unlockHintsButton.setTitle("Loading Price...", for: .normal)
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

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = VIEW_BACKGROUND_COLOR
        aboutTextView.isEditable = false
        aboutTextView.backgroundColor = VIEW_BACKGROUND_COLOR
        NotificationCenter.default.addObserver(self, selector: #selector(hintsEntitlementDidChange),
                                               name: TuringSettings.hintsEntitlementDidChange, object: nil)
        hintsEntitlementDidChange()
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
