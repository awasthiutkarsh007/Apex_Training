global class InactiveAccountScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {

        InactiveAccountBatch batch =
            new InactiveAccountBatch();

        Database.executeBatch(batch, 200);
    }
}
