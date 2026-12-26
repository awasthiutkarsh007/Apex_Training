
@IsTest
private class LastActivityDateTest {

    @IsTest
    static void testLastActivityDate() {

        Account acc = new Account(
            Name = 'Last Activity Test Account'
        );
        insert acc;

        Task oldTask = new Task(
            Subject = 'Old Activity',
            Status = 'Completed',
            Priority = 'Normal',
            ActivityDate = Date.today().addDays(-100),
            WhatId = acc.Id
        );
        insert oldTask;

        Account result = [
            SELECT Id, LastActivityDate
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.debug('LastActivityDate: ' + result.LastActivityDate);

        System.assertEquals(
            Date.today().addDays(-100),
            result.LastActivityDate,
            'LastActivityDate should reflect the completed Task date.'
        );
    }
}
