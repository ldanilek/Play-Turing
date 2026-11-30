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
    
    func testPerformanceExample() {
        // This is an example of a performance test case.
        self.measure() {
            // Put the code you want to measure the time of here.
        }
    }
    
}
