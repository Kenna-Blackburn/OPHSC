//
//  AnyError.swift
//  OPHSC
//
//  Created by Kenna Blackburn on 7/10/26.
//

import Foundation

struct AnyError: LocalizedError {
    let fileID: String
    let line: Int
    let column: Int
    let function: String
    let message: String?
    
    init(
        _ message: String? = nil,
        fileID: String = #fileID,
        line: Int = #line,
        column: Int = #column,
        function: String = #function,
    ) {
        self.fileID = fileID
        self.line = line
        self.column = column
        self.function = function
        self.message = message
    }
    
    var errorDescription: String? {
        "\(fileID):\(line):\(column) \(function): \(message ?? "An unknown error occured.")"
    }
}

extension Optional {
    func unwrap(
        throwing message: @autoclosure () -> (String?) = nil,
    ) throws(AnyError) -> Wrapped {
        try unwrap(throwing: AnyError(message()))
    }
}
