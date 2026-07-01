pageextension 90007 "Gen Led Entry Ext" extends "General Ledger Entries"
{
    layout
    {
        // Add changes to page layout here
        addafter("Amount")
        {
            field("UTR No."; Rec."UTR No.")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}