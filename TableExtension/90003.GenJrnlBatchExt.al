tableextension 90003 "General Jrnl Batch Ext" extends "Gen. Journal Batch"
{
    fields
    {
        field(90000; "WorkFlow Enabled"; Boolean)
        {
            DataClassification = ToBeClassified;
            Caption = 'WorkFlow Enabled';
        }
    }
}