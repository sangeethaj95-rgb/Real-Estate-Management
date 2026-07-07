/**
 * @description Assigns the vendor with the least workload
 *              when a Maintenance Request is created.
 */
public with sharing class MaintenanceRequestTriggerHandler {

    /**
     * Assign vendors to new maintenance requests.
     */
    public static void assignVendor(List<Maintenance_Request__c> newRequests) {

        if (newRequests == null || newRequests.isEmpty()) {
            return;
        }

        if (!hasAccess()) {
            return;
        }

        List<Vendor__c> vendors = getVendors();

        if (vendors.isEmpty()) {
            return;
        }

        Map<Id, Integer> workloadMap = getWorkloadMap();

        assignRequests(newRequests, vendors, workloadMap);
    }

    /**
     * Checks object and field permissions.
     */
    private static Boolean hasAccess() {

        return Schema.sObjectType.Maintenance_Request__c.isAccessible()
            && Schema.sObjectType.Vendor__c.isAccessible()
            && Schema.sObjectType.Maintenance_Request__c.fields.Vendor__c.isUpdateable();

    }

    /**
     * Returns all available vendors.
     */
    private static List<Vendor__c> getVendors() {

        return [

            SELECT Id,
                   Name
            FROM Vendor__c
            ORDER BY Name

        ];
    }

    /**
     * Returns the current workload for each vendor.
     */
    private static Map<Id, Integer> getWorkloadMap() {

        Map<Id, Integer> workloadMap = new Map<Id, Integer>();

        for (AggregateResult ar : [

            SELECT Vendor__c,
                   COUNT(Id) totalRequests
            FROM Maintenance_Request__c
            WHERE Vendor__c != NULL
            AND Status__c IN ('Open', 'In Progress')
            GROUP BY Vendor__c

        ]) {

            workloadMap.put(

                (Id) ar.get('Vendor__c'),

                (Integer) ar.get('totalRequests')

            );
        }

        return workloadMap;
    }

    /**
     * Assigns each request to the vendor with the least workload.
     */
    private static void assignRequests(

        List<Maintenance_Request__c> requests,
        List<Vendor__c> vendors,
        Map<Id, Integer> workloadMap

    ) {

        for (Maintenance_Request__c request : requests) {

            // Skip if vendor is already assigned
            if (request.Vendor__c != null) {
                continue;
            }

            Id selectedVendorId;
            Integer minimumWorkload;

            for (Vendor__c vendor : vendors) {

                Integer workload = workloadMap.containsKey(vendor.Id)
                    ? workloadMap.get(vendor.Id)
                    : 0;

                if (minimumWorkload == null || workload < minimumWorkload) {

                    minimumWorkload = workload;
                    selectedVendorId = vendor.Id;

                }
            }

            if (selectedVendorId != null) {

                request.Vendor__c = selectedVendorId;

                // Increase workload so next request is balanced
                workloadMap.put(
                    selectedVendorId,
                    minimumWorkload + 1
                );
            }
        }
    }
}