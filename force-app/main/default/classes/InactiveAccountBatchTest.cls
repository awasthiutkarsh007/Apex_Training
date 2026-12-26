
@IsTest
private class InactiveAccountBatchTest {

    @TestSetup
    static void setupData() {

        List<Account> accounts = new List<Account>{
            new Account(
                Name = 'Old Activity Account',
                Account_Status__c = 'Active'
            ),
            new Account(
                Name = 'Recent Activity Account',
                Account_Status__c = 'Active'
            ),
            new Account(
                Name = 'Already Inactive Account',
                Account_Status__c = 'Inactive'
            ),
            new Account(
                Name = 'No Activity Account',
                Account_Status__c = 'Active'
            )
        };

        insert accounts;

        Map<String, Id> accountIds = new Map<String, Id>();

        for (Account acc : accounts) {
            accountIds.put(acc.Name, acc.Id);
        }

        List<Task> tasks = new List<Task>{
            new Task(
                Subject = 'Old Activity',
                Status = 'Completed',
                Priority = 'Normal',
                ActivityDate = Date.today().addDays(-100),
                WhatId = accountIds.get('Old Activity Account')
            ),
            new Task(
                Subject = 'Recent Activity',
                Status = 'Completed',
                Priority = 'Normal',
                ActivityDate = Date.today().addDays(-10),
                WhatId = accountIds.get('Recent Activity Account')
            )
        };

        insert tasks;
    }

    @IsTest
    static void testInactiveAccountBatch() {

        Test.startTest();

        Database.executeBatch(
            new InactiveAccountBatch(),
            200
        );

        Test.stopTest();

        Map<String, Account> accounts = new Map<String, Account>();

        for (Account acc : [
            SELECT Id, Name, Account_Status__c, LastActivityDate
            FROM Account
            WHERE Name IN (
                'Old Activity Account',
                'Recent Activity Account',
                'Already Inactive Account',
                'No Activity Account'
            )
        ]) {
            accounts.put(acc.Name, acc);
        }

        System.assertEquals(
            'Inactive',
            accounts.get('Old Activity Account').Account_Status__c,
            'Account with activity older than 90 days should become Inactive.'
        );

        System.assertEquals(
            'Active',
            accounts.get('Recent Activity Account').Account_Status__c,
            'Account with recent activity should remain Active.'
        );

        System.assertEquals(
            'Inactive',
            accounts.get('Already Inactive Account').Account_Status__c,
            'Already inactive Account should remain Inactive.'
        );

        System.assertEquals(
            'Active',
            accounts.get('No Activity Account').Account_Status__c,
            'Account without activity should remain Active.'
        );
    }
}
