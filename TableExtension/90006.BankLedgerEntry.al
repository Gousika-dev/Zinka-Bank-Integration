tableextension 90006 "Bank Ledger Entry Ext" extends "Bank Account Ledger Entry"
{
    fields
    {
        field(90007; "UTR No."; Text[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'UTR No.';
        }
        field(90009; "Trans Type"; Enum "Transaction Type Custom")
        {

            Caption = 'Trans Type';
            DataClassification = ToBeClassified;
        }

    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}