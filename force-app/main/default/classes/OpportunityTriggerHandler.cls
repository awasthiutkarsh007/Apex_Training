
public class OpportunityTriggerHandler {

    public static void afterInsert(List<Opportunity> newOpportunities) {

        List<Sales_Order__c> salesOrders =
            new List<Sales_Order__c>();

        for (Opportunity opp : newOpportunities) {

            Sales_Order__c so = new Sales_Order__c();

            so.Name = 'SO-' + opp.Name;
            so.Opportunity__c = opp.Id;
            so.Amount__c = opp.Amount;
            so.Stage__c = opp.StageName;
            so.Closed_Date__c = opp.CloseDate;

            salesOrders.add(so);
        }

        if (!salesOrders.isEmpty()) {
            insert salesOrders;
        }
    }

    public static void afterUpdate(
        List<Opportunity> newOpportunities,
        Map<Id, Opportunity> oldMap
    ) {

        Set<Id> opportunityIds = new Set<Id>();

        for (Opportunity opp : newOpportunities) {
            opportunityIds.add(opp.Id);
        }

        List<Sales_Order__c> salesOrders = [
            SELECT Id, Opportunity__c, Amount__c,
                   Stage__c, Closed_Date__c
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ];

        Map<Id, Sales_Order__c> salesOrderMap =
            new Map<Id, Sales_Order__c>();

        for (Sales_Order__c so : salesOrders) {
            salesOrderMap.put(so.Opportunity__c, so);
        }

        List<Sales_Order__c> salesOrdersToUpdate =
            new List<Sales_Order__c>();

        for (Opportunity opp : newOpportunities) {

            if (salesOrderMap.containsKey(opp.Id)) {

                Sales_Order__c so = salesOrderMap.get(opp.Id);

                so.Amount__c = opp.Amount;
                so.Stage__c = opp.StageName;
                so.Closed_Date__c = opp.CloseDate;

                salesOrdersToUpdate.add(so);
            }
        }

        if (!salesOrdersToUpdate.isEmpty()) {
            update salesOrdersToUpdate;
        }
    }

    public static void beforeDelete(
        List<Opportunity> oldOpportunities
    ) {

        Set<Id> opportunityIds = new Set<Id>();

        for (Opportunity opp : oldOpportunities) {
            opportunityIds.add(opp.Id);
        }

        List<Sales_Order__c> salesOrders = [
            SELECT Id
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ];

        Set<Id> salesOrderIds = new Set<Id>();

        for (Sales_Order__c so : salesOrders) {
            salesOrderIds.add(so.Id);
        }

        List<Sales_Order_Line__c> salesOrderLines = [
            SELECT Id
            FROM Sales_Order_Line__c
            WHERE Sales_Order__c IN :salesOrderIds
        ];

        if (!salesOrderLines.isEmpty()) {
            delete salesOrderLines;
        }

        if (!salesOrders.isEmpty()) {
            delete salesOrders;
        }
    }
}
