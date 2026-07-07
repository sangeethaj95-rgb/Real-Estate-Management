/**
 * Controller class for Tenant Management.
 * Used by Lightning Web Components to retrieve Tenant records.
 */
public with sharing class TenantController {

    /**
     * Returns Tenant records.
     *
     * @param pageSize Number of records per page.
     * @param pageNumber Current page number.
     * @return List<Tenant__c>
     */
    @AuraEnabled(cacheable=true)
    public static List<Tenant__c> getTenants(
        Integer pageSize,
        Integer pageNumber
    ) {

        Integer offsetValue = (pageNumber - 1) * pageSize;

        return [
            SELECT
                Id,
                Name,
                Phone_Number__c,
                Email__c
            FROM Tenant__c
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT :pageSize
            OFFSET :offsetValue
            
        ];
    }
}