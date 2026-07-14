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
            Export.self,
        ],
    )
    
    @Flag(
        name: .shortAndLong,
    )
    var verbose: Bool = false
}

extension HeadlessShortcuts {
    struct DatabaseOptions: ParsableArguments {
        @Option(
            name: [.customLong("database")],
            transform: { URL(filePath: $0) },
        )
        var databaseURL: URL = URL(filePath: "~/Library/Shortcuts/Shortcuts.sqlite")
        
        func database() throws -> WFDatabase {
            try WFDatabase(persistenceMode: 0, fileURL: databaseURL)
        }
    }
}

extension HeadlessShortcuts {
    struct Create: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "create",
            aliases: ["new"],
        )
        
        @ParentCommand
        var parent: HeadlessShortcuts
        
        @OptionGroup
        var databaseOptions: DatabaseOptions
        
        @Option(
            name: [.customShort("i"), .customLong("input")],
            transform: { URL(filePath: $0) },
        )
        var inputURL: URL
        
        @Option(
            name: [.customShort("n"), .customLong("name")],
        )
        var _name: String?
        
        @Option(
            name: [.customLong("overwrite")],
        )
        var overwriteID: String?
        
        var name: String {
            _name ?? String(
                inputURL
                    .lastPathComponent
                    .prefix(while: { $0 != "." })
            )
        }
        
        func run() throws {
            let database = try databaseOptions.database()
            let fileData = try Data(contentsOf: inputURL)
            let file = try WFWorkflowFile(fileData: fileData, name: name)
            let record = try file.recordRepresentation()
            
            if let id = overwriteID {
                let storage = WFDatabaseWorkflowStorage(database: database)!
                let reference = database.reference(forWorkflowID: id)!
                
                var error: NSError?
                let didSave = storage.save(record, with: reference, error: &error)
                if let error { throw error }
                
                if parent.verbose {
                    if didSave {
                        print("Overwrote record '\(record.name!)' in database '\(database.fileURL!)'.")
                    } else {
                        print("Did not overwrite record '\(record.name!)' in database '\(database.fileURL!)'.")
                    }
                }
            } else {
                let workflow = try database.createWorkflow(with: WFWorkflowCreationOptions(record: record))
                
                if parent.verbose {
                    print("Created workflow '\(workflow.name!)' in database '\(database.fileURL!)'.")
                }
            }
        }
    }
}

extension HeadlessShortcuts {
    struct Delete: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "delete",
            aliases: ["rm"]
        )
        
        @ParentCommand
        var parent: HeadlessShortcuts
        
        @OptionGroup
        var databaseOptions: DatabaseOptions
        
        @Option(
            name: .shortAndLong,
        )
        var id: String
        
        func run() throws {
            let database = try databaseOptions.database()
            var error: NSError?
            let didDelete = database.deleteWorkflowRecord(withIdentifier: id, error: &error)
            if let error { throw error }
            
            if parent.verbose {
                if didDelete {
                    print("Deleted record '\(id)' from database '\(database.fileURL!)'.")
                } else {
                    print("Did not delete record '\(id)' from database '\(database.fileURL!)'.")
                }
            }
        }
    }
}

extension HeadlessShortcuts {
    struct Export: ParsableCommand {
        static let configuration = CommandConfiguration(
            commandName: "export",
            aliases: ["exp"],
        )
        
        @ParentCommand
        var parent: HeadlessShortcuts
        
        @OptionGroup
        var databaseOptions: DatabaseOptions
        
        @Option(
            name: .shortAndLong,
        )
        var id: String
        
        @Option(
            name: [.customShort("o"), .customLong("output")],
            transform: { URL(filePath: $0) },
        )
        var _outputURL: URL?
        
        func run() throws {
            let database = try databaseOptions.database()
            let reference = database.reference(forWorkflowID: id)!
            let workflow = try WFWorkflow(reference: reference, database: database)
            let record = workflow.record!
            let file = record.fileRepresentation()!
            let outputURL = _outputURL ?? URL
                .downloadsDirectory
                .appending(path: file.name ?? "Shortcut")
                .appendingPathExtension("plist")
            let data = try file.fileData()
            try data.write(to: outputURL)
            
            if parent.verbose {
                print("Exported file '\(file.name!)' to '\(outputURL)'.")
            }
        }
    }
}
