pageextension 90002 "General Jrnl Batch Ext" extends "General Journal Batches"
{
    layout
    {
        addafter("Posting No. Series")
        {
            field("WorkFlow Enabled"; Rec."WorkFlow Enabled")
            {
                ApplicationArea = All;
            }
        }
    }
}