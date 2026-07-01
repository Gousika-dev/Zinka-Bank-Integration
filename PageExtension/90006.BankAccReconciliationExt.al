pageextension 90006 "BankAcc Reconciliation Ext" extends "Bank Acc. Reconciliation Lines"
{
    layout
    {
        // Add changes to page layout here
        addafter("Applied Amount")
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