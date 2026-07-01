page 90002 "Bank API Error Log"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Axis Error Log";


    layout
    {
        area(Content)
        {
            repeater(general)
            {
                field("Error Message"; Rec."Error Message")
                {
                    ApplicationArea = All;
                }
                field("Error Details"; Rec."Error Details")
                {
                    ApplicationArea = All;
                }
                field("Journal Template Name"; Rec."Journal Template Name")
                {
                    ApplicationArea = All;
                }
                field("Journal Batch Name"; Rec."Journal Batch Name")
                {
                    ApplicationArea = All;
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                }
                field("Error Type"; Rec."Error Type")
                {
                    ApplicationArea = All;
                }
                field("Error Date"; Rec."Error Date")
                {
                    ApplicationArea = All;
                }
                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                }
                field("Staging Entry No."; Rec."Staging Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Source Batch ID"; Rec."Source Batch ID")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        myInt: Integer;
}