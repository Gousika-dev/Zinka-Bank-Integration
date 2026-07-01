page 90000 "Axis Bank Setup"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Axis Bank Setup";
    Caption = 'Bank Integration Setup';

    layout
    {
        area(Content)
        {
            group("Axis Bank Setup")
            {
                field("Username"; Rec."Username")
                {
                    ApplicationArea = All;
                }
                field("Password"; Rec."Password")
                {
                    ApplicationArea = All;
                }
                field(GetAccessTokenURL; Rec.GetAccessTokenURL)
                {
                    ApplicationArea = All;
                }
                field("PostDataURL"; Rec."PostDataURL")
                {
                    ApplicationArea = All;
                }
                field("EntityName"; Rec."EntityName")
                {
                    ApplicationArea = All;
                }
                field("Batch Id"; Rec."Batch Id")
                {
                    ApplicationArea = All;
                }
                field("Channel Id"; Rec."Channel Id")
                {
                    ApplicationArea = All;
                }
                field("Corp LEI"; Rec."Corp LEI")
                {
                    ApplicationArea = All;
                }
                field("Corp Account Number"; Rec."Corp Account Number")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetAccessToken)
            {

                trigger OnAction()
                var
                    AxisBankIntegration: Codeunit "API Calling Method";
                    AccessToken: Text;
                    //BeneficiaryRegistration: Codeunit "beneficiary Registration";
                    ven: Record Vendor;
                begin
                    if AxisBankIntegration.GetAccessToken(AccessToken, Rec) then
                        Message('Access Token Generated: %1', AccessToken)
                    else
                        Message('Failed to generate Access Token');

                    // Test Beneficiary Registration API Call
                    //  ven.Get('V0001'); // Replace with valid Vendor No.
                    // BeneficiaryRegistration.GenerateTokenandProcess(ven);
                end;
            }
        }
    }
}