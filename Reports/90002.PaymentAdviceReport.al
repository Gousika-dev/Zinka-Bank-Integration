report 90002 "Payment Advice Report"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    RDLCLayout = 'paymentAdviceReportLayout.rdl';
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(PaymentVLE; "Vendor Ledger Entry")
        {
            //RequestFilterFields = "Document No.";
            DataItemTableView = where("Document Type" = const(Payment));

            column(CompanyName; CompanyName) { }
            column(DocumentNo; "Document No.") { }
            column(VendorNo; "Vendor No.") { }
            column(VendorName; Vendor.Name) { }
            column(Address; Vendor.Address) { }
            column(PANNo; Vendor."P.A.N. No.") { }
            column(Location; Vendor.City) { }
            column(DocumentDate; "Posting Date") { }
            column(PaymentAmount; Amount) { }
            column(AmountInWords; NumberText[1] + ' ' + NumberText[2])
            {
            }
            column(VenBankAccNo; VenBankAccNo)
            { }
            column(BeneficiaryName; BeneficiaryName)
            { }
            column(ISFCCode; ISFCCode)
            { }
            column(LocationName; RecLocation.Name)
            { }
            column(CompanyInfoName; CompanyInfo.Name)
            {

            }
            column(CompanyInfoAddress; CompanyInfo.Address)
            {

            }
            column(CompanyInfoLocation; CompanyInfo."Location Code")
            {

            }
            column(TDSAmount1; TDSAmount)
            {

            }
            column(comment; comment)
            {

            }

            dataitem(DVLE; "Detailed Vendor Ledg. Entry")
            {
                DataItemLink = "Vendor Ledger Entry No." = field("Entry No.");
                // DataItemTableView = where("Entry Type" = const(Application)); //CIT311
                DataItemTableView = where("Entry Type" = const("Initial Entry"));

                column(VendorInvoiceNo; "Document No.") { }
                column(InvoiceAmount; Amount) { }
                column(TDSAmount; GetTDSAmountFromVLE("Vendor Ledger Entry No.")) { }
                dataitem("Bank Account Ledger Entry"; "Bank Account Ledger Entry")

                {
                    DataItemLink = "Document No." = field("Document No.");
                    column(BankName; BankName)
                    { }
                    column(Trans_Type; "Trans Type")
                    {

                    }
                    column(TransVar; TransVar)
                    {

                    }
                    column(Cheque_No_; "Cheque No.")
                    {

                    }
                    column(ChequeVar; ChequeVar)
                    {

                    }

                    trigger OnAfterGetRecord()

                    begin
                        if RecBankAcc.get("Bank Account Ledger Entry"."Bank Account No.") then
                            BankName := RecBankAcc.Name;

                        if "Bank Account Ledger Entry"."Trans Type" = "Bank Account Ledger Entry"."Trans Type"::RT then
                            TransVar := PaymentVLE."UTR No.";
                        if "Bank Account Ledger Entry"."Trans Type" = "Bank Account Ledger Entry"."Trans Type"::NE then
                            TransVar := PaymentVLE."UTR No.";
                        if ("Bank Account Ledger Entry"."Cheque No." <> '') then begin
                            ChequeVar := 'Cheque';
                            TransVar := "Bank Account Ledger Entry"."Cheque No.";
                        end;

                    end;
                }
            }


            trigger OnAfterGetRecord()
            begin
                CompanyInfo.get();
                Vendor.Get(PaymentVLE."Vendor No.");
                if RecLocation.Get(PaymentVLE."Location Code") then;
                CheckReport.InitTextVariable;
                TotalAmt += PaymentVLE.Amount;

                CheckReport.FormatNoText(NumberText, Round(TotalAmt, 1, '='), PaymentVLE."Currency Code");//CIT284
                RecVendorBankAcc.Reset();
                RecVendorBankAcc.SetRange("Vendor No.", PaymentVLE."Vendor No.");
                RecVendorBankAcc.SetRange("Bank Account No.", PaymentVLE."Recipient Bank Account");
                //if RecVendorBankAcc.get(PaymentVLE."Recipient Bank Account") then begin
                if RecVendorBankAcc.FindFirst() then begin
                    VenBankAccNo := RecVendorBankAcc."Bank Account No.";
                    BeneficiaryName := RecVendorBankAcc."Beneficiary Name";
                    ISFCCode := RecVendorBankAcc."IFSC Code";
                end;

                PaymentEntry.Reset();
                PaymentEntry.SetRange("Document Type", PaymentEntry."Document Type"::Payment);
                PaymentEntry.SetRange("Document No.", PaymentVLE."Document No.");

                if PaymentEntry.FindFirst() then begin
                    DtldVendLedgEntry.Reset();
                    DtldVendLedgEntry.SetRange("Document No.", PaymentEntry."Document No.");
                    DtldVendLedgEntry.SetRange("Entry Type", DtldVendLedgEntry."Entry Type"::Application);
                    if DtldVendLedgEntry.FindSet() then begin
                        repeat
                            InvoiceEntry.Get(DtldVendLedgEntry."Vendor Ledger Entry No.");

                            if InvoiceEntry."Document Type" = InvoiceEntry."Document Type"::Invoice then begin
                                TDSEntries.Reset();
                                TDSEntries.SetRange("Document No.", InvoiceEntry."Document No.");
                                if TDSEntries.FindFirst() then
                                    TDSAmount += TDSEntries."TDS Amount";
                            end;
                        until DtldVendLedgEntry.Next() = 0;
                    end;
                    TDSEntries.Reset();
                    TDSEntries.SetRange("Document No.", InvoiceEntry."Document No.");
                    if TDSEntries.FindFirst() then
                        TDSAmount += TDSEntries."TDS Amount";

                    GenLedEntries.Reset();
                    GenLedEntries.SetRange("Document No.", PaymentVLE."Document No.");
                    if GenLedEntries.FindFirst() then begin
                        comment := GenLedEntries.Comment;
                    end;
                end;
            end;

            trigger OnPreDataItem()

            begin
                TotalAmt := 0;
                Clear(TDSAmount);
                Clear(comment);

                if DocNoFilter <> '' then
                    PaymentVLE.SetRange("Document No.", DocNoFilter);
            end;


        }

    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Filter)
                {
                    field("Document No."; DocNoFilter)
                    {
                        ApplicationArea = All;

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            VendLedgEntry: Record "Vendor Ledger Entry";
                        begin
                            if Page.RunModal(Page::"Vendor Ledger Entries", VendLedgEntry) = Action::LookupOK then begin
                                DocNoFilter := VendLedgEntry."Document No.";
                                exit(true);
                            end;
                        end;
                    }
                }
            }
        }
    }

    var
        Vendor: Record Vendor;
        RecBankAcc: Record "Bank Account";
        BankName: Text[100];
        CheckReport: Codeunit "CIT AmountinWords Check";
        NumberText: array[2] of Text[80];
        NumberText1: array[2] of Text[80];
        RecVendorBankAcc: Record "Vendor Bank Account";
        VenBankAccNo: Text[30];
        ISFCCode: Code[100];
        BeneficiaryName: Text[100];
        TotalAmt: Decimal;
        RecLocation: Record Location;
        CompanyInfo: Record "Company Information";
        TransVar: Code[50];
        ChequeVar: Code[20];
        TDSLedgerEntry: Record "TDS Entry";
        DetailedVendorLedEntry: Record "Detailed Vendor Ledg. Entry";
        PaymentEntry: Record "Vendor Ledger Entry";
        DtldVendLedgEntry: Record "Detailed Vendor Ledg. Entry";
        InvoiceEntry: Record "Vendor Ledger Entry";
        TDSAmount: Decimal;
        TDSEntries: Record "TDS Entry";
        GenLedEntries: Record "G/L Entry";
        comment: Text;
        DocNoFilter: Code[20];


    procedure GetTDSAmountFromVLE(VLEntryNo: Integer): Decimal
    var
        GLE: Record "G/L Entry";
        TDSAmount: Decimal;
        VLE: Record "Vendor Ledger Entry";
        TDSGL: Code[20];
    begin
        TDSGL := 'TDS_GL_ACCOUNT'; // get from setup

        if VLE.Get(VLEntryNo) then begin
            GLE.SetRange("Document No.", VLE."Document No.");
            GLE.SetRange("Source Type", GLE."Source Type"::Vendor);
            GLE.SetRange("Source No.", VLE."Vendor No.");
            GLE.SetRange("G/L Account No.", TDSGL);

            if GLE.FindSet() then
                repeat
                    TDSAmount += Abs(GLE.Amount);
                until GLE.Next() = 0;
        end;

        exit(TDSAmount);
    end;
}



