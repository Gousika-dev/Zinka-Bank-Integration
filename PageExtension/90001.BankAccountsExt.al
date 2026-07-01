pageextension 90001 "Bank Account Ext" extends "Bank Account Card"
{
    layout
    {
        addafter("Bank Account No.")
        {
            field(Integrated; Rec.Integrated)
            {
                Caption = 'Integrated';
                ApplicationArea = All;
            }
        }
    }
    actions
    {
        addafter("Ledger E&ntries")
        {
            action(CorpIDMasters)
            {
                Caption = 'Corp ID Masters';
                ApplicationArea = All;
                Image = View;
                RunObject = page "Corp ID Masters";
                RunPageLink = "Bank Account No." = field("No.");
            }
        }
        addafter("Ledger E&ntries_Promoted")
        {
            actionRef(CorpIDMasters_Promoted; CorpIDMasters)
            {
            }
        }
    }
}