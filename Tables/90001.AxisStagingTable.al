table 90001 "Bank Integration Staging"
{
    Caption = 'Axis Get Status Staging';
    DataClassification = ToBeClassified;

    fields
    {
        field(90000; "Transaction Id"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90001; "Cheque No"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(90002; "Status Description"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(90003; "Batch No"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(90004; "UTR No"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90005; "Transaction Status"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90006; "Processing Date"; DateTime)
        {
            DataClassification = ToBeClassified;
        }
        field(90007; "Corp Code"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90008; "CRN"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90009; "Response Code"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(90010; "Payment Mode"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(90011; "Vendor Code"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90012; "Amount"; Decimal)
        {
            DecimalPlaces = 2 : 2;
            DataClassification = ToBeClassified;
        }
        field(90013; "Corporate Account Number"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90014; "Debit Credit Indicator"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(90015; "Beneficiary Account Number"; Code[30])
        {
            DataClassification = ToBeClassified;
        }
        field(90016; "Extra 1"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(90017; "Extra 2"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(90018; "Extra 3"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(90019; "Extra 4"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(90020; "Extra 5"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(90021; "Checksum"; Code[100])
        {
            DataClassification = ToBeClassified;
        }
        field(90022; "Message"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(90023; "Status"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(90024; "inserted On"; DateTime)
        {
            DataClassification = ToBeClassified;
        }
        field(90025; "inserted By"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
        field(90026; "Journal Template Name"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(90027; "Journal Batch Name"; Code[10])
        {
            DataClassification = ToBeClassified;
        }
        field(90028; "Entry No."; Integer)
        {
            DataClassification = ToBeClassified;
            AutoIncrement = true;
        }

    }

    keys
    {
        key(PK; "Batch No")
        {
            Clustered = true;
        }

    }

    trigger OnInsert()
    begin
        "Inserted On" := CurrentDateTime;
        "Inserted By" := UserId;
    end;
}
