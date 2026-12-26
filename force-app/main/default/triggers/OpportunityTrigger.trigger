trigger OpportunityTrigger on Opportunity (
    after insert,
    after update,
    before delete
) {
    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            OpportunityTriggerHandler.afterInsert(Trigger.new);
        } else if (Trigger.isUpdate) {
            OpportunityTriggerHandler.afterUpdate(
                Trigger.new,
                Trigger.oldMap
            );
        }
    }

    if (Trigger.isBefore && Trigger.isDelete) {
        OpportunityTriggerHandler.beforeDelete(Trigger.old);
    }
}