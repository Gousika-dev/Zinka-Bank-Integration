codeunit 90003 "API Calling Method"
{
    trigger OnRun()
    begin

    end;

    var
        OAuthTokenEndPoint: Text[1024];



    procedure GetAccessToken(VAR AccessToken: text; AxisBankSetup: record "Axis Bank Setup"): Boolean
    var
        OAuthHttpClient: HttpClient;
        OAuthResponseMsg: HttpResponseMessage;
        OAuthHttpContent: HttpContent;
        OAuthHttpHeader: HttpHeaders;
        OAuthJsonObj: JsonObject;
        OAuthJsonToken: JsonToken;
        OAuthToken: text;
        OAuthBaseTxt: Text[1024];


    begin
        if AxisBankSetup.Get() then;

        OAuthTokenEndPoint := AxisBankSetup.GetAccessTokenURL;
        OAuthJsonObj.Add('username', AxisBankSetup.Username);
        OAuthJsonObj.Add('password', AxisBankSetup.Password);

        OAuthJsonObj.WriteTo(OAuthBaseTxt);

        // -------------------------------
        // HTTP Content
        // -------------------------------
        OAuthHttpContent.Clear();
        OAuthHttpContent.WriteFrom(OAuthBaseTxt);

        // -------------------------------
        // Headers
        // -------------------------------
        OAuthHttpHeader.Clear();
        OAuthHttpContent.GetHeaders(OAuthHttpHeader);
        OAuthHttpHeader.Remove('Content-Type');
        OAuthHttpHeader.Add('Content-Type', 'application/json');
        OAuthhttpclient.UseServerCertificateValidation(false); //cit193 150626 COMMENTED
        // -------------------------------
        // POST Call
        // -------------------------------
        if OAuthHttpClient.Post(OAuthTokenEndPoint, OAuthHttpContent, OAuthResponseMsg) then begin
            if OAuthResponseMsg.IsSuccessStatusCode then begin
                OAuthResponseMsg.Content().ReadAs(OAuthToken);

                OAuthJsonObj.ReadFrom(OAuthToken);
                OAuthJsonObj.Get('access_token', OAuthJsonToken);
                OAuthJsonToken.WriteTo(AccessToken);

                // Remove quotes
                AccessToken := DelChr(AccessToken, '=', '"');
                exit(true);
            end else begin
                OAuthResponseMsg.Content().ReadAs(OAuthToken);
                LogAPIError('', 0, 'OAuth2 Error', OAuthToken, '');
                Message(OAuthToken);
                exit(false);
            end;
        end
        else begin
            LogAPIError('', 0, 'OAuth2 Error', 'OAuth2 Token Request failed', '');
            Message('OAuth2 Token Request failed');
            exit(false);
        end;
    end;


    procedure APICallingFunction(APIMethod: Text; APIUrl: Text; JsonReq: Text; var Response: Text; var JsonArry: JsonArray): Boolean
    var
        ContentHeader: HttpContent;
        Client: HttpClient;
        HttpHeader, HTTPContentHeader : HttpHeaders;
        HttpRequest: HttpRequestMessage;
        HttpResponse: HttpResponseMessage;
        AxisBankIntegrationSetup: record "Axis Bank Setup";
        JToken: JsonToken;
        Jobject: JsonObject;
    begin
        Client.Clear();
        ContentHeader.Clear();

        HttpHeader := Client.DefaultRequestHeaders();
        HttpHeader.Add('username', AxisBankIntegrationSetup.Username);
        HttpHeader.Add('password', AxisBankIntegrationSetup.Password);

        // Prepare request content
        ContentHeader.WriteFrom(JsonReq);
        ContentHeader.GetHeaders(HTTPContentHeader);
        HTTPContentHeader.Remove('Content-Type');
        HTTPContentHeader.Add('Content-Type', 'application/json');

        // Set up HTTP request
        HttpRequest.SetRequestUri(APIUrl);
        HttpRequest.Method(APIMethod);
        HttpRequest.GetHeaders(HttpHeader);
        HttpRequest.Content(ContentHeader);

        // Send request and process response
        if Client.Send(HttpRequest, HttpResponse) then
            if HttpResponse.Content().ReadAs(Response) and HttpResponse.IsSuccessStatusCode then begin
                Jobject.ReadFrom(Response);
                if Jobject.Get('result', JToken) and JToken.IsArray() then
                    JsonArry := JToken.AsArray();
            end;

        exit(HttpResponse.IsSuccessStatusCode);
    end;




    procedure HttpPost(AccessToken: Text; APIMethod: Text; Url: Text; var JRequestBody: Text) myBoolean: Boolean;
    var
        Client: HttpClient;
        Headers: HttpHeaders;
        ContentHeader: HttpHeaders;
        RequestMessage: HttpRequestMessage;
        ResponseMessage: HttpResponseMessage;
        RequestContent: HttpContent;
        ResponseText: Text;
        // AxisStagingTable: Record "Axis Staging";
        ErrorMsg: Text;
        AxisStagingTable: Record "Bank Integration Staging";
    begin
        begin
            client.UseServerCertificateValidation(false); //cit193 150626 COMMENTED
            Headers := Client.DefaultRequestHeaders();
            Headers.Add('Authorization', StrSubstNo('Bearer %1', AccessToken));

            RequestContent.WriteFrom(JRequestBody);
            RequestContent.GetHeaders(contentHeader);
            ContentHeader.Remove('Content-Type');
            ContentHeader.Add('Content-Type', 'application/json');

            RequestMessage.SetRequestUri(Url);
            RequestMessage.Method := APIMethod;
            RequestMessage.Content := RequestContent;

            if Client.Send(RequestMessage, ResponseMessage) then begin
                if ResponseMessage.IsSuccessStatusCode then begin
                    if ResponseMessage.Content.ReadAs(ResponseText) then begin
                        // ReadAPIResponseAndInsert(ResponseText);
                        // Message('API Response: %1', ResponseText); // Debug log
                        Message('Fund transfer successful');
                    end;

                end else begin
                    ErrorMsg := StrSubstNo('API Error: Status %1 - %2', ResponseMessage.HttpStatusCode, ResponseMessage.content().ReadAs(ResponseText));
                    LogAPIError('', 0, 'API Error', ErrorMsg, '');
                    Message(format(ErrorMsg));
                end;
            end
            else begin
                ErrorMsg := 'HTTP request failed - Connection timeout or network error after 30 seconds';

                LogAPIError('', 0, 'HTTP Error', ErrorMsg, '');
                Message(format(ErrorMsg));
            end;
        end;
    end;

    procedure LogAPIError(SourceBatchID: Code[50]; SourceLineNo: Integer; ErrorType: Code[50]; ErrorMessage: Text; ResponseCode: Text)
    var
        ErrorLog: Record "Axis Error Log";
        errorlog1: Record "Axis Error Log";
    begin
        ErrorLog.Init();
        if errorlog1.FindLast() then
            ErrorLog."Entry No." := errorlog1."Entry No." + 1
        else
            ErrorLog."Entry No." := 1;

        ErrorLog."Document No." := SourceBatchID;
        ErrorLog."Error Type" := ErrorLog."Error Type";
        ErrorLog."Error Message" := ErrorMessage;
        ErrorLog."Journal Template Name" := '';
        ErrorLog."Journal Batch Name" := '';
        ErrorLog."Error Date" := CurrentDateTime;
        ErrorLog."User ID" := UserId;
        ErrorLog."Source Batch ID" := SourceBatchID;
        ErrorLog.Insert(true);

    end;


    // local procedure ReadAPIResponseAndInsert(ResponseText: Text)
    // var
    //     RootObj: JsonObject;
    //     DataObj: JsonObject;
    //     Token: JsonToken;
    //     MessageTxt: Text;
    //     StatusTxt: Text;
    //     Staging: Record "Bank Integration Staging";
    // begin
    //     // Read full JSON
    //     RootObj.ReadFrom(ResponseText);

    //     // Get "data" object
    //     if RootObj.Get('data', Token) then begin
    //         DataObj := Token.AsObject();

    //         // Get message
    //         if DataObj.Get('message', Token) then
    //             MessageTxt := Token.AsValue().AsText();

    //         // Get status
    //         if DataObj.Get('status', Token) then
    //             StatusTxt := Token.AsValue().AsText();
    //     end;

    //     // Insert into staging
    //     Staging.Init();
    //     Staging."Message" := MessageTxt;
    //     Staging."Status" := StatusTxt;
    //     Staging.Insert();
    // end;


}