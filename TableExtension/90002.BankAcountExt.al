tableextension 90002 "Bank Acount Ext" extends "Bank Account"
{
    fields
    {
        field(90000; "Integrated"; Boolean)
        {
            DataClassification = ToBeClassified;
            Caption = 'Integrated';
        }
    }
}