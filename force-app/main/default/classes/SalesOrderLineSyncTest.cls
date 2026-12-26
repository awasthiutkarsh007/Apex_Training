
@IsTest
private class SalesOrderLineSyncTest {

    @TestSetup
    static void setupTestData() {

        Product2 product = new Product2(
            Name = 'Automated Test Product',
            IsActive = true
        );
        insert product;

        Id standardPricebookId = Test.getStandardPricebookId();

        PricebookEntry pbe = new PricebookEntry(
            Product2Id = product.Id,
            Pricebook2Id = standardPricebookId,
            UnitPrice = 100,
            IsActive = true
        );
        insert pbe;
    }

    private static Opportunity createOpportunity() {

        Opportunity opp = new Opportunity(
            Name = 'Sales Order Line Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount = 1000,
            Pricebook2Id = Test.getStandardPricebookId()
        );

        insert opp;
        return opp;
    }

    private static PricebookEntry getPricebookEntry() {

        return [
            SELECT Id, UnitPrice, Product2Id
            FROM PricebookEntry
            WHERE Product2.Name = 'Automated Test Product'
            AND Pricebook2Id = :Test.getStandardPricebookId()
            LIMIT 1
        ];
    }

    private static OpportunityLineItem createOpportunityLineItem(
        Id opportunityId,
        Id pricebookEntryId,
        Decimal quantity
    ) {

        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opportunityId,
            PricebookEntryId = pricebookEntryId,
            Quantity = quantity,
            UnitPrice = 100
        );

        return oli;
    }

    @IsTest
    static void testSalesOrderLineCreation() {

        Opportunity opp = createOpportunity();
        PricebookEntry pbe = getPricebookEntry();

        OpportunityLineItem oli = createOpportunityLineItem(
            opp.Id, pbe.Id, 2
        );

        Test.startTest();
        insert oli;
        Test.stopTest();

        List<Sales_Order_Line__c> lines = [
            SELECT Id, Sales_Order__c, Quantity__c,
                   Unit_Price__c, Total_Price__c
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c = :String.valueOf(oli.Id)
        ];

        System.assertEquals(1, lines.size(),
            'One Sales Order Line should be created.');

        System.assertNotEquals(null, lines[0].Sales_Order__c,
            'Sales Order Line should be associated with a Sales Order.');

        OpportunityLineItem insertedOli = [
    SELECT Id, Quantity, UnitPrice, TotalPrice
    FROM OpportunityLineItem
    WHERE Id = :oli.Id
];

System.assertEquals(2, lines[0].Quantity__c);

System.assertEquals(
    insertedOli.UnitPrice,
    lines[0].Unit_Price__c
);

System.assertEquals(
    insertedOli.TotalPrice,
    lines[0].Total_Price__c
);
    }

    @IsTest
    static void testSalesOrderLineUpdate() {

        Opportunity opp = createOpportunity();
        PricebookEntry pbe = getPricebookEntry();

        OpportunityLineItem oli = createOpportunityLineItem(
            opp.Id, pbe.Id, 2
        );
        insert oli;

        OpportunityLineItem oliToUpdate = [
            SELECT Id, Quantity
            FROM OpportunityLineItem
            WHERE Id = :oli.Id
        ];

        oliToUpdate.Quantity = 5;

        Test.startTest();
        update oliToUpdate;
        Test.stopTest();

        OpportunityLineItem updatedOli = [
            SELECT Id, Quantity, UnitPrice, TotalPrice
            FROM OpportunityLineItem
            WHERE Id = :oli.Id
        ];

        Sales_Order_Line__c salesOrderLine = [
            SELECT Quantity__c, Unit_Price__c, Total_Price__c
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c = :String.valueOf(oli.Id)
            LIMIT 1
        ];

        System.assertEquals(5, salesOrderLine.Quantity__c);
        System.assertEquals(
            updatedOli.UnitPrice,
            salesOrderLine.Unit_Price__c
        );
        System.assertEquals(
            updatedOli.TotalPrice,
            salesOrderLine.Total_Price__c
        );
    }

    @IsTest
    static void testSalesOrderLineDeletion() {

        Opportunity opp = createOpportunity();
        PricebookEntry pbe = getPricebookEntry();

        OpportunityLineItem oli = createOpportunityLineItem(
            opp.Id, pbe.Id, 2
        );
        insert oli;

        Test.startTest();
        delete oli;
        Test.stopTest();

        Integer remainingLines = [
            SELECT COUNT()
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c = :String.valueOf(oli.Id)
        ];

        System.assertEquals(0, remainingLines,
            'Sales Order Line should be deleted with its Opportunity Product.');
    }

    @IsTest
    static void testBulkSalesOrderLineCreation() {

        Opportunity opp = createOpportunity();
        PricebookEntry pbe = getPricebookEntry();

        List<OpportunityLineItem> opportunityLineItems =
            new List<OpportunityLineItem>();

        for (Integer i = 0; i < 200; i++) {

            opportunityLineItems.add(
                createOpportunityLineItem(
                    opp.Id, pbe.Id, 1
                )
            );
        }

        Test.startTest();
        insert opportunityLineItems;
        Test.stopTest();

        Integer salesOrderLineCount = [
            SELECT COUNT()
            FROM Sales_Order_Line__c
            WHERE Sales_Order__c IN (
                SELECT Id
                FROM Sales_Order__c
                WHERE Opportunity__c = :opp.Id
            )
        ];

        System.assertEquals(200, salesOrderLineCount,
            'All 200 Opportunity Products should create Sales Order Lines.');
    }

    @IsTest
    static void testSalesOrderLinesDeletedWithOpportunity() {

        Opportunity opp = createOpportunity();
        PricebookEntry pbe = getPricebookEntry();

        OpportunityLineItem oli = createOpportunityLineItem(
            opp.Id, pbe.Id, 2
        );
        insert oli;

        Test.startTest();
        delete opp;
        Test.stopTest();

        Integer remainingLines = [
            SELECT COUNT()
            FROM Sales_Order_Line__c
            WHERE Opportunity_Line_Item_Id__c = :String.valueOf(oli.Id)
        ];

        System.assertEquals(0, remainingLines,
            'Sales Order Lines should be deleted when the Opportunity is deleted.');
    }
}
