table 90000 "Axis Bank Setup"
{
    DataClassification = ToBeClassified;
    Caption = 'Bank Integration Setup';

    fields
    {
        field(1; "Primary Key"; Integer)
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
            AllowInCustomizations = Never;
        }
        field(2; GetAccessTokenURL; Text[1024])
        {
            Caption = 'GetAccessTokenURL';
            DataClassification = CustomerContent;
        }
        field(3; "PostDataURL"; Text[1024])
        {
            Caption = 'PostDataURL';
            DataClassification = ToBeClassified;
        }
        field(4; "Username"; Text[1024])
        {
            Caption = 'Username';
            DataClassification = CustomerContent;
        }
        field(5; "Password"; Text[1024])
        {
            Caption = 'Password';
            DataClassification = CustomerContent;
            ExtendedDatatype = Masked;
        }
        field(6; "EntityName"; Enum "API Entity Name")
        {
            Caption = 'EntityName';
            DataClassification = ToBeClassified;
        }
        field(7; "Batch Id"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "No. Series";
        }
        field(8; "Channel Id"; Code[30])
        {
            DataClassification = ToBeClassified;
            Caption = 'Channel Id';
        }
        field(9; "Corp LEI"; Code[30])
        {
            DataClassification = ToBeClassified;
            Caption = 'Corp LEI';
        }
        field(10; "Corp Account Number"; Code[30])
        {
            DataClassification = ToBeClassified;
            Caption = 'Corp Account Number';
        }

    }

    keys
    {
        key(Key1; "Primary Key")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    trigger OnInsert()
    begin

    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}