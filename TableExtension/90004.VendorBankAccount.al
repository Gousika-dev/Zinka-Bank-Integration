tableextension 90004 "Vendor Bank Account Ext" extends "Vendor Bank Account"
{
    fields
    {

        field(90000; beneAddr3; Text[100])
        {
            Caption = 'Beneficiary Address 3';
            DataClassification = ToBeClassified;
        }
        field(90001; "CorpID"; Code[20])
        {
            Caption = 'Corp ID';
            DataClassification = ToBeClassified;
            TableRelation = "Corp ID Masters"."Corp ID";
        }
    }

    keys
    {
        // key(key2; "Bank Account No.")
        // {
        //     // Clustered = true;
        // }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }
}