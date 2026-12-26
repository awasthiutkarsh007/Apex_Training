public class OpportunityLineItemTriggerHandler {

    // 1. Create Sales Order Lines when Opportunity Line Items are inserted
    public static void afterInsert(
        List<OpportunityLineItem> newLineItems
    ) {

        Set<Id> lineItemIds = new Set<Id>();
        Set<Id> opportunityIds = new Set<Id>();

        for (OpportunityLineItem oli : newLineItems) {
            lineItemIds.add(oli.Id);
            opportunityIds.add(oli.OpportunityId);
        }

        // Find existing Sales Order Lines to prevent duplicates
        Map<String, Sales_Order_Line__c> existingLines =
            new Map<String, Sales_Order_Line__c>();

        for (Sales_Order_Line__c sol : [
            SELECT Id, Opportunity_Line_Item_Id__c
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c IN :lineItemIds
        ]) {
            existingLines.put(
                sol.Opportunity_Line_Item_Id__c,
                sol
            );
        }

        // Find corresponding Sales Orders
        Map<Id, Sales_Order__c> orderMap =
            new Map<Id, Sales_Order__c>();

        for (Sales_Order__c so : [
            SELECT Id, Opportunity__c
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ]) {
            orderMap.put(so.Opportunity__c, so);
        }

        List<Sales_Order_Line__c> linesToInsert =
            new List<Sales_Order_Line__c>();

        for (OpportunityLineItem oli : newLineItems) {

            String sourceId = String.valueOf(oli.Id);

            if (
                !existingLines.containsKey(sourceId) &&
                orderMap.containsKey(oli.OpportunityId)
            ) {

                Sales_Order__c so = orderMap.get(oli.OpportunityId);

                Sales_Order_Line__c sol =
                    new Sales_Order_Line__c();

                sol.Name = 'SOL-' + sourceId;
                sol.Opportunity_Line_Item_Id__c = sourceId;
                sol.Sales_Order__c = so.Id;
                sol.Quantity__c = oli.Quantity;
                sol.Unit_Price__c = oli.UnitPrice;
                sol.Total_Price__c = oli.TotalPrice;

                linesToInsert.add(sol);
            }
        }

        if (!linesToInsert.isEmpty()) {
            insert linesToInsert;
        }
    }


    // 2. Update Sales Order Lines when Opportunity Line Items are updated
    public static void afterUpdate(
        List<OpportunityLineItem> updatedLineItems
    ) {

        Set<Id> lineItemIds = new Set<Id>();
        Set<Id> opportunityIds = new Set<Id>();

        for (OpportunityLineItem oli : updatedLineItems) {
            lineItemIds.add(oli.Id);
            opportunityIds.add(oli.OpportunityId);
        }

        Map<String, Sales_Order_Line__c> existingLines =
            new Map<String, Sales_Order_Line__c>();

        for (Sales_Order_Line__c sol : [
            SELECT Id, Opportunity_Line_Item_Id__c,
                   Sales_Order__c
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c IN :lineItemIds
        ]) {
            existingLines.put(
                sol.Opportunity_Line_Item_Id__c,
                sol
            );
        }

        Map<Id, Sales_Order__c> orderMap =
            new Map<Id, Sales_Order__c>();

        for (Sales_Order__c so : [
            SELECT Id, Opportunity__c
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ]) {
            orderMap.put(so.Opportunity__c, so);
        }

        List<Sales_Order_Line__c> linesToUpdate =
            new List<Sales_Order_Line__c>();

        List<Sales_Order_Line__c> linesToInsert =
            new List<Sales_Order_Line__c>();

        for (OpportunityLineItem oli : updatedLineItems) {

            String sourceId = String.valueOf(oli.Id);

            if (!orderMap.containsKey(oli.OpportunityId)) {
                continue;
            }

            Sales_Order__c so = orderMap.get(oli.OpportunityId);

            if (existingLines.containsKey(sourceId)) {

                Sales_Order_Line__c sol =
                    existingLines.get(sourceId);

                sol.Sales_Order__c = so.Id;
                sol.Quantity__c = oli.Quantity;
                sol.Unit_Price__c = oli.UnitPrice;
                sol.Total_Price__c = oli.TotalPrice;

                linesToUpdate.add(sol);

            } else {

                // Re-create a missing corresponding line
                Sales_Order_Line__c sol =
                    new Sales_Order_Line__c();

                sol.Name = 'SOL-' + sourceId;
                sol.Opportunity_Line_Item_Id__c = sourceId;
                sol.Sales_Order__c = so.Id;
                sol.Quantity__c = oli.Quantity;
                sol.Unit_Price__c = oli.UnitPrice;
                sol.Total_Price__c = oli.TotalPrice;

                linesToInsert.add(sol);
            }
        }

        if (!linesToUpdate.isEmpty()) {
            update linesToUpdate;
        }

        if (!linesToInsert.isEmpty()) {
            insert linesToInsert;
        }
    }


    // 3. Delete Sales Order Lines when Opportunity Line Items are deleted
    public static void afterDelete(
        List<OpportunityLineItem> deletedLineItems
    ) {

        Set<Id> lineItemIds = new Set<Id>();

        for (OpportunityLineItem oli : deletedLineItems) {
            lineItemIds.add(oli.Id);
        }

        List<Sales_Order_Line__c> linesToDelete = [
            SELECT Id
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c IN :lineItemIds
        ];

        if (!linesToDelete.isEmpty()) {
            delete linesToDelete;
        }
    }
}