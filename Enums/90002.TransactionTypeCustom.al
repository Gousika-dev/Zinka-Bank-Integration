enum 90002 "Transaction Type Custom"
{
    Extensible = true;

    value(0; " ")
    {
    }
    value(1; "RT")
    {
        // caption = 'RTGS';

    }
    value(2; "NE")
    {
        //caption = 'NEFT';
    }
    value(3; "PA")
    {
        // caption = 'IMPS';
    }
    value(4; "FT")
    {
        //caption = 'Fund Transfer (Axis to Axis)';
    }
    value(5; "UP")
    {
        //caption = 'UPI';

    }
}