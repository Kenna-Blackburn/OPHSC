//
//  WorkflowKit.h
//  OPHSC
//
//  Created by Kenna Blackburn on 7/14/26.
//

#ifndef WorkflowKit_h
#define WorkflowKit_h

@import Foundation;



@interface WFWorkflowRecord

@property (copy, nonatomic) NSString *name;

@end



@interface WFWorkflowCreationOptions

- (id)initWithRecord:(WFWorkflowRecord *)record;

@end



@interface WFWorkflow

@property (readonly, nonatomic) NSString *workflowID;
@property (copy, nonatomic) NSString *name;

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

@end



@interface WFWorkflowFile <NSItemProviderWriting>

- (id)initWithFileData:(NSData *)data
                  name:(NSString *)name
                 error:(NSError **)error;

- (WFWorkflowRecord *)recordRepresentationWithError:(NSError **)error;

@end



#endif // WorkflowKit_h
