/**
 * Controller class for Lease Agreement Management.
 * Used by Lightning Web Components to retrieve Lease Agreement records.
 */
public with sharing class LeaseAgreementController {

    /**
     * Returns paginated Lease Agreement records.
     *
     * @param pageSize Number of records per page.
     * @param pageNumber Current page number.
     * @return List<Lease_Agreement__c>
     */
    @AuraEnabled(cacheable=true)
    public static List<Lease_Agreement__c> getLeaseAgreements(
        Integer pageSize,
        Integer pageNumber
    ) {

        Integer offsetValue = (pageNumber - 1) * pageSize;

        return [
            SELECT
                Id,
                Name,
                Property__r.Name,
                Tenant__r.Name,
                Agreed_Monthly_Rent__c,
                Start_Date__c,
                End_Date__c
            FROM Lease_Agreement__c
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT :pageSize
            OFFSET :offsetValue
        ];
    }

}