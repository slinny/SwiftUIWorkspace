//
//  19_LaunchFanOutPractice.swift
//  ApplePrep / 07-DebuggingPerf
//
//  WHY THIS DRILL
//  Reported verbatim: "the app makes 10 API calls at launch, they are slow,
//  the data rarely changes — how do you reduce the time?" It is a latency
//  question, not an algorithms question.
//
//  PROMPT
//  `totalLatency` adds up the calls. Make launch wait for the slowest call
//  rather than the sum, and say what else you would do (cache, defer, batch,
//  show cached data first).
//

import Foundation

enum AP19LaunchPractice {
    /* starter code with error

    static func totalLatency(_ durations: [Double]) -> Double {
        durations.reduce(0, +)
    }

    */

    static func totalLatency(_ durations: [Double]) -> Double {
        // TODO: launch should cost the slowest call, not the sum.
        0
    }
}
