// codeunit 90002 "beneficiary Registration"
// {
//     trigger OnRun()
//     begin

//     end;

//     procedure GenerateTokenandProcess(vendorRec: Record Vendor)
//     var
//         AxisBankSetup: Record "Axis Bank Setup";
//         APICallingMethod: Codeunit "API Calling Method";
//         AccessToken: Text;
//     begin
//         if not AxisBankSetup.Get() then
//             Error('Axis Bank Setup not found');

//         // Get Access Token first
//         if APICallingMethod.GetAccessToken(AccessToken, AxisBankSetup) then
//             RegisterBeneficiary(AccessToken, AxisBankSetup, vendorRec."No.");
//     end;

//     procedure RegisterBeneficiary(AccessToken: Text; AxisBankSetup1: Record "Axis Bank Setup"; VendorNo: Code[20])
//     var
//         AxisBankSetup: Record "Axis Bank Setup";
//         APICallingMethod: Codeunit "API Calling Method";
//         //AccessToken: Text;
//         JsonRequestBody: JsonObject;
//         RequestBody: Text;
//     begin
//         if not AxisBankSetup.Get() then
//             Error('Axis Bank Setup not found');

//         // Step 1: Get Access Token
//         if not APICallingMethod.GetAccessToken(AccessToken, AxisBankSetup) then
//             Error('Failed to obtain access token for Beneficiary Registration API');

//         // Step 2: Build Beneficiary Registration Request
//         BuildBeneficiaryRegistrationRequest(JsonRequestBody, VendorNo);
//         JsonRequestBody.WriteTo(RequestBody);

//         // Step 3: Call Beneficiary Registration API
//         APICallingMethod.HttpPost(AccessToken, 'POST', AxisBankSetup.PostDataURL + Format(AxisBankSetup.EntityName::BeneficiaryRegistration), RequestBody);
//     end;

//     local procedure BuildBeneficiaryRegistrationRequest(var JsonRequestBody: JsonObject; VendorNo: Code[20])
//     var
//         AxisSetup: Record "Axis Bank Setup";
//         Vendor: Record Vendor;
//         VendorBank: Record "Vendor Bank Account";
//         SubHeaderJson: JsonObject;
//         BodyJson: JsonObject;
//         BeneInsertArr: JsonArray;
//         BeneJson: JsonObject;
//     begin
//         AxisSetup.Get();
//         Vendor.Get(VendorNo);

//         VendorBank.SetRange("Vendor No.", VendorNo);
//         if not VendorBank.FindFirst() then
//             Error('No bank account found for vendor %1', VendorNo);

//         // Build SubHeader
//         SubHeaderJson.Add('requestUUID', CreateGuid());
//         SubHeaderJson.Add('serviceRequestId', 'OpenAPI');
//         SubHeaderJson.Add('serviceRequestVersion', '1.0');
//         SubHeaderJson.Add('channelId', '');

//         // Build Beneficiary Object
//         BeneJson.Add('apiVersion', '1.0');
//         BeneJson.Add('beneLEI', '');
//         BeneJson.Add('beneCode', Vendor."No.");
//         BeneJson.Add('beneName', Vendor.Name);
//         BeneJson.Add('beneAccNum', VendorBank."Bank Account No.");
//         BeneJson.Add('beneIfscCode', '');
//         BeneJson.Add('beneAcType', '');
//         BeneJson.Add('beneBankName', '');
//         BeneJson.Add('beneAddr1', Vendor.Address);
//         BeneJson.Add('beneAddr2', Vendor."Address 2");
//         BeneJson.Add('beneAddr3', '');
//         BeneJson.Add('beneCity', Vendor.City);
//         BeneJson.Add('beneState', '');
//         BeneJson.Add('benePincode', Vendor."Post Code");
//         BeneJson.Add('beneEmailAddr1', Vendor."E-Mail");
//         BeneJson.Add('beneMobileNo', Vendor."Phone No.");

//         BeneInsertArr.Add(BeneJson);

//         // Build Body
//         BodyJson.Add('channelId', '');
//         BodyJson.Add('corpCode', '');
//         BodyJson.Add('userId', '');
//         BodyJson.Add('beneinsert', BeneInsertArr);
//         BodyJson.Add('checksum', GenerateChecksum(GetBodyText(BodyJson), ''));

//         // Build Root
//         JsonRequestBody.Add('subHeader', SubHeaderJson);
//         JsonRequestBody.Add('beneficiaryRegistrationResponseBody', BodyJson);
//     end;

//     local procedure GenerateChecksum(): Text
//     // Crypto: Codeunit "Cryptography Management";
//     // HashAlgorithm: Enum "Hash Algorithm";
//     begin
//         // Placeholder for checksum generation
//         // exit(
//         //     LowerCase(
//         //         Crypto.GenerateHash(
//         //             RequestText + SecretKey,
//         //             HashAlgorithm::SHA256);
//         //     )
//         // );
//     end;

//     local procedure GetBodyText(BodyJson: JsonObject): Text
//     var
//         Txt: Text;
//     begin
//         BodyJson.WriteTo(Txt);
//         exit(Txt);
//     end;
// }