tableextension 90001 "Approval EntryExt" extends "Approval Entry"
{
    fields
    {
        field(90000; "Gen. Journal Template Name"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(90001; "Gen. Journal Batch Name"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
    }
}