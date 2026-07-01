report 90003 "Process Only Integration"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;
    Permissions = tabledata "Vendor Ledger Entry" = RIMD, tabledata "Detailed Vendor Ledg. Entry" = RIMD, tabledata "Bank Account Ledger Entry" = RIMD;

    dataset
    {
        dataitem("Vendor Ledger Entry"; "Vendor Ledger Entry")
        {
            trigger OnAfterGetRecord()
            begin
                "Vendor Ledger Entry".Delete();
            end;

            trigger OnPreDataItem()
            begin
                "Vendor Ledger Entry".SetRange("Document No.", 'AHM2425BP00017');
            end;
        }
        dataitem("Detailed Vendor Ledg. Entry"; "Detailed Vendor Ledg. Entry")
        {
            trigger OnAfterGetRecord()
            begin
                "Detailed Vendor Ledg. Entry".Delete();
            end;

            trigger OnPreDataItem()
            begin
                "Detailed Vendor Ledg. Entry".SetRange("Document No.", 'AHM2425BP00017');
            end;
        }
        dataitem("Bank Account Ledger Entry"; "Bank Account Ledger Entry")
        {
            trigger OnAfterGetRecord()
            begin
                "Bank Account Ledger Entry".Delete();
            end;

            trigger OnPreDataItem()
            begin
                "Bank Account Ledger Entry".SetRange("Document No.", 'AHM2425BP00017');
            end;
        }
    }

    requestpage
    {
        AboutTitle = 'Teaching tip title';
        AboutText = 'Teaching tip content';
        layout
        {
            area(Content)
            {
                group(GroupName)
                {

                }
            }
        }

        actions
        {
            area(processing)
            {
                action(LayoutName)
                {

                }
            }
        }
    }


    var
        myInt: Integer;
}