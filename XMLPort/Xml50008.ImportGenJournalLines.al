xmlport 90000 "ImportGenJournalLines"
{
    Direction = Both;
    Format = VariableText;
    FieldSeparator = ',';
    TextEncoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(GenJnlLine; "Gen. Journal Line")
            {
                AutoSave = false;

                fieldelement(PostingDate; GenJnlLine."Posting Date")
                {
                    FieldValidate = Yes;
                }
                fieldelement(Documenttype; GenJnlLine."Document Type") { }
                fieldelement(AccountType; GenJnlLine."Account Type") { }
                fieldelement(AccountNo; GenJnlLine."Account No.")
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        GenJnlLine.AssignBatchID();
                    end;
                }
                fieldelement(Amount; GenJnlLine.Amount) { }
                fieldelement(CurrencyCode; GenJnlLine."Currency Code") { }
                fieldelement(BalaccountType; GenJnlLine."Bal. Account Type") { }
                fieldelement(BalaccountNo; GenJnlLine."Bal. Account No.")
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        GenJnlLine.AssignBatchID();
                    end;
                }
                fieldelement(TransactionType; GenJnlLine."Trans Type")
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        GenJnlLine.AssignBatchID();
                    end;
                }
                fieldelement(ApplyToDocType; GenJnlLine."Applies-to Doc. Type") { }
                fieldelement(ApplyToDocNo; GenJnlLine."Applies-to Doc. No.")
                {
                    FieldValidate = Yes;
                    trigger OnAfterAssignField()
                    begin
                        GenJnlLine.SetJournalLineFieldsFromApplication();
                        if GenJnlLine."Applies-to Doc. Type" = GenJnlLine."Applies-to Doc. Type"::Invoice then
                            GenJnlLine.UpdateAppliesToInvoiceID();
                    end;
                }
                fieldelement(CropID; GenJnlLine."Corp ID") { }
                fieldelement(Branch; GenJnlLine."Shortcut Dimension 1 Code") { }
                fieldelement(VerticalCode; GenJnlLine."Shortcut Dimension 2 Code") { }
                textelement(ShortcutDim3)
                {
                    MinOccurs = Zero;
                }
                textelement(ShortcutDim4)
                {
                    MinOccurs = Zero;
                }
                textelement(ShortcutDim5)
                {
                    MinOccurs = Zero;
                }
                textelement(ShortcutDim6)
                {
                    MinOccurs = Zero;
                }
                textelement(ShortcutDim7)
                {
                    MinOccurs = Zero;
                }




                trigger OnBeforeInsertRecord()
                begin


                    GenJnlLine."Journal Template Name" := TemplateName_g;
                    GenJnlLine."Journal Batch Name" := BatchName_g;

                    GenJnlLine."Line No." := GetNextLineNo();

                    DocumentNo := SetupDocumentNo();
                    GenJnlLine."Dimension Set ID" := UpdateShortcutDimensions(GenJnlLine."Dimension Set ID");


                    // GenJnlLine.Validate("Posting Date");
                    // GenJnlLine.Validate("Account Type");
                    // GenJnlLine.Validate("Account No.");
                    // GenJnlLine.Validate(Amount);
                end;

                trigger OnAfterInsertRecord()
                begin
                    GenJnlLine.Insert(true);
                    //  GenJnlLine.Validate("Applies-to ID", GenJnlLine."Document No.");
                    //GenJnlLine.Modify();
                end;
            }
        }
    }

    var
        NewDimSetID: Integer;
        TemplateName_g: Code[20];
        BatchName_g: Code[20];
        DocumentNo: Code[20];
        NoSeries: codeunit "No. Series";
        ShortcutDim3code: Code[20];
        ShortcutDim4code: Code[20];
        ShortcutDim5code: Code[20];
        ShortcutDim6code: Code[20];
        ShortcutDim7code: Code[20];
        DimMgt: Codeunit DimensionManagement;

    procedure SetTemplateBatch(TemplateName: Code[20]; BatchName: Code[20])
    begin
        TemplateName_g := TemplateName;
        BatchName_g := BatchName;
    end;

    local procedure GetNextLineNo(): Integer
    var
        GenJnlLine2: Record "Gen. Journal Line";
    begin
        GenJnlLine2.SetRange("Journal Template Name", TemplateName_g);
        GenJnlLine2.SetRange("Journal Batch Name", BatchName_g);
        if GenJnlLine2.FindLast() then begin
            DocumentNo := GenJnlLine2."Document No.";
            exit(GenJnlLine2."Line No." + 10000);
        end
        else
            exit(10000);
    end;

    local procedure UpdateShortcutDimensions(OldDimSetID: Integer): Integer
    var
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        GLSetup: Record "General Ledger Setup";
    begin
        GLSetup.Get();

        // Load existing dimensions
        DimMgt.GetDimensionSet(TempDimSetEntry, OldDimSetID);

        // Insert / Update each shortcut dimension
        if ShortcutDim3 <> '' then
            AddOrUpdateDim(TempDimSetEntry, GLSetup."Shortcut Dimension 3 Code", ShortcutDim3);
        if ShortcutDim4 <> '' then
            AddOrUpdateDim(TempDimSetEntry, GLSetup."Shortcut Dimension 4 Code", ShortcutDim4);
        if ShortcutDim5 <> '' then
            AddOrUpdateDim(TempDimSetEntry, GLSetup."Shortcut Dimension 5 Code", ShortcutDim5);
        if ShortcutDim6 <> '' then
            AddOrUpdateDim(TempDimSetEntry, GLSetup."Shortcut Dimension 6 Code", ShortcutDim6);
        if ShortcutDim7 <> '' then
            AddOrUpdateDim(TempDimSetEntry, GLSetup."Shortcut Dimension 7 Code", ShortcutDim7);

        exit(DimMgt.GetDimensionSetID(TempDimSetEntry));
    end;

    local procedure AddOrUpdateDim(var TempDimSetEntry: Record "Dimension Set Entry" temporary; DimCode: Code[20]; DimValue: Code[20])
    var
        DimValueRec: Record "Dimension Value";
    begin
        if (DimCode = '') or (DimValue = '') then
            exit;


        if not DimValueRec.Get(DimCode, DimValue) then
            Error('Dimension Value %1 does not exist for Dimension %2', DimValue, DimCode);

        TempDimSetEntry.SetRange("Dimension Code", DimCode);
        if TempDimSetEntry.FindFirst() then
            TempDimSetEntry.Delete();

        TempDimSetEntry.Init();
        TempDimSetEntry."Dimension Code" := DimCode;
        TempDimSetEntry."Dimension Value Code" := DimValue;
        TempDimSetEntry."Dimension Value ID" := DimValueRec."Dimension Value ID";
        TempDimSetEntry.Insert();
    end;

    local procedure SetupDocumentNo(): Code[20];
    var
        GenJnlBatch: Record "Gen. Journal Batch";
        NoSeriesMgt: Codeunit "No. Series";
    begin
        GenJnlBatch.Get(TemplateName_g, BatchName_g);

        if GenJnlBatch."No. Series" <> '' then
            GenJnlLine."Document No." :=
                NoSeriesMgt.GetNextNo(
                    GenJnlBatch."No. Series",
                    WorkDate(),
                    true);
    end;


}