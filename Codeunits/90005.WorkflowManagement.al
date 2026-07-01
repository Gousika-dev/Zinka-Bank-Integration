// codeunit 90005 ApprovalsMgmt
// {
//     Permissions = tabledata "Dimension Set Entry" = RIMD;

//     var
//         GeneralJournalLine: Record "Gen. Journal Line";
//         ApprovalEntry: Record "Approval Entry";

//         WorkflowManagement: Codeunit "Workflow Management";

//         RecRef: RecordRef;

//         VariantRec: Variant;
//         DynamicRequestPageEntity: Record "Dynamic Request Page Entity";
//         DynamicRequestPageField: Record "Dynamic Request Page Field";
//         Workflowsetup: Codeunit "Workflow Setup";
//         NoWorkflowEnabledErr: Label 'This record is not supported by related approval workflow';
//         GenJournalBatch: Record "Gen. Journal Batch";
//         ItemJournalCategoryTxt: Label 'General Journals';
//         ItemJournalCategoryDescTxt: Label 'General Journal App';
//         ItemJournalAppWorkflowCodeTxt: Label 'GJAPR';
//     //  ASNAppWorkflowDescTxt: Label 'ASN New Approval Workflow';
//     //ASN

//     procedure CheckApprovalsWorkflowEnabled(var Variant: Variant): Boolean
//     begin
//         if not IsApprovalsWorkflowEnabled(Variant) then
//             Error(NoWorkflowEnabledErr);

//         exit(true);
//     end;

//     procedure IsApprovalsWorkflowEnabled(var Variant: Variant): Boolean
//     begin
//         RecRef.GetTable(Variant);
//         case RecRef.Number() of
//             //General Journal BATCH
//             Database::"Gen. Journal Batch":
//                 begin
//                     RecRef.SetTable(GenJournalBatch);
//                     exit(WorkflowManagement.CanExecuteWorkflow(GenJournalBatch, RunworkflowSendItemJOurnalDocForApprovalCode()))
//                 end;

//         // General Journal Batch
//         end;

//     end;

//     //General Journal Batch
//     procedure RunworkflowSendItemJournalDocForApprovalCode(): Text
//     begin
//         exit(UpperCase('RunWorkflowOnSendGeneralJournalDocForApproval'))
//     end;
//     //General Journal Batch


//     [IntegrationEvent(false, false)]

//     procedure OnSendDocForApproval(var Variant: Variant)
//     begin

//     end;
//     //Gen. Journal Batch
//     procedure RunworkflowCancelItemJournalDocForApprovalCode(): Text
//     begin
//         exit(UpperCase('RunWorkflowOnCancelGeneralJournalDocForApproval'))
//     end;
//     //Gen Journal Batch

//     [IntegrationEvent(false, false)]

//     procedure OnCancelDocForApproval(var Variant: Variant)
//     begin

//     end;


//     [EventSubscriber(ObjectType::Codeunit, Codeunit::ApprovalsMgmt, 'OnSendDocForApproval', '', false, false)]

//     procedure RunWorkflowOnSendDocForApproval(var Variant: Variant)
//     begin
//         RecRef.GetTable(Variant);
//         case RecRef.Number() of
//             //General Journal
//             Database::"Gen. Journal Batch":
//                 begin
//                     RecRef.SetTable(GenJournalBatch);
//                     WorkflowManagement.HandleEvent(RunworkflowSendItemJournalDocForApprovalCode(), GenJournalBatch);
//                 end;
//         // General Journal
//         end;
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::ApprovalsMgmt, 'OnCancelDocForApproval', '', false, false)]

//     procedure RunWorkflowOnCancelApprovalRequest(var Variant: Variant)
//     begin
//         RecRef.GetTable(Variant);
//         case RecRef.Number() of
//             //General Journal
//             Database::"Gen. Journal Batch":
//                 begin
//                     RecRef.SetTable(GenJournalBatch);
//                     WorkflowManagement.HandleEvent(RunworkflowCancelItemJournalDocForApprovalCode(), GenJournalBatch);
//                 end;
//         end;
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnSetStatusToPendingApproval, '', false, false)]

//     local procedure ApprovalMgmt_OnsetstatustoPendingApproval(RecRef: RecordRef; var Variant: Variant; var IsHandled: Boolean)
//     begin
//         if SetStatusToPendingApprovalIntegration(Variant, IsHandled) then
//             exit;
//     end;

//     procedure SetStatusToPendingApprovalIntegration(var Variant: Variant; var IsHandled: Boolean): Boolean
//     var
//         RecRef: RecordRef;
//     begin
//         RecRef.GetTable(Variant);
//         case RecRef.Number() of
//             //General Journal
//             Database::"Gen. Journal Batch":
//                 begin
//                     RecRef.SetTable(GenJournalBatch);
//                     GeneralJournalLine.Reset();
//                     GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch."Journal Template Name");
//                     GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch.Name);
//                     //if GeneralJournalLine.FindSet() then
//                     GeneralJournalLine.ModifyAll("Approval Status", GeneralJournalLine."Approval Status"::"Pending for Approval", true);
//                     // repeat
//                     // GeneralJournalLine.Validate("Approval Status", GeneralJournalLine."Approval Status"::"Pending for Approval");
//                     //GeneralJournalLine.Modify(true);
//                     // until GeneralJournalLine.Next = 0;
//                     Variant := GenJournalBatch;
//                     IsHandled := true;
//                     exit(true);
//                 end;
//             // General Journal
//             else
//                 exit(false);
//         end;
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", OnAddWorkflowEventsToLibrary, '', false, false)]

//     local procedure AddCustomWorkflowEventsToLibrary()
//     var
//         WorkflowEventCU: Codeunit "Workflow Event Handling";
//         ItemJournalSendForApprovalEventDesctxt: Label 'An approval of an General Journal is Requested';
//         ItemJournalCancelForApprovalEventDesctxt: Label 'An approval of an General Journal is Cancelled';
//     begin
//         //General Journal
//         WorkflowEventCU.AddEventToLibrary(RunworkflowSendItemJournalDocForApprovalCode(), Database::"Gen. Journal Batch", ItemJournalSendForApprovalEventDesctxt, 0, false);
//         WorkflowEventCU.AddEventToLibrary(RunworkflowCancelItemJournalDocForApprovalCode(), Database::"Gen. Journal Batch", ItemJournalCancelForApprovalEventDesctxt, 0, false);
//         //General Journal
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", OnAddWorkflowEventPredecessorsToLibrary, '', false, false)]
//     local procedure AddCustomWorkflowEventPredecessorsToLibrary(EventFunctionName: Code[128])
//     var
//         WorkflowEventCU: Codeunit "Workflow Event Handling";
//     begin
//         case EventFunctionName of
//             WorkflowEventCU.RunWorkflowOnApproveApprovalRequestCode():
//                 begin
//                     //General Journal
//                     WorkflowEventCU.AddEventPredecessor(WorkflowEventCU.RunWorkflowOnApproveApprovalRequestCode(), RunworkflowSendItemJournalDocForApprovalCode());
//                     //General Journal
//                 end;
//             WorkflowEventCU.RunWorkflowOnRejectApprovalRequestCode():
//                 begin
//                     //General Journal
//                     WorkflowEventCU.AddEventPredecessor(WorkflowEventCU.RunWorkflowOnRejectApprovalRequestCode(),
//                     RunworkflowSendItemJournalDocForApprovalCode());
//                     // General Journal
//                 end;
//             WorkflowEventCU.RunWorkflowOnDelegateApprovalRequestCode():
//                 begin
//                     //General Journal
//                     WorkflowEventCU.AddEventPredecessor(WorkflowEventCU.RunWorkflowOnDelegateApprovalRequestCode(),
//                     RunworkflowSendItemJournalDocForApprovalCode());
//                     //General Journal
//                 end;
//         end
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", OnAfterInsertApprovalsTableRelations, '', false, false)]
//     local procedure WorkflowSetup_OnAfterInsertApprovalsTableRelation()
//     var
//     begin
//         InsertApprovalTableRelationIntegration();
//     end;

//     procedure InsertApprovalTableRelationIntegration()
//     begin
//         //General Journal
//         InsertTableRelation(DATABASE::"Gen. Journal Batch", 0,
//          DATABASE::"Approval Entry", ApprovalEntry.FieldNo("Record ID to Approve"));
//         InsertTableRelation(DATABASE::"Gen. Journal Line", 0,
//               DATABASE::"Approval Entry", ApprovalEntry.FieldNo("Record ID to Approve"));
//         //General Journal
//     end;

//     procedure InsertTableRelation(TableId: Integer; FieldId: Integer; RelatedTableId: Integer; RelatedFieldId: Integer)
//     var
//         WorkflowTableRelation: Record "Workflow - Table Relation";
//     begin
//         WorkflowTableRelation.Init();
//         WorkflowTableRelation."Table ID" := TableId;
//         WorkflowTableRelation."Field ID" := FieldId;
//         WorkflowTableRelation."Related Table ID" := RelatedTableId;
//         WorkflowTableRelation."Related Field ID" := RelatedFieldId;
//         if WorkflowTableRelation.Insert() then;
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", OnReleaseDocument, '', false, false)]
//     local procedure WorkflowResHandling_OnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
//     var
//         Variant_var: Variant;
//     begin
//         Variant_var := RecRef;
//         if IntegrationReleaseDocument(Variant_var, Handled) then
//             exit;
//     end;

//     procedure IntegrationReleaseDocument(var Variant: Variant; var Handled: Boolean): Boolean

//     var
//         RecRef: RecordRef;
//     begin
//         RecRef.GetTable(Variant);
//         case RecRef.Number() of
//             //General Journal
//             Database::"Gen. Journal Batch":
//                 begin
//                     ReleaseItemJournalocument(Variant);
//                     Handled := true;
//                     exit(true);
//                 end;
//             // General Journal
//             else
//                 exit(false);
//         end;
//     end;

//     // General Journal
//     procedure ReleaseItemJournalocument(var GenJournalBatch_L: Record "Gen. Journal Batch")
//     begin
//         OnBeforeReleaseItemJournal(GenJournalBatch_L);
//         //RecRef.SetTable(GenJournalBatch_L);
//         GeneralJournalLine.Reset();
//         GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch_L."Journal Template Name");
//         GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch_L.Name);
//         //if GeneralJournalLine.FindSet() then
//         GeneralJournalLine.ModifyAll("Approval Status", GeneralJournalLine."Approval Status"::Released, true);
//         GeneralJournalLine.ModifyAll(Approved, true, true);
//         // repeat
//         // GeneralJournalLine.Validate("Approval Status", GeneralJournalLine."Approval Status"::Released);
//         //GeneralJournalLine.Modify(true);
//         // until GeneralJournalLine.Next = 0;
//         OnAfterReleaseItemJournal(GenJournalBatch_L);
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnBeforeReleaseItemJournal(var GenJournalBatch_L: Record "Gen. Journal Batch")
//     begin

//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnAfterReleaseItemJournal(var GenJournalBatch_L: Record "Gen. Journal Batch")
//     begin

//     end;

//     //General Journal

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", OnOpenDocument, '', false, false)]
//     local procedure WorkflowResponseHandling_OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
//     var
//         Variant_Var: Variant;
//     begin
//         Variant_Var := RecRef;
//         if IntegrationOpenDocument(Variant_Var, Handled) then
//             exit;
//     end;

//     procedure IntegrationOpenDocument(var Variant: Variant; var Handled: Boolean): Boolean
//     var
//         RecRef: RecordRef;
//     begin
//         RecRef.GetTable(Variant);
//         case RecRef.Number() of
//             // General Journal
//             Database::"Gen. Journal Batch":
//                 begin
//                     OpenItemJournalDocment(Variant);
//                     Handled := true;
//                     exit(true);
//                 end;
//             //General Journal
//             else
//                 exit(false);
//         end;
//     end;

//     //General Journal
//     procedure OpenItemJournalDocment(var GenJournalBatch_L: Record "Gen. Journal Batch")
//     begin
//         OnBeforeReopenItemJournalDoc(GenJournalBatch_L);

//         GeneralJournalLine.Reset();
//         GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch_L."Journal Template Name");
//         GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch_L.Name);

//         GeneralJournalLine.ModifyAll("Approval Status", GeneralJournalLine."Approval Status"::Open, true);
//         GeneralJournalLine.ModifyAll(Approved, false, true);

//         OnAfterReopenItemJournalDoc(GenJournalBatch_L);
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnBeforeReopenItemJournalDoc(var ItemJournal_L: Record "Gen. Journal Batch")
//     begin

//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnAfterReopenItemJournalDoc(var ItemJournal_L: Record "Gen. Journal Batch")
//     begin

//     end;
//     //General Journal

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", OnAddWorkflowCategoriesToLibrary, '', false, false)]
//     local procedure AddCustomWorkflowCategoriesToLibrary()
//     var
//         Workflowsetup: Codeunit "Workflow Setup";
//     begin
//         //General Journal
//         Workflowsetup.InsertWorkflowCategory(ItemJournalCategoryTxt, ItemJournalCategoryDescTxt);
//         // General Journal
//     end;

//     local procedure InsertReqPageEntity(Name: Code[20]; Description: Text[100]; TableId: Integer; RelatedTableId: Integer)
//     begin
//         if not FindReqPageEntity(Name, TableId, RelatedTableId) then
//             CreateReqpageEntity(Name, Description, TableId, RelatedTableId);
//     end;

//     local procedure FindReqPageEntity(Name: Code[20]; TableId: Integer; RelatedTableId: Integer): Boolean
//     begin
//         DynamicRequestPageEntity.SetRange(Name, Name);
//         DynamicRequestPageEntity.SetRange("Table ID", TableId);
//         DynamicRequestPageEntity.SetRange("Related Table ID", RelatedTableId);
//         exit(DynamicRequestPageEntity.FindFirst());
//     end;

//     local procedure CreateReqpageEntity(Name: Code[20]; Description: Text[100]; TableId: Integer; RelatedTableId: Integer)
//     begin
//         DynamicRequestPageEntity.Init();
//         DynamicRequestPageEntity.Name := Name;
//         DynamicRequestPageEntity.Description := Description;
//         DynamicRequestPageEntity.Validate("Table ID", TableId);
//         DynamicRequestPageEntity.Validate("Related Table ID", RelatedTableId);
//         DynamicRequestPageEntity.Insert(true);
//     end;

//     local procedure InsertReqPageField(TableId: Integer; FieldId: Integer)
//     begin
//         if not DynamicRequestPageField.Get(TableId, FieldId) then
//             CreateReqPageField(TableId, FieldId);
//     end;

//     local procedure CreateReqPageField(TableId: Integer; FieldId: Integer)
//     begin
//         DynamicRequestPageField.Init();
//         DynamicRequestPageField.Validate("Table ID", TableId);
//         DynamicRequestPageField.Validate("Field ID", FieldId);
//         DynamicRequestPageField.Insert();
//     end;

//     local procedure InsertRequestPageFields()
//     begin
//         //General Journal
//         InsertItemJournalReqPageFields();
//         //General Journal
//     end;

//     //General Journal
//     local procedure InsertItemJournalReqPageFields()
//     var
//         ItemJournal_L: Record "Gen. Journal Batch";
//     begin
//         InsertReqPageField(Database::"Gen. Journal Batch", ItemJournal_L.FieldNo("Journal Template Name"));
//         InsertReqPageField(Database::"Gen. Journal Batch", ItemJournal_L.FieldNo(Name));

//     end;
//     //General Journal
//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", OnAfterInitWorkflowTemplates, '', false, false)]
//     local procedure InsertCustomWorkflowTemplates()
//     begin
//         InsertReqPageEntities();
//         InsertRequestPageFields();

//         AssignEntitiesToWorkflowEvents();
//         InsertWorkflowTemplates()

//     end;

//     local procedure AssignEntitiesToWorkflowEvents()
//     begin
//         //General Journal
//         AssignEntityToWorkflowEvent(Database::"Gen. Journal Batch", ItemJournalCategoryTxt);
//     end;

//     local procedure AssignEntityToWorkflowEvent(TableID: Integer; DynamicReqPageEntityName: Text)
//     var
//         WorkflowEvent: Record "Workflow Event";
//     begin
//         WorkflowEvent.SetRange("Table ID", TableID);
//         if WorkflowEvent.FindFirst() then
//             WorkflowEvent.ModifyAll("Dynamic Req. Page Entity Name", DynamicReqPageEntityName, true);
//     end;

//     local procedure InsertReqPageEntities()
//     begin
//         //General JOurnal
//         InsertReqPageEntity(ItemJournalCategoryTxt, ItemJournalCategoryDescTxt, Database::"Gen. Journal Batch", Database::"Approval Entry");
//         // General Journal
//     end;


//     local procedure InsertWorkflowTemplates()
//     begin
//         //General Journal
//         InsertItemJournalApprovalWorkflowTemplate();
//         // General Journal

//     end;

//     //General Journal
//     local procedure InsertItemJournalApprovalWorkflowTemplate()
//     var
//         Workflow: Record Workflow;
//     begin
//         Workflow.Reset();
//         Workflow.SetRange(Code, Workflowsetup.GetWorkflowTemplateCode(ItemJournalAppWorkflowCodeTxt));
//         if Workflow.IsEmpty then begin
//             Workflowsetup.InsertWorkflowTemplate(Workflow, ItemJournalAppWorkflowCodeTxt, ItemJournalCategoryDescTxt, ItemJournalCategoryTxt);
//             InsertItemJournalApprovalworkflowDetails(Workflow);
//             Workflowsetup.MarkWorkflowAsTemplate(Workflow);
//         end;
//     end;
//     //General Journal
//     local procedure InsertItemJournalApprovalworkflowDetails(var workflow: Record Workflow)
//     var
//         generalJrnlRecord: Record "Gen. Journal Line";
//         ApprovalEntry: Record "Approval Entry";
//         WorkflowStepArgumnet: Record "Workflow Step Argument";
//     begin
//         InsertTableRelation(Database::"Gen. Journal Batch", 0, Database::"Approval Entry", ApprovalEntry.FieldNo("Record ID to Approve"));
//         Workflowsetup.InsertDocApprovalWorkflowSteps(workflow, BuildItemJournalCreateConditions(generalJrnlRecord."Approval Status"::Open),
//         RunworkflowSendItemJournalDocForApprovalCode(),
//         BuildItemJournalCreateConditions(generalJrnlRecord."Approval Status"::"Pending for Approval"),
//         RunworkflowCancelItemJournalDocForApprovalCode(), WorkflowStepArgumnet, true);
//     end;
//     //General Journal


//     //General Journal
//     local procedure BuildItemJournalCreateConditions(Status: Enum "Approval Status Customize"): Text
//     var
//         generalJrnlRecord: Record "Gen. Journal Line";
//         WorkflowSetup: Codeunit "Workflow Setup";
//         genJournalCreateConditionsTxt: Label '<?xml version="1.0" encoding="utf-8" standalone="yes"?><ReportParameters><DataItems><DataItem name="Gen. Journal Line">%1</DataItem></DataItems></ReportParameters>';
//     begin
//         generalJrnlRecord.Reset();

//         generalJrnlRecord.SetRange("Approval Status", Status);
//         exit(StrSubstNo(genJournalCreateConditionsTxt, WorkflowSetup.Encode(generalJrnlRecord.GetView(false))));
//     end;
//     //General Journal
//     //Release Manual
//     procedure ReleaseManual(Variant: Variant)
//     begin
//         RecRef.GetTable(Variant);
//         case RecRef.Number of
//             Database::"Gen. Journal Line":
//                 ManuallyReleaseItemJournal(Variant);
//         end;
//     end;
//     //Release Manual

//     procedure ManuallyReleaseItemJournal(var genjrnlline: Record "Gen. Journal Line")
//     var
//         ErrorMsgPendingApproval: Label '%1 has been sent for approval.';
//         CheckWorkflowenabled: Label 'This document can only be released when the approval process is complete.';
//         generalJrnlRecord: Record "Gen. Journal Line";
//         RecgenjrnlBatch: Record "Gen. Journal Batch";
//     begin
//         case genjrnlline."Approval Status" of
//             genjrnlline."Approval Status"::Released:
//                 exit;
//             genjrnlline."Approval Status"::"Pending for Approval":
//                 Error(ErrorMsgPendingApproval, genjrnlline."Journal Template Name");
//             genjrnlline."Approval Status"::Open:
//                 begin
//                     RecgenjrnlBatch.Reset();
//                     RecgenjrnlBatch.SetRange("Journal Template Name", genjrnlline."Journal Template Name");
//                     RecgenjrnlBatch.SetRange(Name, genjrnlline."Journal Batch Name");
//                     //VariantRec := genjrnlline;
//                     VariantRec := RecgenjrnlBatch;
//                     if IsApprovalsWorkflowEnabled(VariantRec) then
//                         Error(CheckWorkflowenabled);
//                 end;
//         end;
//         generalJrnlRecord.Reset();
//         generalJrnlRecord.SetRange("Journal Template Name", genjrnlline."Journal Template Name");
//         generalJrnlRecord.SetRange("Journal Batch Name", genjrnlline."Journal Batch Name");
//         //if generalJrnlRecord.FindSet() then begin
//         generalJrnlRecord.ModifyAll("Approval Status", genjrnlline."Approval Status"::Released, true);
//         // end;
//     end;



//     //Open Record 

//     // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Page Management", OnConditionalCardPageIDNotFound, '', false, false)]

//     // local procedure OpenRecord(RecordRef: RecordRef; var CardPageID: Integer)
//     // var
//     // //ImprestHeader: Record "Imprest Header";
//     // begin
//     //     case RecordRef.Number of
//     //         Database::"Gen. Journal Batch":
//     //             begin
//     //                 CardPageID := GetGenJournalBatchPageID(RecordRef);
//     //             end;
//     //     end;
//     // end;
//     //Open Record

//     //flow document no in Approval Entry
//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnAfterPopulateApprovalEntryArgument', '', false, false)]
//     local procedure UpdateDocumentNo(var ApprovalEntryArgument: Record "Approval Entry"; var RecRef: RecordRef; var IsHandled: Boolean; WorkflowStepInstance: Record "Workflow Step Instance")
//     begin
//         case RecRef.Number of
//             Database::"Gen. Journal Batch":
//                 begin
//                     RecRef.SetTable(GenJournalBatch);
//                     ApprovalEntryArgument."Gen. Journal Template Name" := GenJournalBatch."Journal Template Name";
//                     ApprovalEntryArgument."Gen. Journal Batch Name" := GenJournalBatch.Name;
//                 end;
//         end;
//     end;

//     // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnBeforeApprovalEntryInsert', '', false, false)]
//     // local procedure OnBeforeApprovalEntryInsert(ApprovalEntryArgument: Record "Approval Entry"; ApproverId: Code[50]; var ApprovalEntry: Record "Approval Entry"; var IsHandled: Boolean; WorkflowStepArgument: Record "Workflow Step Argument")
//     // begin
//     //     ApprovalEntry."Cust Runn. Bill Line No." := ApprovalEntryArgument."Cust Runn. Bill Line No.";
//     //     ApprovalEntry."Work Runn. Bill Line No." := ApprovalEntryArgument."Work Runn. Bill Line No.";
//     //     ApprovalEntry."General Journal Template Name" := ApprovalEntryArgument."General Journal Template Name";
//     //     ApprovalEntry."General Journal Batch Name" := ApprovalEntryArgument."General Journal Batch Name";
//     //     ApprovalEntry.Validate("Global Dimension 1 Code", ApprovalEntryArgument."Global Dimension 1 Code");
//     //     ApprovalEntry.Validate("Global Dimension 2 Code", ApprovalEntryArgument."Global Dimension 2 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 3 Code", ApprovalEntryArgument."Shortcut Dimension 3 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 4 Code", ApprovalEntryArgument."Shortcut Dimension 4 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 5 Code", ApprovalEntryArgument."Shortcut Dimension 5 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 6 Code", ApprovalEntryArgument."Shortcut Dimension 6 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 7 Code", ApprovalEntryArgument."Shortcut Dimension 7 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 8 Code", ApprovalEntryArgument."Shortcut Dimension 8 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 9 Code", ApprovalEntryArgument."Shortcut Dimension 9 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 10 Code", ApprovalEntryArgument."Shortcut Dimension 10 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 11 Code", ApprovalEntryArgument."Shortcut Dimension 11 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 12 Code", ApprovalEntryArgument."Shortcut Dimension 12 Code");
//     //     ApprovalEntry.Validate("Shortcut Dimension 13 Code", ApprovalEntryArgument."Shortcut Dimension 13 Code");
//     // end;

//     // local procedure GetGenJournalBatchPageID(RecRef: RecordRef): Integer
//     // var
//     //     GenJournalBatch: Record "Gen. Journal Batch";
//     //     GeneralJournalLine: Record "Gen. Journal Line";
//     // begin
//     //     RecRef.SetTable(GenJournalBatch);
//     //     GeneralJournalLine.Reset();
//     //     GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch."Journal Template Name");
//     //     GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch.Name);
//     //     // GeneralJournalLine.SetRange("CIT Issue Return", GeneralJournalLine."CIT Issue Return"::" ");
//     //     if GeneralJournalLine.FindFirst() then begin
//     //         GeneralJournalLine."Journal Template Name" := GenJournalBatch."Journal Template Name";
//     //         GeneralJournalLine."Journal Batch Name" := GenJournalBatch.Name;
//     //         RecRef.GetTable(GeneralJournalLine);
//     //         exit(PAGE::"General Journal");
//     //     end;
//     //     RecRef.SetTable(GenJournalBatch);
//     //     GeneralJournalLine.Reset();
//     //     GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch."Journal Template Name");
//     //     GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch.Name);
//     //     //GeneralJournalLine.SetRange("CIT Issue Return", GeneralJournalLine."CIT Issue Return"::Issue);
//     //     if GeneralJournalLine.FindFirst() then begin
//     //         GeneralJournalLine."Journal Template Name" := GenJournalBatch."Journal Template Name";
//     //         GeneralJournalLine."Journal Batch Name" := GenJournalBatch.Name;
//     //         RecRef.GetTable(GeneralJournalLine);
//     //         // exit(PAGE::"CIT Customer Issue Items");
//     //     end;
//     //     RecRef.SetTable(GenJournalBatch);
//     //     GeneralJournalLine.Reset();
//     //     GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch."Journal Template Name");
//     //     GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch.Name);
//     //     // GeneralJournalLine.SetRange("CIT Issue Return", GeneralJournalLine."CIT Issue Return"::Return);
//     //     if GeneralJournalLine.FindFirst() then begin
//     //         GeneralJournalLine."Journal Template Name" := GenJournalBatch."Journal Template Name";
//     //         GeneralJournalLine."Journal Batch Name" := GenJournalBatch.Name;
//     //         RecRef.GetTable(GeneralJournalLine);
//     //         // exit(PAGE::"CIT Customer Return Items");
//     //     end;
//     // end;

//     procedure ItemJournalReOpen(var Rec: Record "Gen. Journal Line")
//     var
//         RecGeneralJournalLineL: Record "Gen. Journal Line";
//     begin
//         Rec.TestField("Approval Status", Rec."Approval Status"::Released);
//         if Dialog.Confirm('Do you want to Reopen the Document?', true) then begin
//             RecGeneralJournalLineL.Reset();
//             RecGeneralJournalLineL.SetRange("Journal Template Name", Rec."Journal Template Name");
//             RecGeneralJournalLineL.SetRange("Journal Batch Name", Rec."Journal Batch Name");
//             if RecGeneralJournalLineL.FindSet() then begin
//                 RecGeneralJournalLineL.ModifyAll("Approval Status", RecGeneralJournalLineL."Approval Status"::Open, true);
//                 RecGeneralJournalLineL.ModifyAll("Line Approved", false, true);
//             end;
//             // repeat
//             //   RecGeneralJournalLineL.Validate("Approval Status", RecGeneralJournalLineL."Approval Status"::Open);
//             // RecGeneralJournalLineL.Modify(true);
//             //until RecGeneralJournalLineL.Next = 0;
//         end;
//     end;


// }





