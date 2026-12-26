String cronExpression = '0 0 0 * * ?';

System.schedule(
    'Daily Inactive Account Scheduler',
    cronExpression,
    new InactiveAccountScheduler()
);
