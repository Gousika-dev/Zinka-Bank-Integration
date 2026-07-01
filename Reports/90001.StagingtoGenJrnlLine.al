report 90001 "Staging to Gen Jrnl"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem("Bank Integration Staging"; "Bank Integration Staging")
        {
            trigger OnAfterGetRecord()
            begin
                GeneraljournalLine.Reset();
                GeneraljournalLine.SetRange("Journal Template Name", "Bank Integration Staging"."Journal Template Name");
                GeneraljournalLine.SetRange("Journal Batch Name", "Bank Integration Staging"."Journal Batch Name");
                GeneraljournalLine.SetRange("Batch ID", "Bank Integration Staging".CRN);
                if GeneraljournalLine.FindFirst() then begin
                    // if "Bank Integration Staging"."UTR No" <> '' then begin
                    GeneraljournalLine."UTR No" := "Bank Integration Staging"."UTR No";
                    GeneraljournalLine."Transaction Status" := "Bank Integration Staging"."Transaction Status";
                    GeneraljournalLine.Modify();
                    //  end;
                end;
            end;
        }
    }



    var
        GeneraljournalLine: Record "Gen. Journal Line";
}