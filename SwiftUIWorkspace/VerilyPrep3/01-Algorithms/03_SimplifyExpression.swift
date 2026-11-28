//
//  03_SimplifyExpression.swift
//  VerilyPrep3
//
//  PROMPT (reported, Jan 2026 technical phone screen)
//  Given an arithmetic expression like `a-(b+c)`, return a simplified expression.
//
//      a-(b+c)  ->  a-b-c
//      a+(a+b)  ->  a+a+b
//
//  Requirements given: single-letter variables, only + and -, no need to handle
//  subscripts, multiplication, or division.
//
//  Follow-up: "in math you combine like terms — modify your implementation."
//  So `a+a+b` becomes `2a+b` and `a-a` becomes `0`.
//
//  REQUIREMENTS
//  1. Parentheses may nest arbitrarily.
//  2. A minus before a group flips every sign inside it.
//  3. Empty input or unbalanced input should not crash.
//
//  FOLLOW-UPS
//  • Why is this easier as a tree/recursion than as a string replace?
//  • What changes with multiplication (`a*(b+c)`)?
//  • How do you represent coefficients > 9 without ambiguity (`12a`)?
//

import Foundation

enum VP3Expression {

    // MARK: - Part 1: flatten

    /// Expands all parentheses into a flat term list, then renders it.
    static func simplify(_ expression: String) -> String {
        let terms = parse(expression)
        return render(terms)
    }

    // MARK: - Part 2: combine like terms

    /// Collapses repeated variables into coefficients, dropping zero terms.
    static func simplifyAndCombine(_ expression: String) -> String {
        var coefficients: [Character: Int] = [:]
        var order: [Character] = []

        for term in parse(expression) {
            if coefficients[term.variable] == nil {
                order.append(term.variable)
            }
            coefficients[term.variable, default: 0] += term.sign
        }

        let rendered = order.compactMap { variable -> String? in
            guard let coefficient = coefficients[variable], coefficient != 0 else {
                return nil
            }
            return "\(coefficient)\(variable)"
        }

        return rendered.isEmpty ? "0" : rendered.joined(separator: "+")
    }

    // MARK: - Parsing

    private struct Term {
        let sign: Int
        let variable: Character
    }

    private static func parse(_ expression: String) -> [Term] {
        var parser = Parser(characters: Array(expression.filter { !$0.isWhitespace }))
        return parser.parseSum(sign: 1)
    }

    private static func render(_ terms: [Term]) -> String {
        guard let first = terms.first else { return "0" }

        var output = first.sign > 0
            ? String(first.variable)
            : "-\(first.variable)"

        for term in terms.dropFirst() {
            output += term.sign > 0 ? "+\(term.variable)" : "-\(term.variable)"
        }
        return output
    }

    private struct Parser {
        let characters: [Character]
        var index = 0

        mutating func parseSum(sign: Int) -> [Term] {
            var terms = parseTerm(sign: sign)

            while index < characters.count {
                let symbol = characters[index]
                guard symbol == "+" || symbol == "-" else { break }
                index += 1
                let localSign = symbol == "+" ? 1 : -1
                terms += parseTerm(sign: sign * localSign)
            }

            return terms
        }

        private mutating func parseTerm(sign: Int) -> [Term] {
            if index < characters.count, characters[index] == "(" {
                index += 1
                let inner = parseSum(sign: sign)
                if index < characters.count, characters[index] == ")" {
                    index += 1
                }
                return inner
            }

            guard index < characters.count else { return [] }
            let variable = characters[index]
            index += 1
            return [Term(sign: sign, variable: variable)]
        }
    }
}
