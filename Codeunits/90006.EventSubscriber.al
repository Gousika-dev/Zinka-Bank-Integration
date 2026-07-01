codeunit 90006 "Event Subscriber"
{
    trigger OnRun()
    begin

    end;

    [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnBeforeActionEvent, 'Post', false, false)]
    local procedure OnBeforeActionEventPost(var Rec: Record "Gen. Journal Line")
    var
        GenJournLine: Record "Gen. Journal Line";
    begin
        GenJournLine.Reset();
        GenJournLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        GenJournLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
        GenJournLine.SetRange("Approval Status", GenJournLine."Approval Status"::Released);
        GenJournLine.SetFilter("Trans Type", '<>%1', GenJournLine."Trans Type"::" ");

        // Check for PROCESSED lines missing UTR No
        GenJournLine.SetRange("Transaction Status", 'PROCESSED');
        GenJournLine.SetRange("UTR No", '');
        if GenJournLine.FindFirst() then
            Error('UTR No. is missing for line %1. Please update UTR No. and try again.', GenJournLine."Line No.");

        // Check if at least one PROCESSED line exists (any UTR status)
        GenJournLine.SetRange("UTR No"); // clear UTR filter
        if not GenJournLine.FindFirst() then
            Error('No processed lines found in this batch. Posting is not allowed.');

        // Check for REJECTED lines
        GenJournLine.SetRange("Transaction Status", 'REJECTED');
        if GenJournLine.FindFirst() then
            Error('Journal Line %1 is rejected. Posting is not allowed. Please select processed lines manually.', GenJournLine."Line No.");

    end;

    [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnBeforeActionEvent, 'SendApprovalRequestJournalBatch', false, false)]
    local procedure OnBeforeSendApprovalRequestJournalBatch(var Rec: Record "Gen. Journal Line")
    var
        ErrorMsg: Text;
        UserSetup: Record "User Setup";
        genJournLine1: Record "Gen. Journal Line";
    begin
        // Step 1: Validate Batch ID is not empty
        if not ValidateBatchID(Rec, ErrorMsg) then begin
            Error(ErrorMsg);
            exit;
        end;

        genJournLine1.Reset();
        genJournLine1.SetRange("Journal Template Name", Rec."Journal Template Name");
        genJournLine1.SetRange("Journal Batch Name", Rec."Journal Batch Name");
        genJournLine1.SetFilter("Approval Status", '%1', Rec."Approval Status"::"open");
        genJournLine1.SetFilter("Trans Type", '<>%1', Rec."Trans Type"::" ");
        if not genJournLine1.FindFirst() then begin
            Error('There are lines in the batch that are not open for approval. Please correct the approval status and try again.');
        end;
        // // // Step 2: Validate Preview Posting
        // UserSetup.GET(USERID);
        // IF UserSetup."Approver ID" = '' THEN
        //     ERROR('Map the Approver Id for User %1 in User Setup', USERID);

        genJournLine1.Reset();
        genJournLine1.SetRange("Journal Template Name", Rec."Journal Template Name");
        genJournLine1.SetRange("Journal Batch Name", Rec."Journal Batch Name");
        genJournLine1.SetFilter("Trans Type", '<>%1', Rec."Trans Type"::" ");
        if genJournLine1.FindFirst() then begin
            ValidatePreviewPosting(Rec);
        end;

    end;

    local procedure ValidateBatchID(Rec: Record "Gen. Journal Line"; var ErrorMsg: Text): Boolean
    var
        GenJournalLine: Record "Gen. Journal Line";

    begin
        GenJournalLine.Reset();
        GenJournalLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        GenJournalLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
        GenJournalLine.SetFilter("Trans Type", '<>%1', GenJournalLine."Trans Type"::" ");
        if GenJournalLine.FindSet() then
            repeat
                if GenJournalLine."Batch ID" = '' then begin
                    ErrorMsg := StrSubstNo('Batch ID is required for line %1 in batch %2', GenJournalLine."Line No.", GenJournalLine."Journal Batch Name");
                    exit(false);
                end;
            until GenJournalLine.Next() = 0;

        exit(true);
    end;

    local procedure ValidatePreviewPosting(Rec: Record "Gen. Journal Line")
    var
        GenJnlPost: Codeunit "Gen. Jnl.-Post Cust";
        GenJournalLine: Record "Gen. Journal Line";
    begin
        GenJournalLine.Reset();
        GenJournalLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        GenJournalLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
        GenJournalLine.SetFilter("Trans Type", '<>%1', Rec."Trans Type"::" ");
        if GenJournalLine.findset() then
            repeat
                ValidateBeforeBankApproval(GenJournalLine);
            until GenJournalLine.next = 0;

        GenJnlPost.Preview(Rec);
    end;


    procedure InsertDataInAxisStagingTable(generalJournalLine: Record "Gen. Journal Line")
    var
        AxisStagingTable1: Record "Bank Integration Staging";
        AxisStagingTable: Record "Bank Integration Staging";
        companyinformation: Record "Company Information";
    begin
        AxisStagingTable.Reset();
        AxisStagingTable.SetRange("Batch No", generalJournalLine."Batch ID");
        if not AxisStagingTable.FindFirst() then begin
            AxisStagingTable.Init();
            if AxisStagingTable1.FindLast() then
                AxisStagingTable."Entry No." := AxisStagingTable1."Entry No." + 1
            else
                AxisStagingTable."Entry No." := 1;

            AxisStagingTable."Batch No" := generalJournalLine."Batch ID";
            AxisStagingTable."Journal Template Name" := generalJournalLine."Journal Template Name";
            AxisStagingTable."Journal Batch Name" := generalJournalLine."Journal Batch Name";
            AxisStagingTable."UTR No" := generalJournalLine."UTR No";
            AxisStagingTable."Transaction Status" := generalJournalLine."Transaction Status";
            AxisStagingTable.CRN := generalJournalLine."Document No.";
            AxisStagingTable."Amount" := generalJournalLine.Amount;
            AxisStagingTable."Processing Date" := CurrentDateTime;
            AxisStagingTable."Vendor Code" := generalJournalLine."Account No.";
            AxisStagingTable."Payment Mode" := Format(generalJournalLine."Trans Type");
            // AxisStagingTable."Corp Code" := 
            AxisStagingTable."Response Code" := '';
            AxisStagingTable."Status Description" := '';
            AxisStagingTable.Insert();
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]

    procedure RunWorkflowOnSendDocForApproval(var Variant: Variant)
    var
        RecRef: RecordRef;
        WorkflowManagement: Codeunit "Workflow Management";
        GenJrnlLine: Record "Gen. Journal Line";
        genJrnlBatch: Record "Gen. Journal Batch";
    begin

        RecRef.GetTable(Variant);
        case RecRef.Number() of
            //General Journal
            Database::"Gen. Journal Batch":
                begin
                    RecRef.SetTable(genJrnlBatch);
                    GenJrnlLine.Reset();
                    GenJrnlLine.SetRange("Journal Batch Name", genJrnlBatch.Name);
                    GenJrnlLine.SetRange("Journal Template Name", genJrnlBatch."Journal Template Name");
                    if GenJrnlLine.FindSet() then begin
                        repeat
                            GenJrnlLine."Approval Status" := GenJrnlLine."Approval Status"::"Pending for Approval";
                            GenJrnlLine.Modify();
                        until GenJrnlLine.Next() = 0;
                    end
                    else begin
                        Error('There are no lines are pending for approval in the selected batch');
                    end;
                end;
        // General Journal
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnCancelGeneralJournalBatchApprovalRequest', '', false, false)]

    procedure RunWorkflowOnCancelApprovalRequest(var GenJournalBatch: Record "Gen. Journal Batch")
    var
        RecRef: RecordRef;
        WorkflowManagement: Codeunit "Workflow Management";
        GenJrnlLine: Record "Gen. Journal Line";
    begin
        // RecRef.GetTable(GenJournalBatch);


        GenJrnlLine.Reset();
        GenJrnlLine.SetRange("Journal Batch Name", GenJournalBatch.Name);
        GenJrnlLine.SetRange("Journal Template Name", GenJournalBatch."Journal Template Name");
        if GenJrnlLine.FindSet() then
            repeat
                GenJrnlLine."Approval Status" := GenJrnlLine."Approval Status"::Open;
                GenJrnlLine.Modify();
            until GenJrnlLine.Next() = 0;
        // end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", OnReleaseDocument, '', false, false)]
    local procedure WorkflowResHandling_OnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        Variant_var: Variant;
    begin
        Variant_var := RecRef;
        if IntegrationReleaseDocument(Variant_var, Handled) then
            exit;
    end;

    procedure IntegrationReleaseDocument(var Variant: Variant; var Handled: Boolean): Boolean

    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Variant);
        case RecRef.Number() of
            //General Journal
            Database::"Gen. Journal Batch":
                begin
                    ReleaseItemJournalocument(Variant);
                    Handled := true;
                    exit(true);
                end;
            // General Journal
            else
                exit(false);
        end;
    end;

    // General Journal
    procedure ReleaseItemJournalocument(var GenJournalBatch_L: Record "Gen. Journal Batch")
    GeneralJournalLine: Record "Gen. Journal Line";
    begin
        GeneralJournalLine.Reset();
        GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch_L."Journal Template Name");
        GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch_L.Name);
        GeneralJournalLine.ModifyAll("Approval Status", GeneralJournalLine."Approval Status"::Released, true);
        GeneralJournalLine.ModifyAll(Approved, true, true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", OnOpenDocument, '', false, false)]
    local procedure WorkflowResponseHandling_OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        Variant_Var: Variant;
    begin
        Variant_Var := RecRef;
        if IntegrationOpenDocument(Variant_Var, Handled) then
            exit;
    end;

    procedure IntegrationOpenDocument(var Variant: Variant; var Handled: Boolean): Boolean
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(Variant);
        case RecRef.Number() of
            // General Journal
            Database::"Gen. Journal Batch":
                begin
                    OpenItemJournalDocment(Variant);
                    Handled := true;
                    exit(true);
                end;
            //General Journal
            else
                exit(false);
        end;
    end;

    //General Journal
    procedure OpenItemJournalDocment(var GenJournalBatch_L: Record "Gen. Journal Batch")
    var
        GeneralJournalLine: Record "Gen. Journal Line";
    begin
        GeneralJournalLine.Reset();
        GeneralJournalLine.SetRange("Journal Template Name", GenJournalBatch_L."Journal Template Name");
        GeneralJournalLine.SetRange("Journal Batch Name", GenJournalBatch_L.Name);

        GeneralJournalLine.ModifyAll("Approval Status", GeneralJournalLine."Approval Status"::Open, true);
        GeneralJournalLine.ModifyAll(Approved, false, true);
    end;


    //CIT367
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnApproveApprovalRequest, '', false, false)]
    local procedure UpdateGenJnl(var ApprovalEntry: Record "Approval Entry")
    var
        GenJnlBatch: Record "Gen. Journal Batch";
        GenJnlLine: Record "Gen. Journal Line";
        RecRef: RecordRef;
        GenJounlLine: Record "Gen. Journal Line";
        fundTransferProcess: Codeunit "Fund Transfer Process";
        IsSuccess: boolean;
    begin
        if ApprovalEntry."Table ID" <> Database::"Gen. Journal Batch" then
            exit;
        RecRef.Get(ApprovalEntry."Record ID to Approve");
        RecRef.SetTable(GenJnlBatch);
        Clear(IsSuccess);
        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", GenJnlBatch."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", GenJnlBatch.Name);
        if GenJnlLine.FindSet() then begin
            GenJnlLine.ModifyAll("Approval Status", GenJnlLine."Approval Status"::Released);
            GenJnlLine.ModifyAll("Sender User id", ApprovalEntry."Sender ID");
            GenJnlLine.ModifyAll("Approval Sent On", ApprovalEntry."Date-Time Sent for Approval".Date);
            GenJnlLine.ModifyAll("Approver User Id", ApprovalEntry."Approver ID");
            GenJnlLine.ModifyAll("Approved/Rejected On", ApprovalEntry.SystemModifiedAt.Date);
        end;

        GenJounlLine.Reset();
        GenJounlLine.SetRange("Journal Batch Name", GenJnlBatch.Name);
        GenJounlLine.SetRange("Journal Template Name", GenJnlBatch."Journal Template Name");
        GenJnlLine.SetRange("Approval Status", GenJnlLine."Approval Status"::Released);
        if GenJounlLine.FindSet() then begin
            //repeat
            // Call Fund Transfer Process Codeunit
            if (GenJounlLine."Batch ID" <> '') and (GenJounlLine."Approval Status" = GenJounlLine."Approval Status"::Released) then begin
                FundTransferProcess.GenerateTokenandProcess(GenJounlLine);
            end;
        end;
        if IsSuccess then
            message('Fund Transfer Process is intiated with bank for all entries')
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnRejectApprovalRequest, '', false, false)]
    local procedure UpdateGenJnlOnReject(var ApprovalEntry: Record "Approval Entry")
    var
        GenJnlBatch: Record "Gen. Journal Batch";
        GenJnlLine: Record "Gen. Journal Line";
        RecRef: RecordRef;
    begin
        if ApprovalEntry."Table ID" <> Database::"Gen. Journal Batch" then
            exit;
        RecRef.Get(ApprovalEntry."Record ID to Approve");
        RecRef.SetTable(GenJnlBatch);

        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", GenJnlBatch."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", GenJnlBatch.Name);
        if GenJnlLine.FindSet() then begin
            GenJnlLine.ModifyAll("Approval Status", GenJnlLine."Approval Status"::Rejected);
            GenJnlLine.ModifyAll("Sender User id", ApprovalEntry."Sender ID");
            GenJnlLine.ModifyAll("Approval Sent On", ApprovalEntry."Date-Time Sent for Approval".Date);
            GenJnlLine.ModifyAll("Approver User Id", ApprovalEntry."Approver ID");
            GenJnlLine.ModifyAll("Approved/Rejected On", ApprovalEntry.SystemModifiedAt.Date);
        end;

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", OnCancelGeneralJournalBatchApprovalRequest, '', false, false)]
    local procedure OnCancelGeneralJournalBatchApprovalRequest(var GenJournalBatch: Record "Gen. Journal Batch")
    var
        GenJnlBatch: Record "Gen. Journal Batch";
        GenJnlLine: Record "Gen. Journal Line";
        RecRef: RecordRef;
    begin
        GenJnlLine.Reset();
        GenJnlLine.SetRange("Journal Template Name", GenJnlBatch."Journal Template Name");
        GenJnlLine.SetRange("Journal Batch Name", GenJnlBatch.Name);
        GenJnlLine.SetRange("Approval Status", GenJnlLine."Approval Status"::"Pending for Approval");
        if GenJnlLine.FindSet() then begin
            GenJnlLine.ModifyAll("Approval Status", GenJnlLine."Approval Status"::Open);
        end;
    end;



    [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnModifyRecordEvent, '', false, false)]
    local procedure OnModifyRecordEvent_BankPaymentVoucher(var Rec: Record "Gen. Journal Line"; var xRec: Record "Gen. Journal Line"; var AllowModify: Boolean)
    begin
        //EBT0.001 START
        IF Rec."Approval Status" = Rec."Approval Status"::"Pending for Approval" THEN
            ERROR('You are not authorized to modify entry which is pending for Approval');
        //EBT0.001 END
        IF Rec."Approval Status" = Rec."Approval Status"::Released THEN
            ERROR('You are not authorized to modify entry which is Released');

    end;

    [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnDeleteRecordEvent, '', false, false)]
    local procedure OnDeleteRecordEvent_BankPaymentVoucher(var Rec: Record "Gen. Journal Line"; var AllowDelete: Boolean)
    var
        Text002: Label 'You are not Authorized to delete Pending for approval entries.';
        Text003: Label 'You are not Authorized to delete Released entries.';
    begin
        //EBT0.001 START
        IF Rec."Approval Status" = Rec."Approval Status"::"Pending for Approval" THEN
            ERROR(Text002);
        //EBT0.001 END
        IF Rec."Approval Status" = Rec."Approval Status"::"Released" THEN
            ERROR(Text003);
    end;



    [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnBeforeActionEvent, 'SendApprovalRequestJournalLine', false, false)]
    local procedure OnBeforeActionEvent_BankPaymentVoucher_SendApprovalJrnlLine(var Rec: Record "Gen. Journal Line")
    begin
        Rec.TESTFIELD("Batch ID");//CIT201
    end;


    [EventSubscriber(ObjectType::Table, Database::"G/L Entry", OnAfterCopyGLEntryFromGenJnlLine, '', false, false)]
    local procedure OnAfterCopyGLEntryFromGenJnlLine_GLENTRY(var GLEntry: Record "G/L Entry"; var GenJournalLine: Record "Gen. Journal Line")
    var
        GLSetup: Record "General Ledger Setup";
        DimensionValue: Record "Dimension Value";
    begin
        GLEntry."UTR No." := GenJournalLine."UTR No";
        // GLEntry.Modify();

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Bank Acc. Reconciliation Post", OnCloseBankAccLedgEntryOnBeforeBankAccLedgEntryModify, '', false, false)]
    local procedure OnCloseBankAccLedgEntryOnBeforeBankAccLedgEntryModify(var BankAccountLedgerEntry: Record "Bank Account Ledger Entry"; BankAccReconciliationLine: Record "Bank Acc. Reconciliation Line")
    begin
        BankAccountLedgerEntry."UTR No." := BankAccReconciliationLine."UTR No."; //VF1.0
        BankAccountLedgerEntry."Trans Type" := BankAccReconciliationLine."Trans Type";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", OnPostBankAccOnBeforeBankAccLedgEntryInsert, '', false, false)]
    local procedure OnBeforePostBankAcc_GenJrnlPostLine(var BankAccountLedgerEntry: Record "Bank Account Ledger Entry"; var GenJournalLine: Record "Gen. Journal Line"; BankAccount: Record "Bank Account"; var TempGLEntryBuf: Record "G/L Entry" temporary; var NextTransactionNo: Integer; GLRegister: Record "G/L Register")
    begin

        BankAccountLedgerEntry."UTR No." := GenJournalLine."UTR No";
        BankAccountLedgerEntry."Trans Type" := GenJournalLine."Trans Type";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnAfterVendLedgEntryInsert', '', false, false)]
    local procedure OnPostVend_UpdateUTR(
        var VendorLedgerEntry: Record "Vendor Ledger Entry"; GenJournalLine: Record "Gen. Journal Line")
    begin
        VendorLedgerEntry."UTR No." := GenJournalLine."UTR No";
        VendorLedgerEntry.Modify();
    end;

    local procedure ValidateBeforeBankApproval(var GenJnlLine: Record "Gen. Journal Line")
    var
        Vendor: Record Vendor;
        VendorBank: Record "Vendor Bank Account";
        BankAcc: Record "Bank Account";
        AxisSetup: Record "Axis Bank Setup"; // your setup table
        NewGuid: Guid;
    begin
        // ===== Journal Mandatory =====
        GenJnlLine.TestField("Posting Date");
        GenJnlLine.TestField(Amount);
        GenJnlLine.TestField("Account No."); // Vendor No
        GenJnlLine.TestField("Bal. Account No."); // Corporate Bank
        GenJnlLine.TestField("Trans Type");
        GenJnlLine.TestField("Corp ID");
        GenJnlLine.TestField(narration); //CIT193
        GenJnlLine.TestField("Generate Batch ID"); //CIT193


        // ===== Bank Setup (Hard codes / Channel / Mode) =====
        AxisSetup.Get();
        AxisSetup.TestField("Channel ID");

        // ===== Corporate Account Number =====
        BankAcc.Get(GenJnlLine."Bal. Account No.");
        BankAcc.TestField("Bank Account No.");

        // ===== Vendor =====
        Vendor.Get(GenJnlLine."Account No.");
        Vendor.TestField(Name);

        // ===== Vendor Bank Account =====
        VendorBank.SetRange("Vendor No.", Vendor."No.");
        if not VendorBank.FindFirst() then
            Error('Vendor bank account not found for vendor %1', Vendor."No.");

        VendorBank.TestField("Bank Account No.");
        VendorBank.TestField("SWIFT Code");
        VendorBank.TestField(Name);
        ValidateVendorBankName(VendorBank.Name);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line",
                     'OnAfterPostVend', '', false, false)]
    local procedure AfterPostBankPayment(var GenJournalLine: Record "Gen. Journal Line")
    var
        GenJnlPostPreview: Codeunit "Gen. Jnl.-Post Preview";
    begin
        if GenJournalLine."Document Type" = GenJournalLine."Document Type"::Payment then begin
            if GenJnlPostPreview.IsActive() then
                exit; // Don't send email when it's in preview posting
                      // SendMail(GenJournalLine); //Commented for testing
        end;
    end;

    local procedure SendMail(GenJournalLine: Record "Gen. Journal Line")
    var
        VLE: Record "Vendor Ledger Entry";
        VLEFilter: Record "Vendor Ledger Entry";
        RecRef: RecordRef;
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Email: Codeunit Email;
        EmailMsg: Codeunit "Email Message";
        Vendor: Record Vendor;
        Recipients: List of [Text];
    begin


        Vendor.Get(GenJournalLine."Account No.");

        VLE.SetRange("Vendor No.", GenJournalLine."Account No.");
        VLE.SetRange("Document No.", GenJournalLine."Document No.");
        VLE.SetRange("Posting Date", GenJournalLine."Posting Date");
        VLE.SetRange("Document Type", VLE."Document Type"::Payment);

        RecRef.GetTable(VLE);

        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"Payment Advice Report", '', ReportFormat::Pdf, OutStr, RecRef);
        TempBlob.CreateInStream(InStr);

        Recipients.Add(Vendor."E-Mail");

        EmailMsg.Create(
            Recipients,
            'Payment Advice - ' + VLE."Document No.",
            'Please find attached payment advice.',
            true);

        EmailMsg.AddAttachment('PaymentAdvice.pdf', 'PDF', InStr);

        Email.Send(EmailMsg);
    end;

    //CIT193 Commented Begin out as no publisher available 

    /*  [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnBeforeValidateBeforePost, '', false, false)]
     local procedure OnBeforeValidateBeforePost(var GenJournalLine: Record "Gen. Journal Line"; var IsHandled: Boolean)
     begin
         if GenJournalLine."Trans Type" <> GenJournalLine."Trans Type"::" " then
             IsHandled := true;
     end;

     [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnBeforeValidateBeforePostAndPrint, '', false, false)]
     local procedure OnBeforeValidateBeforePostAndPrint(var GenJournalLine: Record "Gen. Journal Line"; var IsHandled: Boolean)
     begin
         if GenJournalLine."Trans Type" <> GenJournalLine."Trans Type"::" " then
             IsHandled := true;
     end;

     [EventSubscriber(ObjectType::Page, Page::"Bank Payment Voucher", OnBeforeValidateBeforePreview, '', false, false)]
     local procedure OnBeforeValidateBeforePreview(var GenJournalLine: Record "Gen. Journal Line"; var IsHandled: Boolean)
     begin
         if GenJournalLine."Trans Type" <> GenJournalLine."Trans Type"::" " then
             IsHandled := true;
     end; */ //CIT193 Commented End out as no publisher available 


    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforePostGenJnlLine', '', false, false)]
    // local procedure CheckBeforePosting(var GenJournalLine: Record "Gen. Journal Line")
    // begin

    //     if GenJournalLine."Transaction Status" = 'REJECTED' then
    //         Error('Journal Line %1 is rejected. Posting is not allowed need to select manually for processed Line.',
    //               GenJournalLine."Line No.");
    // end;
    local procedure ValidateVendorBankName(BankName: Text[100])
    var
        i: Integer;
        Ch: Char;
    begin
        if (BankName <> '') and (CopyStr(BankName, 1, 1) = ' ') then
            Error('Name cannot start with a space for Vendor Bank Name - %1.', BankName);

        for i := 1 to StrLen(BankName) do begin
            Ch := BankName[i];
            if not (
                (Ch in ['A' .. 'Z']) or
                (Ch in ['a' .. 'z']) or
                (Ch in ['0' .. '9']) or
                //  (Ch = '-') or
                (Ch = ' ') or
                (Ch = '.')
            // (Ch = '&') or
            //  (Ch = '/')
            ) then
                Error('Name contains invalid special character "%1" for Vendor Bank Name - %2.', Ch, BankName);
        end;
    end;
}
