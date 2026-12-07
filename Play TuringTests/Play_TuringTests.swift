//
//  Play_TuringTests.swift
//  Play TuringTests
//
//  Created by Lee Danilek on 6/2/15.
//  Copyright (c) 2015 ShipShape. All rights reserved.
//

import UIKit
import XCTest
@testable import Play_Turing

class Play_TuringTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }
    
    override func tearDown() {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
        super.tearDown()
    }
    
    func testExample() {
        // This is an example of a functional test case.
        XCTAssert(true, "Pass")
    }
    
    @MainActor
    func testLaunchTitleHasTransparentBackground() throws {
        let storyboard = UIStoryboard(name: "LaunchScreen", bundle: Bundle(for: ViewController.self))
        let launch = try XCTUnwrap(storyboard.instantiateInitialViewController())
        let title = try XCTUnwrap(launch.view.subviews.compactMap { $0 as? UILabel }.first)
        XCTAssertEqual(title.text, "Play Turing")
        XCTAssertFalse(title.isOpaque)
        XCTAssertEqual(title.backgroundColor?.cgColor.alpha ?? 0, 0)
    }

    func testTuringMachine() {
        let rule = Rule(state: 0, read: "1", newState: 1, write: blank, direction: .right)
        let rule2 = Rule(state: 1, read: "0", newState: 1, write: blank, direction: .right)
        let rule3 = Rule(movingDirection: .left, state: 1, read: "1")
        let rule4 = Rule(state: 1, read: blank, newState: 0, write: "1", direction: .left)
        
        let machine = TuringMachine(rules: [rule, rule2, rule3, rule4], initialTape: ["1", "0", "0", "0", "0", "0", "1"])
        
        for _ in 0 ..< 8 {
            _ = machine.step()
        }
        assert(machine.state == 0, "end with state 0")
        assert(machine.rulesUsed.count == 4, "used all 4 rules")
        assert(machine.charsSeen.count == 3, "saw all 3 characters")
        assert(machine.statesUsed.count == 2, "used two states")
    }

    func testMachineCanFinishOnThousandthStep() {
        let move = Rule(movingDirection: .right, state: 0, read: blank)
        let finish = Rule(state: 0, read: "0", newState: 1, write: "1", direction: .right)
        let blanks = Array(repeating: blank, count: 999)
        let machine = TuringMachine(rules: [move, finish], initialTape: blanks + ["0"])

        XCTAssertTrue(machine.solve(blanks + ["1"], finalStateMustBe: 1))
        XCTAssertNil(machine.read())
        XCTAssertNil(machine.ruleToUse())
        XCTAssertNil(machine.step())
        XCTAssertFalse(machine.matchesGoal(blanks + ["1"], finalStateMustBe: 2))
    }

    func testStoredRulesKeepValidLegacyEntriesAndSkipInvalidOnes() {
        let key = UUID().uuidString
        let defaults = UserDefaults.standard
        defer { defaults.removeObject(forKey: key) }
        let challenge = TuringChallenge(startTape: [blank], goalTape: ["1"], startIndex: 0,
                                        startState: 0, allowedCharacters: [blank, "1"], maxState: 0, name: key)
        let rule = Rule(state: 0, read: blank, newState: 0, write: "1", direction: .right)
        let invalidState = Rule(state: 3, read: "1", newState: 0, write: blank, direction: .left)
        defaults.set(["not a rule", ["read": "too long"], invalidState.storable(), rule.storable(), rule.storable()], forKey: key)

        let savedRules = challenge.storedRules()
        XCTAssertEqual(savedRules.count, 1)
        XCTAssertEqual(savedRules.first?.state, rule.state)
        XCTAssertEqual(savedRules.first?.read, rule.read)
        XCTAssertEqual(savedRules.first?.write, rule.write)
        XCTAssertEqual(savedRules.first?.direction, rule.direction)
    }

    @MainActor
    func testCompletionAppearsAfterCancellingRuleEditor() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let originalWindow = scene.keyWindow
        let window = UIWindow(windowScene: scene)
        let storyboard = UIStoryboard(name: "Main", bundle: Bundle(for: ViewController.self))
        let navigation = try XCTUnwrap(storyboard.instantiateInitialViewController() as? UINavigationController)
        let selector = try XCTUnwrap(navigation.topViewController as? TuringChallengeSelectorViewController)
        let key = UUID().uuidString
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        defer {
            navigation.dismiss(animated: false)
            window.isHidden = true
            originalWindow?.makeKey()
            UserDefaults.standard.removeObject(forKey: key)
        }
        selector.loadViewIfNeeded()
        let firstRow = try XCTUnwrap(selector.tapes.first)
        let selectorIsVisible = await waitUntil { selector.view.window != nil }
        XCTAssertTrue(selectorIsVisible)
        UIView.performWithoutAnimation {
            selector.tapAtIndex(0, forView: firstRow)
        }
        let game = try XCTUnwrap(navigation.topViewController as? ViewController)
        game.challenge = TuringChallenge(startTape: [blank], goalTape: ["1"], startIndex: 0,
                                         startState: 0, allowedCharacters: [blank, "1"], maxState: 0, name: key)
        game.loadViewIfNeeded()
        let gameIsVisible = await waitUntil { game.view.window != nil }
        XCTAssertTrue(gameIsVisible)
        game.resetWithRules([Rule(state: 0, read: blank, newState: 0, write: "1", direction: .right)])
        game.stepDelay = 1
        game.play()
        game.addRule(game.addRuleButton)
        let editorNavigation = try XCTUnwrap(game.presentedViewController as? UINavigationController)
        let editor = try XCTUnwrap(editorNavigation.topViewController as? AddRuleViewController)

        let solved = await waitUntil { game.playMachine.tape == ["1"] }
        XCTAssertTrue(solved, "The running machine should solve while the editor is still presented.")
        try await Task.sleep(for: .milliseconds(250))
        XCTAssertTrue(game.presentedViewController === editorNavigation)
        XCTAssertFalse(game.playButton.isEnabled)

        editor.cancel()

        let showedScore = await waitUntil {
            (game.presentedViewController as? UIAlertController)?.title == "Challenge completed with accuracy 100%"
        }
        XCTAssertTrue(showedScore, "The completion score should appear after cancelling the editor.")
        XCTAssertTrue((game.presentedViewController as? UIAlertController)?.actions.contains { $0.title == "Next Level" } == true)
    }

    @MainActor
    func testPlaybackContinuesUnderFullScreenPresentationAndStopsWhenPopped() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let originalWindow = scene.keyWindow
        let window = UIWindow(windowScene: scene)
        let navigation = UINavigationController(rootViewController: UIViewController())
        let game = ViewController()
        let key = UUID().uuidString
        game.challenge = TuringChallenge(startTape: [blank], goalTape: ["1"], startIndex: 0,
                                         startState: 0, allowedCharacters: [blank, "1"], maxState: 0, name: key)
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        defer {
            game.timer?.invalidate()
            navigation.dismiss(animated: false)
            window.isHidden = true
            originalWindow?.makeKey()
            UserDefaults.standard.removeObject(forKey: key)
        }
        navigation.pushViewController(game, animated: false)
        let gameIsVisible = await waitUntil { game.view.window != nil }
        XCTAssertTrue(gameIsVisible)
        game.resetWithRules([Rule(state: 0, read: blank, newState: 0, write: "1", direction: .right)])
        game.stepDelay = 60
        game.play()
        let timer = try XCTUnwrap(game.timer)

        let cover = UIViewController()
        cover.modalPresentationStyle = .fullScreen
        game.present(cover, animated: false)
        let gameIsCovered = await waitUntil { game.view.window == nil }
        XCTAssertTrue(gameIsCovered)
        XCTAssertTrue(timer.isValid, "A full-screen presentation should not stop playback.")

        await withCheckedContinuation { continuation in
            cover.dismiss(animated: false) { continuation.resume() }
        }
        XCTAssertTrue(game.view.window != nil)
        XCTAssertTrue(navigation.popViewController(animated: false) === game)
        let gameIsRemoved = await waitUntil { game.view.window == nil }
        XCTAssertTrue(gameIsRemoved)
        XCTAssertNil(game.timer)
        XCTAssertFalse(timer.isValid, "Leaving the game should stop playback.")
    }

    @MainActor
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        for _ in 0..<100 {
            if condition() { return true }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return false
    }
    
    func testPerformanceExample() {
        // This is an example of a performance test case.
        self.measure() {
            // Put the code you want to measure the time of here.
        }
    }
    
}
