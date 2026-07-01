page 90003 "Bank Integration Staging"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Bank Integration Staging";

    layout
    {
        area(Content)
        {
            repeater(general)
            {
                field("Journal Template Name"; Rec."Journal Template Name")
                {
                    ApplicationArea = All;
                }
                field("Journal Batch Name"; Rec."Journal Batch Name")
                {
                    ApplicationArea = All;
                }
                field("Batch No"; Rec."Batch No")
                {
                    caption = 'Line Unique ID';
                    ApplicationArea = All;
                }
                field("UTR No"; Rec."UTR No")
                {

                    ApplicationArea = All;
                }
                field("Transaction Status"; Rec."Transaction Status")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        myInt: Integer;
}