codeunit 90007 "Manual Event Subsciber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Preview Posting Journal", OnBeforeShowAllEntries, '', false, false)]
    local procedure OnBeforeShowAllEntries(var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Preview", OnBeforeRunPreview, '', false, false)]
    local procedure OnBeforeRunPreview(Subscriber: Variant; RecVar: Variant)
    var
        previewPostingGeneralJournal: Codeunit "Preview Posting Journal";
    begin
        previewPostingGeneralJournal.PreviewStart(Subscriber, RecVar);
    end;
}