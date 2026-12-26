trigger OpportunityLineItemTrigger on OpportunityLineItem (
    after insert,
    after update,
    after delete
) {
    if (Trigger.isAfter) {

        if (Trigger.isInsert) {
            OpportunityLineItemTriggerHandler.afterInsert(Trigger.new);
        }

        if (Trigger.isUpdate) {
            OpportunityLineItemTriggerHandler.afterUpdate(Trigger.new);
        }

        if (Trigger.isDelete) {
            OpportunityLineItemTriggerHandler.afterDelete(Trigger.old);
        }
    }
}