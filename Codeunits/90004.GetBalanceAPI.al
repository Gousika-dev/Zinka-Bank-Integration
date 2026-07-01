codeunit 90004 "GetBalanceAPI"
{
    trigger OnRun()
    begin

    end;

    procedure GenerateTokenandProcess(var GenJournalBatch_L: Record "Gen. Journal Batch")
    var
        AxisBankSetup: Record "Axis Bank Setup";
        APICallingMethod: Codeunit "API Calling Method";
        AccessToken: Text;
        JsonRequestBody: JsonObject;
        jsonBody: Text;
    begin
        if not AxisBankSetup.Get() then
            Error('Axis Bank Setup not found');

        // Get Access Token first
        if APICallingMethod.GetAccessToken(AccessToken, AxisBankSetup) then begin
            BuildGetBalanceRequest(AccessToken, AxisBankSetup, GenJournalBatch_L);
            JsonRequestBody.WriteTo(JsonBody);
        end;

        // Call API
        APICallingMethod.HttpPost(AccessToken, 'POST', AxisBankSetup.PostDataURL + Format(AxisBankSetup.EntityName::GetBalance), JsonBody);
    end;

    local procedure BuildGetBalanceRequest(accessToken: Text; AxisBankSetup: Record "Axis Bank Setup"; var GenJournalBatch_L: Record "Gen. Journal Batch")
    var
        SubHeaderJson: JsonObject;
        BodyJson: JsonObject;
        jsonRequestBody: JsonObject;
    begin
        // Build SubHeader
        SubHeaderJson.Add('requestUUID', CreateGuid());
        SubHeaderJson.Add('serviceRequestId', 'OpenAPI');
        SubHeaderJson.Add('serviceRequestVersion', '1.0');
        SubHeaderJson.Add('channelId', '');

        // Build Body
        BodyJson.Add('channelId', '');
        BodyJson.Add('corpCode', '');
        BodyJson.Add('corpAccNum', '');
        //BodyJson.Add('checksum', GenerateChecksum(GetBodyText(BodyJson), ''));

        // Build Root
        jsonRequestBody.Add('subHeader', SubHeaderJson);
        jsonRequestBody.Add('getAccountBalanceRequestBody', BodyJson);
    end;

    local procedure GenerateChecksum(): Text
    // Crypto: Codeunit "Cryptography Management";
    // HashAlgorithm: Enum "Hash Algorithm";
    begin
        // Placeholder for checksum generation
        // exit(
        //     LowerCase(
        //         Crypto.GenerateHash(
        //             RequestText + SecretKey,
        //             HashAlgorithm::SHA256);
        //     )
        // );
    end;

    local procedure GetBodyText(BodyJson: JsonObject): Text
    var
        Txt: Text;
    begin
        BodyJson.WriteTo(Txt);
        exit(Txt);
    end;
}
