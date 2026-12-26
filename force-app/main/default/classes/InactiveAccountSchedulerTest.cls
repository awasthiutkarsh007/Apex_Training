@IsTest
private class InactiveAccountSchedulerTest {

    @IsTest
    static void testSchedulerExecution() {

        Test.startTest();

        String jobId = System.schedule(
            'Inactive Account Scheduler Test',
            '0 0 0 * * ?',
            new InactiveAccountScheduler()
        );

        Test.stopTest();

        CronTrigger scheduledJob = [
            SELECT Id, State, CronExpression
            FROM CronTrigger
            WHERE Id = :jobId
        ];

        System.assertEquals(
            '0 0 0 * * ?',
            scheduledJob.CronExpression,
            'Scheduler should use the midnight cron expression.'
        );
    }
}