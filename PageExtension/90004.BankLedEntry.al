pageextension 90004 "Bank AccLed Entry Ext" extends "Bank Account Ledger Entries"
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