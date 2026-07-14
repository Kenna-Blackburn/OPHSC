//
//  WorkflowKit.h
//  OPHSC
//
//  Created by Kenna Blackburn on 7/14/26.
//

#ifndef WorkflowKit_h
#define WorkflowKit_h

@import Foundation;

@class WFWorkflow, WFWorkflowCreationOptions, WFWorkflowRecord, WFWorkflowFile, WFWorkflowReference, WFDatabase;



@interface WFWorkflowRecord

@property (copy, nonatomic) NSString *name;

- (WFWorkflowFile *)fileRepresentation;

@end



@interface WFWorkflowCreationOptions

- (id)initWithRecord:(WFWorkflowRecord *)record;

@end



@interface WFDatabase

@property (readonly, nonatomic) NSURL *fileURL;

- (id)initWithPersistenceMode:(unsigned long long)mode
                      fileURL:(NSURL *)url
                        error:(NSError **)error;

- (WFWorkflow *)createWorkflowWithOptions:(WFWorkflowCreationOptions *)options
                                    error:(NSError **)error;

- (bool)deleteWorkflowRecordWithIdentifier:(NSString *)identifier
                                      error:(NSError **)error;

- (WFWorkflowReference *)referenceForWorkflowID:(NSString *)id;

@end



@interface WFWorkflow

@property (readonly, nonatomic) NSString *workflowID;
@property (copy, nonatomic) NSString *name;
@property (readonly, nonatomic) WFWorkflowRecord *record;

+ (WFWorkflow *)workflowWithReference:(WFWorkflowReference *)reference
                             database:(WFDatabase *)database
                                error:(NSError **)error;

- (void)save;

@end



@interface WFWorkflowFile

@property (copy, nonatomic) NSString *name;

- (id)initWithFileData:(NSData *)data
                  name:(NSString *)name
                 error:(NSError **)error;

- (WFWorkflowRecord *)recordRepresentationWithError:(NSError **)error;

- (NSData *)fileDataWithError:(NSError **)error;

@end



@interface WFDatabaseWorkflowStorage

- (id)initWithDatabase:(WFDatabase *)database;

- (bool)saveRecord:(WFWorkflowRecord *)record
     withReference:(WFWorkflowReference *)reference
             error:(NSError **)error;

@end



#endif // WorkflowKit_h
