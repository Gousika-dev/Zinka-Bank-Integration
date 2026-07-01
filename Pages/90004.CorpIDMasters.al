page 90004 "Corp ID Masters"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Corp ID Masters";
    InsertAllowed = true;
    ModifyAllowed = true;

    layout
    {
        area(Content)
        {
            repeater(general)
            {
                field("Bank Account No."; Rec."Bank Account No.")
                {
                }
                field("Corp ID"; Rec."Corp ID")
                {

                }
            }
        }
    }

    var
        myInt: Integer;
}