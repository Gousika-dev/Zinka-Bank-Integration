pageextension 90000 "Bank Payment Voucher Extn" extends "Bank Payment Voucher"
{
    layout
    {
        addafter("Account No.")
        {


            field("Recipient Bank Account"; Rec."Recipient Bank Account")
            {
                ApplicationArea = All;
                Caption = 'Recipient Bank Account';

            }
        }

        modify("Payment Type")
        {
            visible = false;
        }


        modify("Account No.")
        {
            Editable = IsLineEditable;
            trigger OnAfterValidate()
            var
                BankAccount: Record "Bank Account";
                NoSeries: Codeunit "No. Series";
                AxisBankSetup: Record "Axis Bank Setup";
            begin
                /*   BankAccount.Reset();
                  BankAccount.SetRange("Bank Account No.", Rec."Account No.");
                  if BankAccount.FindFirst() then begin
                      if BankAccount."Integrated" = true then begin
                          if Rec."Generate Batch ID" <> '' then //CIT193
                              Rec.Validate("Batch ID", Rec."Generate Batch ID") //CIT193
                          else begin
                              Rec.Validate("Batch ID", NoSeries.GetNextNo(AxisBankSetup."Batch Id", Today, false));
                              Rec."Generate Batch ID" := Rec."Batch ID"; //CIT193
                          end;

                      end;
                  end; */
            end;
        }
        modify("Bal. Account No.")
        {
            Editable = IsLineEditable;
        }
        modify("Amount")
        {
            Editable = IsLineEditable;
        }
        modify("Bal. Account Type")
        {
            Editable = IsLineEditable;
        }
        modify("Posting Date")
        {
            Editable = IsLineEditable;
        }
        modify("Document No.")
        {
            Editable = IsLineEditable;
        }
        modify("Incoming Document Entry No.")
        {
            Visible = false;
        }
        modify("Applies-to Ext. Doc. No.")
        {
            Visible = false;
        }
        modify("TCS Nature of Collection")
        {
            Visible = false;
        }
        modify("T.C.A.N. No.")
        {
            Visible = false;
        }
        modify("GST on Advance Payment")
        {
            Visible = false;
        }
        modify("GST TDS/GST TCS")
        {
            Visible = false;
        }
        modify("GST TCS State Code")
        {
            Visible = false;
        }
        modify("GST TDS/TCS Base Amount")
        {
            Visible = false;
        }
        modify("GST Group Code")
        {
            Visible = false;
        }
        modify("HSN/SAC Code")
        {
            Visible = false;
        }
        modify("Location State Code")
        {
            Visible = false;
        }
        modify("GST Group Type")
        {
            Visible = false;
        }
        modify("Vendor GST Reg. No.")
        {
            Visible = false;
        }
        modify("Location GST Reg. No.")
        {
            Visible = false;
        }
        modify("GST Vendor Type")
        {
            Visible = false;
        }
        modify("Amount Excl. GST")
        {
            Visible = false;
        }
        modify("Payer Information")
        {
            Visible = false;
        }
        modify("Transaction Information")
        {
            Visible = false;
        }
        modify("Business Unit Code")
        {
            Visible = false;
        }
        modify("Salespers./Purch. Code")
        {
            Visible = false;
        }
        modify("Campaign No.")
        {
            Visible = false;
        }
        modify("Currency Code")
        {
            Visible = false;
        }
        modify("EU 3-Party Trade")
        {
            Visible = false;
        }
        modify("VAT Bus. Posting Group")
        {
            Visible = false;
        }
        modify("VAT Prod. Posting Group")
        {
            Visible = false;
        }
        modify(Quantity)
        {
            Visible = false;
        }
        modify("Location Code")
        {
            Visible = false;
        }
        modify("VAT Amount")
        {
            Visible = false;
        }
        modify("VAT Difference")
        {
            Visible = false;
        }
        modify("Bal. VAT Amount")
        {
            Visible = false;
        }
        modify("Bal. VAT Difference")
        {
            Visible = false;
        }
        modify("Deferral Code")
        {
            Visible = false;
        }
        modify("Job Queue Status")
        {
            Visible = false;
        }
        modify("Bal. VAT Bus. Posting Group")
        {
            Visible = false;
        }
        modify("Bal. VAT Prod. Posting Group")
        {
            Visible = false;
        }
        modify("Bill-to/Pay-to No.")
        {
            Visible = false;
        }
        modify("Ship-to/Order Address Code")
        {
            Visible = false;
        }
        modify("Payment Terms Code")
        {
            Visible = false;
        }
        modify("Applied Automatically")
        {
            Visible = false;
        }
        modify("Applies-to Doc. No.")
        {
            Visible = true;
        }
        modify("Applies-to Doc. Type")
        {
            Visible = false;
        }
        modify("Applies-to ID")
        {
            Visible = false;
        }
        modify("On Hold")
        {
            Visible = false;
        }
        modify("Bank Payment Type")
        {
            Visible = false;
        }
        modify("Check Printed")
        {
            Visible = false;
        }
        modify("Reason Code")
        {
            Visible = false;
        }
        modify(Correction)
        {
            Visible = false;
        }
        modify("Direct Debit Mandate ID")
        {
            Visible = false;
        }
        addafter("Bal. Account No.")
        {
            field("Corp ID"; Rec."Corp ID")
            {
                ApplicationArea = All;
                Caption = 'Corp ID';
            }
            field("Trans Type"; Rec."Trans Type")
            {
                Editable = IsLineEditable;
                Caption = 'Transaction Type';
                ApplicationArea = All;
                ShowMandatory = true;
            }
            field("Batch ID"; Rec."Batch ID")
            {
                Editable = false;
                Caption = 'Line Unique ID';
                ApplicationArea = All;
            }
            field("Transaction Status"; Rec."Transaction Status")
            {
                Editable = false;
                Caption = 'Transaction Status';
                ApplicationArea = All;
            }
            field("UTR No"; Rec."UTR No")
            {
                Editable = false;
                Caption = 'UTR No';
                ApplicationArea = All;
            }
            field("Approved"; Rec."Approved")
            {
                Editable = false;
                Caption = 'Approved';
                ApplicationArea = All;
            }
            field("Approval Status"; Rec."Approval Status")
            {
                Editable = false;
                Caption = 'Approval Status';
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addafter(PostAndPrint)
        {
            group(AxisBankIntegration)
            {
                Caption = 'Axis Bank Integration';
                Image = Bank;


                action("Assign Batch ID")
                {
                    ApplicationArea = All;
                    Caption = 'Assign Batch ID';
                    Image = Apply;
                    Visible = false;
                    trigger OnAction()
                    begin

                        IF Rec."Batch ID" <> '' THEN
                            ERROR(Text00001);
                        // if Rec."Generate Batch ID" <> '' then
                        //     Rec.Validate("Batch ID", Rec."Generate Batch ID");
                        IF Rec."Batch ID" = '' then begin

                            CLEAR(DocNo);
                            axisBankSetup.GET;
                            axisBankSetup.TESTFIELD("Batch Id");
                            DocNo := NoSeriesMgmt.GetNextNo(axisBankSetup."Batch Id", Today, false);
                            GenJournalLine.RESET;
                            GenJournalLine.SETRANGE(GenJournalLine."Journal Template Name", Rec."Journal Template Name");
                            GenJournalLine.SETRANGE(GenJournalLine."Journal Batch Name", Rec."Journal Batch Name");
                            IF GenJournalLine.FINDSET THEN
                                REPEAT
                                    GenJournalLine."Batch ID" := DocNo;
                                    GenJournalLine.MODIFY;
                                UNTIL GenJournalLine.NEXT = 0;
                        end;

                        MESSAGE('Batch Id has been asigned successfully');
                    end;
                }
                action("Fund Transfer")
                {
                    ApplicationArea = All;
                    Caption = 'Fund Transfer';
                    //  visible = false;
                    Image = SendTo;
                    trigger OnAction()
                    var
                        AxisBankIntegration: Codeunit "Fund Transfer Process";
                        genJournalBatch: Record "Gen. Journal Batch";
                        EventSubscriber: Codeunit "Event Subscriber";
                        CheckGeneralJrnlLine: Record "Gen. Journal Line";
                    begin
                        CheckGeneralJrnlLine.Reset();
                        CheckGeneralJrnlLine.SetRange(CheckGeneralJrnlLine."Journal Template Name", Rec."Journal Template Name");
                        CheckGeneralJrnlLine.SetRange(CheckGeneralJrnlLine."Journal Batch Name", Rec."Journal Batch Name");
                        if CheckGeneralJrnlLine.FindSet() then
                            repeat
                                //    repeat
                                // Process each journal line for fund transfer
                                //if (GenJournalLine."Batch ID" <> '') and (GenJournalLine."Approval Status" = GenJournalLine."Approval Status"::Released) then begin
                                validateBeforeBankApproval(CheckGeneralJrnlLine);
                            // end;
                            //  until GenJournalLine.Next() = 0;
                            until checkgeneralJrnlLine.next() = 0;

                        GenJournalLine.Reset();
                        GenJournalLine.SetRange(GenJournalLine."Journal Template Name", Rec."Journal Template Name");
                        GenJournalLine.SetRange(GenJournalLine."Journal Batch Name", Rec."Journal Batch Name");
                        if GenJournalLine.FindSet() then begin
                            //    repeat
                            // Process each journal line for fund transfer
                            //if (GenJournalLine."Batch ID" <> '') and (GenJournalLine."Approval Status" = GenJournalLine."Approval Status"::Released) then begin
                            AxisBankIntegration.GenerateTokenandProcess(GenJournalLine);
                            // end;
                            //  until GenJournalLine.Next() = 0;
                        end;
                    end;
                }
                action("get Status")
                {
                    ApplicationArea = All;
                    Caption = 'Get Status - Axis Bank';
                    Image = Refresh;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;
                    trigger OnAction()
                    var
                        RepStatus: Report "Staging to Gen Jrnl";
                        GetStatusAPI: Codeunit "Get Status API";
                        GeneralJournalBatch: Record "Gen. Journal Batch";
                    begin
                        /*  GeneralJournalBatch.Reset();
                         GeneralJournalBatch.SetRange("Journal Template Name", Rec."Journal Template Name");
                         GeneralJournalBatch.SetRange("Name", Rec."Journal Batch Name");
                         if GeneralJournalBatch.FindFirst() then
                             GetStatusAPI.GenerateTokenAndProcess(GeneralJournalBatch); */
                        //Message('Get Status process completed. Check staging table for details.');
                        RepStatus.RunModal();
                    end;
                }
                action(Reopen)
                {
                    ApplicationArea = All;
                    Caption = 'Reopen';
                    Image = ReOpen;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = true;
                    trigger OnAction()
                    var
                        myInt: Integer;
                        UserSetup: Record "User Setup";
                        GenJournLine: Record "Gen. Journal Line";
                    begin
                        GenJournLine.Reset();
                        GenJournLine.SetRange("Journal Batch Name", rec."Journal Batch Name");
                        GenJournLine.SetRange("Journal Template Name", Rec."Journal Template Name");
                        GenJournLine.SetFilter("UTR No", '%1', ''); //Commented for testing
                        if GenJournLine.FindSet() then
                            REPEAT
                                if (GenJournLine."Approval Status" = GenJournLine."Approval Status"::Released) or (GenJournLine."Approval Status" = GenJournLine."Approval Status"::Rejected) then begin
                                    GenJournLine."Approval Status" := GenJournLine."Approval Status"::Open;
                                    GenJournLine."Approver User Id" := '';
                                    GenJournLine."Sender User id" := '';
                                    GenJournLine."Approval Sent On" := 0D;
                                    GenJournLine.MODIFY;
                                end;
                            UNTIL GenJournLine.NEXT = 0;
                    end;
                }

            }
        }
        addlast(Processing)
        {
            action(ImportLines)
            {
                ApplicationArea = All;
                Caption = 'Import Lines';
                Image = Import;

                trigger OnAction()
                var
                    XMLImport: XmlPort "ImportGenJournalLines";
                begin
                    XMLImport.SetTemplateBatch(
                        Rec."Journal Template Name",
                        Rec."Journal Batch Name");

                    XMLImport.Run();
                end;
            }
        }
        modify(SendApprovalRequestJournalBatch)
        {
            trigger OnAfterAction()
            var
                myInt: Integer;
                UserSetup: Record "User Setup";
            begin

                UserSetup.Get(UserId);
                if UserSetup."Approver ID" <> '' then begin
                    CurrPage.SETSELECTIONFILTER(Rec);
                    IF Rec.FINDFIRST THEN
                        REPEAT
                            Rec."Approval Status" := Rec."Approval Status"::"Pending for Approval";
                            Rec."Sender User id" := USERID;
                            Rec."Approver User Id" := UserSetup."Approver ID";
                            Rec."Approval Sent On" := TODAY;
                            Rec.MODIFY;
                        UNTIL Rec.NEXT = 0;
                    //MESSAGE('Entries are sent for Approval');
                end;
            end;

        }
    }

    var
        axisBankSetup: Record "Axis Bank Setup";
        NoSeriesMgmt: Codeunit "No. Series";
        GenJournalLine: Record "Gen. Journal Line";
        Text00001: label 'Batch Id already asigned for the entries';
        DocNo: Code[20];
        IsLineEditable: Boolean;

    trigger OnOpenPage()
    begin
        UpdateLineEditability();
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateLineEditability();
    end;

    local procedure UpdateLineEditability()
    begin
        // Make lines non-editable if approved or approval status is not Open
        if Rec."Approved" then
            IsLineEditable := false
        else if Rec."Approval Status" <> Rec."Approval Status"::Open then
            IsLineEditable := false
        else
            IsLineEditable := true;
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