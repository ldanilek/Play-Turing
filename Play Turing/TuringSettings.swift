//
//  TuringSettings.swift
//  Play Turing
//
//  Created by Lee Danilek on 6/13/15.
//  Copyright (c) 2015 ShipShape. All rights reserved.
//

import UIKit
import StoreKit

let HINTS_ID = "playturinghints"
@MainActor
final class TuringSettings {
    static let sharedInstance = TuringSettings()
    static let hintsEntitlementDidChange = Notification.Name("hintsEntitlementDidChange")

    private(set) var hintsUnlocked = UserDefaults.standard.bool(forKey: HINTS_ID) {
        didSet {
            guard hintsUnlocked != oldValue else { return }
            UserDefaults.standard.set(hintsUnlocked, forKey: HINTS_ID)
            NotificationCenter.default.post(name: Self.hintsEntitlementDidChange, object: nil)
        }
    }

    private var product: Product?

    private init() {
        Task {
            for await result in Transaction.updates {
                if case .verified(let transaction) = result, transaction.productID == HINTS_ID {
                    if transaction.revocationDate == nil {
                        hintsUnlocked = true
                    } else {
                        hintsUnlocked = false
                        await refreshEntitlement()
                    }
                    await transaction.finish()
                }
            }
        }
        Task { await refreshEntitlement() }
    }

    private func refreshEntitlement() async {
        if case .verified(let transaction)? = await Transaction.latest(for: HINTS_ID) {
            hintsUnlocked = transaction.revocationDate == nil
        }
    }

    func loadHintsPrice() async -> String? {
        product = try? await Product.products(for: [HINTS_ID]).first
        return product?.displayPrice
    }

    func purchaseHints() async throws -> Product.PurchaseResult? {
        guard let product else { return nil }
        let result = try await product.purchase()
        if case .success(.verified(let transaction)) = result, transaction.productID == HINTS_ID {
            hintsUnlocked = transaction.revocationDate == nil
            await transaction.finish()
        }
        return result
    }

    func restoreHints() async throws {
        try await AppStore.sync()
        await refreshEntitlement()
    }

    var aboutText: NSAttributedString {
        let mutableText = NSMutableAttributedString(string: "")
        let fontName = "Palatino-Roman"
        let centeredParagaphStyle = NSMutableParagraphStyle()
        centeredParagaphStyle.alignment = NSTextAlignment.center
        let leftParagraphStyle = NSMutableParagraphStyle()
        leftParagraphStyle.firstLineHeadIndent = 20
        leftParagraphStyle.alignment = .left
        let headerAttributes: [NSAttributedString.Key : AnyObject] = [NSAttributedString.Key.font: UIFont(name: fontName, size: 20)!, NSAttributedString.Key.paragraphStyle: centeredParagaphStyle as AnyObject]
        let bodyAttributes: [NSAttributedString.Key : AnyObject] = [NSAttributedString.Key.font: UIFont(name: fontName, size: 15)!, NSAttributedString.Key.paragraphStyle: leftParagraphStyle]
        
        mutableText.append(NSAttributedString(string: "About Turing Machines", attributes: headerAttributes))
        mutableText.append(NSAttributedString(string: "\n\nA turing machine is the ultimate hypothetical computer, but it operates under simple principles. It has some states (q0, q1, q2, ...) and it reads from a tape with some characters (-, 0, 1, ...).\n\nAt each step, the machine follows rules. Based on the current state and the current character, the machine knows what rule to use. The rule tells it to write a new character, go to a new state, and move left or right on the tape.\n\nUsing certain rules, a turing machine could do anything a supercomputer can do, but programming that machine would be a hassle. Some of the small procedures, like adding two numbers, are simple enough to program. Play Turing presents these simple programming challenges as levels, so the player can learn how Turing Machines work and develop algorithmic thinking.", attributes: bodyAttributes))
        
        return mutableText.copy() as! NSAttributedString
    }
    
}
