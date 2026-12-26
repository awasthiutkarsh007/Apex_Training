
@IsTest
private class SalesOrderOpportunitySyncTest {

    private static Opportunity createOpportunity() {
        Opportunity opp = new Opportunity(
            Name = 'Automated Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount = 10000
        );
        insert opp;
        return opp;
    }

    @IsTest
    static void testSalesOrderCreation() {
        Test.startTest();
        Opportunity opp = createOpportunity();
        Test.stopTest();

        List<Sales_Order__c> orders = [
            SELECT Id, Opportunity__c, Amount__c, Stage__c
            FROM Sales_Order__c
            WHERE Opportunity__c = :opp.Id
        ];

        System.assertEquals(1, orders.size(),
            'One Sales Order should be created.');

        System.assertEquals(opp.Id, orders[0].Opportunity__c);
        System.assertEquals(10000, orders[0].Amount__c);
        System.assertEquals('Prospecting', orders[0].Stage__c);
    }

    @IsTest
    static void testSalesOrderUpdate() {
        Opportunity opp = createOpportunity();

        opp.Amount = 20000;
        opp.StageName = 'Qualification';

        Test.startTest();
        update opp;
        Test.stopTest();

        Sales_Order__c order = [
            SELECT Amount__c, Stage__c
            FROM Sales_Order__c
            WHERE Opportunity__c = :opp.Id
            LIMIT 1
        ];

        System.assertEquals(20000, order.Amount__c);
        System.assertEquals('Qualification', order.Stage__c);
    }

    @IsTest
    static void testSalesOrderDeletion() {
        Opportunity opp = createOpportunity();

        Sales_Order__c order = [
            SELECT Id
            FROM Sales_Order__c
            WHERE Opportunity__c = :opp.Id
            LIMIT 1
        ];

        Test.startTest();
        delete opp;
        Test.stopTest();

        Integer remainingOrders = [
            SELECT COUNT()
            FROM Sales_Order__c
            WHERE Id = :order.Id
        ];

        System.assertEquals(0, remainingOrders,
            'Sales Order should be deleted with its Opportunity.');
    }

    @IsTest
    static void testBulkOpportunityInsert() {
        List<Opportunity> opportunities = new List<Opportunity>();

        for (Integer i = 0; i < 200; i++) {
            opportunities.add(new Opportunity(
                Name = 'Bulk Opportunity ' + i,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30),
                Amount = 1000
            ));
        }

        Test.startTest();
        insert opportunities;
        Test.stopTest();

        Set<Id> opportunityIds = new Set<Id>();

        for (Opportunity opp : opportunities) {
            opportunityIds.add(opp.Id);
        }

        Integer orderCount = [
            SELECT COUNT()
            FROM Sales_Order__c
            WHERE Opportunity__c IN :opportunityIds
        ];

        System.assertEquals(200, orderCount,
            'Every Opportunity should have one Sales Order.');
    }
}
