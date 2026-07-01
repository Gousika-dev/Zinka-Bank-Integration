namespace BankIntegration;

permissionset 90000 BankIntegration
{
    Assignable = true;
    Permissions = tabledata "Axis Bank Setup" = RIMD,
        tabledata "Axis Error Log" = RIMD,
        tabledata "Bank Integration Staging" = RIMD,
        table "Axis Bank Setup" = X,
        table "Axis Error Log" = X,
        table "Bank Integration Staging" = X,
        report "Staging to Gen Jrnl" = X,
        codeunit "API Calling Method" = X,
        codeunit "Event Subscriber" = X,
        codeunit "Fund Transfer Process" = X,
        codeunit "Gen. Jnl.-Post cust" = X,
        codeunit "Get Status API" = X,
        codeunit GetBalanceAPI = X,
        codeunit "Manual Event Subsciber" = X,
        codeunit "Preview Posting Journal" = X,
        page "Axis Bank Setup" = X,
        page "Bank API Error Log" = X,
        page "Bank Integration Staging" = X,
        page "Bank Integration Staging API" = X,
        tabledata "Corp ID Masters" = RIMD,
        table "Corp ID Masters" = X,
        report "Payment Advice Report" = X,
        report "Process Only Integration" = X,
        xmlport ImportGenJournalLines = X,
        page "Corp ID Masters" = X;
}