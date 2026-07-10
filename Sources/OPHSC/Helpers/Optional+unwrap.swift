//
//  Optional+unwrap.swift
//  OPHSC
//
//  Created by Kenna Blackburn on 7/10/26.
//

import Foundation

extension Optional {
    func unwrap<E: Error>(
        throwing error: @autoclosure () -> E
    ) throws(E) -> Wrapped {
        guard let wrapped = self else {
            throw error()
        }
        
        return wrapped
    }
}
