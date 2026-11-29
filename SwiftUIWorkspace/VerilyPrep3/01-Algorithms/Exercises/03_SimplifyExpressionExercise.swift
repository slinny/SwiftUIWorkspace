//
//  03_SimplifyExpressionExercise.swift
//  VerilyPrep3
//
//  PROMPT
//  Given an arithmetic expression like `a-(b+c)`, return a simplified
//  expression.
//
//      a-(b+c)  ->  a-b-c
//      a+(a+b)  ->  a+a+b
//
//  Single-letter variables, only `+` and `-`, parentheses may nest.
//
//  FOLLOW-UP (asked in the reported screen)
//  "In math you combine like terms — modify your implementation."
//  So `a+a+b` becomes `2a+b` and `a-a` becomes `0`.
//
//  TARGET
//  Linear in the input length. A minus before a group flips every sign inside
//  it. Unbalanced or empty input must not crash.
//
//  Reference: ../03_SimplifyExpression.swift
//

import Foundation

enum VP3ExpressionExercise {

    static func simplify(_ expression: String) -> String {
        // TODO: parse into signed terms, then render.
        fatalError("Implement, then compare with ../03_SimplifyExpression.swift")
    }

    static func simplifyAndCombine(_ expression: String) -> String {
        // TODO: coefficients per variable, drop zero terms.
        fatalError("Not implemented")
    }
}
