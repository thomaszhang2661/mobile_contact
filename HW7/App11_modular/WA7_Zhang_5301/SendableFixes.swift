// SendableFixes.swift
// Temporary compatibility shim to address stricter Sendable checks
// surfaced by newer Swift toolchains (e.g. Swift 6 language mode).
//
// Problem: third-party library (Alamofire) declares a class that conforms
// to Sendable but has a stored property of type `FileManager`, which is
// not Sendable by default. That triggers a compiler error.
//
// Quick workaround: mark FileManager as @unchecked Sendable in app code.
// This silences the compiler error. Prefer upgrading Alamofire to a
// concurrency-aware version as a long-term fix.

import Foundation

// Only apply this when compiling with concurrency support.
// This makes FileManager appear Sendable to the compiler without changing
// its runtime behavior. Use with caution: this is an "unchecked" promise
// to the compiler that FileManager usage across threads is safe enough
// for your app's needs.
@available(iOS 13.0, *)
extension FileManager: @unchecked Sendable {}
