//
//  File.swift
//  OPHSC
//
//  Created by Kenna Blackburn on 7/10/26.
//

import Foundation
import ArgumentParser
import CWorkflowKit

@main
struct HeadlessShortcuts: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "hsc",
        version: "1.0.0",
        subcommands: [
            Create.self,
            Delete.self,
        ],
    )
}

extension HeadlessShortcuts {
    struct DatabaseURLGroup: ParsableArguments {
        @Option(
            name: [.customLong("database")],
            transform: { URL(filePath: $0) },
        )
        var databaseURL: URL = URL(filePath: "~/Library/Shortcuts/Shortcuts.sqlite")
    }
}

extension HeadlessShortcuts {
    struct Create: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "create",
        )
        
        @Option(
            name: [.customShort("i"), .customLong("input")],
            transform: { URL(filePath: $0) },
        )
        var inputURL: URL
        
        @Option(
            name: [.customShort("n"), .customLong("name")],
        )
        var _name: String?
        
        var name: String {
            _name ?? String(
                inputURL
                    .lastPathComponent
                    .prefix(while: { $0 != "." })
            )
        }
        
        @OptionGroup
        var _databaseURL: DatabaseURLGroup
        
        var databaseURL: URL {
            _databaseURL.databaseURL
        }
        
        func run() throws {
            let fileData = try Data(contentsOf: inputURL)
            let file = try WFWorkflowFile(fileData: fileData, name: name)
            let record = try file.recordRepresentation()
            let database = try WFDatabase(persistenceMode: 0, fileURL: databaseURL)
            let workflow = try database.createWorkflow(with: WFWorkflowCreationOptions(record: record))
            
            print("Created workflow '\(workflow.name!)' in database '\(database.fileURL!)'.")
        }
    }
}

extension HeadlessShortcuts {
    struct Delete: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "delete",
        )
        
        @Option(
            name: .shortAndLong
        )
        var id: String
        
        @OptionGroup
        var _databaseURL: DatabaseURLGroup
        
        var databaseURL: URL {
            _databaseURL.databaseURL
        }
        
        func run() throws {
            let database = try WFDatabase(persistenceMode: 0, fileURL: databaseURL)
            var error: NSError?
            let didDelete = database.deleteWorkflowRecord(withIdentifier: id, error: &error)
            if let error { throw error }
            
            if didDelete {
                print("Did delete record '\(id)' from database '\(database.fileURL!)'.")
            } else {
                print("Did not delete record '\(id)' from database '\(database.fileURL!)'.")
            }
        }
    }
}
