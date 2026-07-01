tableextension 90008 "BankAcc. ReconciliationLineExt" extends "Bank Acc. Reconciliation Line"
{
    fields
    {
        field(90008; "UTR No."; Text[50])
        {
            DataClassification = ToBeClassified;
            Caption = 'UTR No.';
        }
        field(90009; "Trans Type"; Enum "Transaction Type Custom")
        {
            DataClassification = ToBeClassified;
        }
    }

    var
        myInt: Integer;
}