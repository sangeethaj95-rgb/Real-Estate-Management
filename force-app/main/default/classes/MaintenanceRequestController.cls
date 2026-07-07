/**
 * Controller class for Maintenance Request Management.
 */
public with sharing class MaintenanceRequestController {

    /**
     * Returns paginated Lease Agreement records.
     *
     * @param pageSize Number of records per page.
     * @param pageNumber Current page number.
     * @return List<Lease_Agreement__c>
     */

    @AuraEnabled(cacheable=true)
    public static List<Maintenance_Request__c> getMaintenanceRequests(
        Integer pageSize,
        Integer pageNumber
    ) {

        Integer offsetValue = (pageNumber - 1) * pageSize;

        return [

            SELECT
                Id,
                Name,
                Property__r.Name,
                Vendor__r.Name,
                Status__c,
                Description__c

            FROM Maintenance_Request__c

            WITH USER_MODE

            ORDER BY CreatedDate DESC

            LIMIT :pageSize

            OFFSET :offsetValue

        ];
    }

}