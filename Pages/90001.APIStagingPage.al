page 90001 "Bank Integration Staging API"
{
    PageType = API;
    Caption = 'Bank Integration Staging API';

    APIPublisher = 'bankintegration';
    APIGroup = 'integration';
    APIVersion = 'v1.0';

    EntityName = 'UpdateBankIntegrationStatus';
    EntitySetName = 'UpdateBankIntegrationStatuses';

    SourceTable = "Bank Integration Staging";
    DelayedInsert = true;
    ODataKeyFields = SystemId;
    ModifyAllowed = true;

    ApplicationArea = All;

    Permissions = TableData "Bank Integration Staging" = rimd;
    layout
    {
        area(content)
        {
            repeater(Group)
            {
                // ===== SubHeader =====
                field(transactionId; Rec."Transaction Id") { }
                field(chequeNo; Rec."Cheque No") { }
                field(statusDescription; Rec."Status Description") { }
                field(batchNo; Rec."Batch No") { }
                field(utrNo; Rec."UTR No") { }
                field(transactionStatus; Rec."Transaction Status") { }
                field(processingDate; Rec."Processing Date") { }
                field(corpCode; Rec."Corp Code") { }
                field(crn; Rec."CRN") { }
                field(responseCode; Rec."Response Code") { }
                field(paymentMode; Rec."Payment Mode") { }
                field(vendorCode; Rec."Vendor Code") { }
                field(amount; Rec."Amount") { }
                field(corporateAccountNumber; Rec."Corporate Account Number") { }
                field(debitCreditIndicator; Rec."Debit Credit Indicator") { }
                field(beneficiaryAccountNumber; Rec."Beneficiary Account Number") { }
                field(extra1; Rec."Extra 1") { }
                field(extra2; Rec."Extra 2") { }
                field(extra3; Rec."Extra 3") { }
                field(extra4; Rec."Extra 4") { }
                field(extra5; Rec."Extra 5") { }
                field(checksum; Rec."Checksum") { }
                field(message; Rec."Message") { }
                field(status; Rec."Status") { }
                field(insertedOn; Rec."inserted On") { }
                field(insertedBy; Rec."inserted By") { }
                field(systemId; Rec."SystemId")
                {
                    Caption = 'SystemId';
                }
            }
        }
    }
}
