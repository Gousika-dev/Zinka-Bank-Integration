tableextension 90000 "Gen Journal Line Ext" extends "Gen. Journal Line"
{
    fields
    {
        field(90000; "Approval Status"; Enum "Approval Status Customize")
        {
            DataClassification = ToBeClassified;
        }
        field(90001; "Sender User id"; Code[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'Sender User id';
        }
        field(90002; "Approver User Id"; Code[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'Approver User Id';
        }
        field(90003; "Approval Sent On"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Approval Sent On';
        }
        field(90004; "Approved/Rejected On"; Date)
        {
            DataClassification = ToBeClassified;
            Caption = 'Approved/Rejected On';
        }
        field(90005; "Batch ID"; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Batch ID';
        }
        field(90006; "Line Approved"; Boolean)
        {
            DataClassification = ToBeClassified;
            Caption = 'Approved';
            Editable = false;
        }
        field(90007; "UTR No"; Code[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'UTR No';
        }
        field(90008; "Transaction Status"; Text[100])
        {
            DataClassification = ToBeClassified;
            Caption = 'Transaction Status';
        }
        field(90009; "Trans Type"; Enum "Transaction Type Custom")
        {
            DataClassification = ToBeClassified;
            Caption = 'Trans Type';
            trigger OnValidate()
            var
            begin
                if xrec."Trans Type" = xRec."Trans Type"::" " then
                    AssignBatchID();
                if rec."Trans Type" = rec."Trans Type"::" " then
                    clearbatchid();
            end;
        }
        modify("Account No.")
        {
            trigger OnAfterValidate()
            var
                vendorbankaccount: Record "Vendor Bank Account";
                count: Integer;
            begin
                if xRec."Account No." = '' then
                    AssignBatchID();
                if rec."Account No." = '' then
                    clearbatchid();

                if (rec."Account Type" = rec."Account Type"::Vendor) then begin
                    vendorbankaccount.SetRange("Vendor No.", rec."Account No.");
                    if vendorbankaccount.FindSet() then begin
                        repeat
                            count += 1;
                        until vendorbankaccount.Next() = 0;
                        if count = 1 then
                            rec."Recipient Bank Account" := vendorbankaccount."Bank Account No.";
                    end;
                end;
            end;
        }
        modify("Bal. Account No.")
        {
            trigger OnAfterValidate()
            var
                BankAccount: Record "Bank Account";
            begin
                if xRec."Bal. Account No." = '' then
                    AssignBatchID();
                if rec."Bal. Account No." = '' then
                    clearbatchid()
                else begin
                    BankAccount.Get(rec."Bal. Account No.");
                    if not BankAccount.Integrated then
                        clearbatchid();
                end;


            end;
        }
        field(90011; "Corp ID"; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Corp ID';
            TableRelation = "Corp ID Masters"."Corp ID" where("Bank Account No." = field("Bal. Account No."));
        }
    }

    procedure AssignBatchID()
    var
        Noseries: Codeunit "No. Series";
        AxisBankSetup: Record "Axis Bank Setup";
        BankAccount: Record "Bank Account";
    begin
        AxisBankSetup.Get();
        if Rec."Bal. Account Type" <> Rec."Bal. Account Type"::"Bank Account" then
            exit;
        // if Rec."Generate Batch ID" <> '' then
        // Rec."Batch ID" := Rec."Generate Batch ID";
        if BankAccount.Get(Rec."Bal. Account No.") then begin
            if BankAccount.Integrated then begin
                if (Rec."Trans Type" <> Rec."Trans Type"::" ") and (Rec."Account No." <> '') and (Rec."Account Type" = Rec."Account Type"::Vendor) then
                    Rec."Batch ID" := Noseries.GetNextNo(AxisBankSetup."Batch Id", 0D);
            end;
        end;
    end;

    procedure clearbatchid()
    begin
        Rec."Batch ID" := '';
    end;
}