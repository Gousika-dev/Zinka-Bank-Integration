table 90002 "Axis Error Log"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(2; "Error Message"; Text[500])
        {
            DataClassification = ToBeClassified;
        }
        field(3; "Error Details"; Text[2048])
        {
            DataClassification = ToBeClassified;
        }
        field(4; "Journal Template Name"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(5; "Journal Batch Name"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(6; "Document No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(7; "Error Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","Batch ID Missing","Preview Posting","API Call","Approval Request","Validation";
        }
        field(8; "Error Date"; DateTime)
        {
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(9; "User ID"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(10; "Staging Entry No."; Integer)
        {
            DataClassification = ToBeClassified;
            //TableRelation = "Bank Integration Staging"."Entry No.";
        }
        field(11; "Source Batch ID"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        key(Key1; "Entry No.")
        {
            Clustered = true;
        }
        key(Key2; "Error Date")
        {
        }
        key(Key3; "Journal Template Name", "Journal Batch Name")
        {
        }
    }

    trigger OnInsert()
    begin
        "Error Date" := CurrentDateTime;
        "User ID" := UserId;
    end;
}
