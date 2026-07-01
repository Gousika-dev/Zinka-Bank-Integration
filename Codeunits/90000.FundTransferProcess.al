codeunit 90000 "Fund Transfer Process"
{
    trigger OnRun()
    begin

    end;


    procedure GenerateTokenandProcess(var GenJounalLine: Record "Gen. Journal Line")
    var
        AxisBankSetup: Record "Axis Bank Setup";
        APICallingMethod: Codeunit "API Calling Method";
        AccessToken: Text;
    begin
        if not AxisBankSetup.Get() then
            Error('Axis Bank Setup not found');

        // Get Access Token first
        if APICallingMethod.GetAccessToken(AccessToken, AxisBankSetup) then
            CallFundTransferAPI(AccessToken, AxisBankSetup, GenJounalLine);
    end;

    local procedure CallFundTransferAPI(AccessToken: Text; AxisBankSetup: Record "Axis Bank Setup"; GenJournalLine: Record "Gen. Journal Line")
    var
        JsonRequestBody: JsonObject;
        RequestBody: Text;
        APICallingMethod: Codeunit "API Calling Method";
    begin
        // Build complete request
        BuildFundTransferRequest(JsonRequestBody, GenJournalLine);
        JsonRequestBody.WriteTo(RequestBody);
        // message('Request Body: %1', RequestBody);
        //Message('Request Body: %1', RequestBody); // Debug log
        //Message()
        // Call API
        APICallingMethod.HttpPost(AccessToken, 'POST', AxisBankSetup.PostDataURL + Format(AxisBankSetup.EntityName::"fund-transfer"), RequestBody);
    end;

    procedure BuildFundTransferRequest(var JsonRequestBody: JsonObject; GenJounalLine: Record "Gen. Journal Line")
    var
        DataJson: JsonObject;
        RiskJson: JsonObject;
        PaymentDetailsArr: JsonArray;
        AxisBankSetup: Record "Axis Bank Setup";
        GenJournalLineRec: Record "Gen. Journal Line";
        EventSubscriber: Codeunit "Event Subscriber";
    begin

        // Build payment details from journal lines
        GenJournalLineRec.Reset();
        GenJournalLineRec.SetRange("Journal Batch Name", GenJounalLine."Journal Batch Name");
        GenJournalLineRec.SetRange("Journal Template Name", GenJounalLine."Journal Template Name");
        if GenJournalLineRec.FindSet() then
            repeat

                if (GenJournalLineRec."Batch ID" <> '') and (GenJournalLineRec."Approval Status" = GenJournalLineRec."Approval Status"::Released) then begin
                    EventSubscriber.InsertDataInAxisStagingTable(GenJournalLineRec);
                    BuildPaymentDetails(PaymentDetailsArr, GenJournalLineRec);
                end;

            until GenJournalLineRec.Next() = 0;

        // -------- Data Object --------
        AxisBankSetup.Get();
        DataJson.Add('channelId', AxisBankSetup."Channel Id");
        DataJson.Add('corpCode', GenJounalLine."Corp ID");//need to add dropdown
        DataJson.Add('paymentDetails', PaymentDetailsArr);

        JsonRequestBody.Add('Data', DataJson);

        // -------- Risk Object (mandatory empty) --------
        //RiskJson := JsonObject();
        JsonRequestBody.Add('Risk', RiskJson);
    end;


    local procedure BuildPaymentDetails(var PaymentDetailsArr: JsonArray; GenJounalLine: Record "Gen. Journal Line")
    var
        GenJnlLine: Record "Gen. Journal Line";
        PaymentJson: JsonObject;
        Vendor: Record Vendor;
        VendorBank: Record "Vendor Bank Account";
        Txt: Text;
        AxisBankSetup: Record "Axis Bank Setup";
    begin
        AxisBankSetup.Get();
        GenJnlLine.SetRange("Journal Batch Name", GenJounalLine."Journal Batch Name");
        GenJnlLine.SetRange("Journal Template Name", GenJounalLine."Journal Template Name");
        GenJnlLine.SetRange("Line No.", GenJounalLine."Line No.");
        if GenJnlLine.FindSet() then begin
            //  repeat
            Clear(PaymentJson);
            Vendor.Get(GenJnlLine."Account No.");
            VendorBank.SetRange("Vendor No.", Vendor."No.");
            VendorBank.FindFirst();

            // -------- Payment Header --------
            PaymentJson.Add('txnPaymode', Format(GenJnlLine."Trans Type"));
            PaymentJson.Add('custUniqRef', GenJnlLine."Batch ID");
            PaymentJson.Add('corpAccNum', AxisBankSetup."Corp Account Number");
            PaymentJson.Add('valueDate',
                Format(GenJnlLine."Posting Date", 0, '<Year4>-<Month,2>-<Day,2>'));
            Txt := Format(Abs(GenJnlLine.Amount), 0, '<Precision,2:2><Standard Format,0>');
            Txt := DelChr(Txt, '=', ',');
            PaymentJson.Add('txnAmount', Txt);
            PaymentJson.Add('beneLEI', '');

            // -------- Beneficiary --------
            PaymentJson.Add('beneName', Vendor.Name);
            PaymentJson.Add('beneCode', DelChr(Vendor."No.", '=', '-'));
            PaymentJson.Add('beneAccNum', VendorBank."Bank Account No.");
            PaymentJson.Add('beneAcType', '');

            // -------- Address --------
            PaymentJson.Add('beneAddr1', Vendor.Address);
            PaymentJson.Add('beneAddr2', Vendor."Address 2");
            PaymentJson.Add('beneAddr3', '');
            PaymentJson.Add('beneCity', Vendor.City);
            PaymentJson.Add('beneState', Vendor."State Code");
            PaymentJson.Add('benePincode', Vendor."Post Code");

            // -------- Bank --------
            PaymentJson.Add('beneIfscCode', VendorBank."SWIFT Code");
            PaymentJson.Add('beneBankName', VendorBank.Name);

            // -------- Optional --------
            PaymentJson.Add('baseCode', '');
            PaymentJson.Add('chequeNumber', '');
            PaymentJson.Add('chequeDate', '');
            PaymentJson.Add('payableLocation', '');
            PaymentJson.Add('printLocation', '');

            // -------- Contact (after address as per schema) --------
            PaymentJson.Add('beneEmailAddr1', Vendor."E-Mail");
            PaymentJson.Add('beneMobileNo', Vendor."Phone No.");

            PaymentJson.Add('productCode', '');
            PaymentJson.Add('txnType', '');

            // -------- Invoice Details --------
            AddInvoiceDetails(PaymentJson, GenJnlLine);

            // -------- Enrichment --------
            PaymentJson.Add('enrichment1', '');
            PaymentJson.Add('enrichment2', '');
            PaymentJson.Add('enrichment3', '');
            PaymentJson.Add('enrichment4', '');
            PaymentJson.Add('enrichment5', '');
            PaymentJson.Add('senderToReceiverInfo', 'BC PAYMENT');

            PaymentDetailsArr.Add(PaymentJson);

            //  until GenJnlLine.Next() = 0;
        end;
    end;


    local procedure AddInvoiceDetails(var PaymentJson: JsonObject; GenJnlLine: Record "Gen. Journal Line")
    var
        InvoiceArr: JsonArray;
        InvoiceJson: JsonObject;
        Txt: Text;
        Txt1: Text;
    begin
        Clear(InvoiceArr);
        Clear(InvoiceJson);
        Txt := Format(Abs(GenJnlLine.Amount), 0, '<Precision,2:2><Standard Format,0>');
        Txt := DelChr(Txt, '=', ',');
        InvoiceJson.Add('invoiceAmount', Txt);
        InvoiceJson.Add('invoiceNumber', GenJnlLine."Applies-to Doc. No.");
        InvoiceJson.Add('invoiceDate',
            Format(GenJnlLine."Posting Date", 0, '<Year4>-<Month,2>-<Day,2>'));
        InvoiceJson.Add('cashDiscount', '0.00');
        InvoiceJson.Add('tax', '0.00');
        InvoiceJson.Add('netAmount', '0.00');
        InvoiceJson.Add('invoiceInfo1', '');
        InvoiceJson.Add('invoiceInfo2', '');
        InvoiceJson.Add('invoiceInfo3', '');
        InvoiceJson.Add('invoiceInfo4', '');
        InvoiceJson.Add('invoiceInfo5', '');

        InvoiceArr.Add(InvoiceJson);
        PaymentJson.Add('invoiceDetails', InvoiceArr);
    end;

    local procedure GetBodyText(BodyJson: JsonObject): Text
    var
        Txt: Text;
    begin
        BodyJson.WriteTo(Txt);
        exit(Txt);
    end;
}