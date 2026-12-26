
public class InactiveAccountBatch
    implements Database.Batchable<SObject> {

    // 1. Identify Accounts eligible for processing
    public Database.QueryLocator start(
        Database.BatchableContext bc
    ) {

        Date inactivityDate = Date.today().addDays(-90);

        return Database.getQueryLocator([
            SELECT Id, Name, Account_Status__c, LastActivityDate
            FROM Account
            WHERE Account_Status__c = 'Active'
            AND LastActivityDate != NULL
            AND LastActivityDate < :inactivityDate
        ]);
    }

    // 2. Process Accounts in batches
    public void execute(
        Database.BatchableContext bc,
        List<SObject> scope
    ) {

        List<Account> accountsToUpdate = new List<Account>();

        for (SObject record : scope) {
            Account acc = (Account) record;
            acc.Account_Status__c = 'Inactive';
            accountsToUpdate.add(acc);
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }

    // 3. Called after all batches are processed
    public void finish(
        Database.BatchableContext bc
    ) {
        System.debug('Inactive Account Batch processing completed.');
    }
}
