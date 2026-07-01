codeunit 90001 "Get Status API"
{

    var
        ApiUrl: Text;
        JsonBody: Text;
        ResponseText: Text;

    trigger OnRun()
    begin

    end;

    procedure GenerateTokenandProcess(var GenJournalBatch_L: Record "Gen. Journal Batch")
    var
        AxisBankSetup: Record "Axis Bank Setup";
        APICallingMethod: Codeunit "API Calling Method";
        AccessToken: Text;
        JsonRequestBody: JsonObject;
    begin
        if not AxisBankSetup.Get() then
            Error('Axis Bank Setup not found');

        // Get Access Token first
        if APICallingMethod.GetAccessToken(AccessToken, AxisBankSetup) then begin
            BuildGetStatusRequest(JsonRequestBody, GenJournalBatch_L);
            JsonRequestBody.WriteTo(JsonBody);
            JsonRequestBody.WriteTo(JsonBody);
        end;

        // Call API
        APICallingMethod.HttpPost(AccessToken, 'POST', AxisBankSetup.PostDataURL + Format(AxisBankSetup.EntityName::"get-status"), JsonBody);
    end;

    local procedure BuildGetStatusRequest(var JsonRequestBody: JsonObject; GenJournalBatch_L: Record "Gen. Journal Batch")
    var
        DataObj: JsonObject;
        CrnArray: JsonArray;
        generalJournalLine: Record "Gen. Journal Line";
    begin
        generalJournalLine.SetRange("Journal Batch Name", GenJournalBatch_L."Name");
        GenJournalBatch_L.SetRange("Journal Template Name", GenJournalBatch_L."Journal Template Name");
        if generalJournalLine.FindFirst() then begin
            CrnArray.Add(generalJournalLine."Batch ID");
        end;
        // -------- CRN Array --------
        // CrnArray.Add('');   // pass dynamically if needed

        // -------- Data Object --------
        DataObj.Add('channelId', 'BLACKBUCKL');
        DataObj.Add('corpCode', generalJournalLine."Corp ID");
        DataObj.Add('crn', CrnArray);

        // -------- Root --------
        JsonRequestBody.Add('Data', DataObj);
    end;


    local procedure ResetGlobalVariables()
    begin
        Clear(JsonBody);
        Clear(ApiUrl);
        Clear(ResponseText);
    end;
}