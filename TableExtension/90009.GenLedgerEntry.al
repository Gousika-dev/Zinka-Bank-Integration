tableextension 90009 "General Led Entry Ext" extends "G/L Entry"
{
    fields
    {
        // Add changes to table fields here
        field(90008; "UTR No."; Text[50])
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