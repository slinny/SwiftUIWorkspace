//
//  12_TypedErrorsPractice.swift
//  ApplePrep / 04-Networking
//
//  WHY THIS DRILL
//  Networking rounds are graded on the error model as much as the happy path.
//  "Handle errors" means mapping transport, status, and decoding failures into
//  a type the caller can switch on — not forwarding `NSError` and hoping.
//
//  PROMPT
//  `error(for:)` returns an untyped error. Give it a typed model that
//  distinguishes an expired session from a server fault from a bad payload,
//  and say which cases the UI treats differently.
//

import Foundation

enum AP12TypedErrorsPractice {
    static func error(for status: Int) -> Error {
        NSError(domain: "AP12", code: status)
    }
}
