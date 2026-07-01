tableextension 90007 "Vendor Led entry Ext" extends "Vendor Ledger Entry"
{
    fields
    {
        // Add changes to table fields here
        field(90007; "UTR No."; Code[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'UTR No.';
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