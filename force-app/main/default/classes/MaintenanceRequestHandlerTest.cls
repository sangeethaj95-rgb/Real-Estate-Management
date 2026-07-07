/**
 * @description Test class for MaintenanceRequestTriggerHandler
 */
@IsTest
private class MaintenanceRequestHandlerTest {

    @TestSetup
    static void setupData() {

        // Create Vendors
        insert new List<Vendor__c>{
            new Vendor__c(Name = 'Vendor A'),
            new Vendor__c(Name = 'Vendor B'),
            new Vendor__c(Name = 'Vendor C')
        };

        // Create Property
        Property__c property = new Property__c(
            Name = 'Test Property',
            Address__c = '123 Main Street',
            City__c = 'Chennai',
            State__c = 'Tamil Nadu',
            Postal_Code__c = '600001',
            Country__c = 'India',
            Type__c = 'Residential',
            Furnishing_Status__c = 'Furnished',
            Status__c = 'Available',
            Rent__c = 15000,
            Description__c = 'Sample Property'
        );

        insert property;
    }

    /**
     * Verify vendor with least workload gets assigned.
     */
    @IsTest
    static void testAssignLeastWorkloadVendor() {

        Map<String, Vendor__c> vendorMap = new Map<String, Vendor__c>();

        for (Vendor__c vendor : [
            SELECT Id, Name
            FROM Vendor__c
        ]) {
            vendorMap.put(vendor.Name, vendor);
        }

        Vendor__c vendorA = vendorMap.get('Vendor A');
        Vendor__c vendorB = vendorMap.get('Vendor B');
        Vendor__c vendorC = vendorMap.get('Vendor C');

        Property__c property = [
            SELECT Id
            FROM Property__c
            LIMIT 1
        ];

        List<Maintenance_Request__c> existingRequests = new List<Maintenance_Request__c>();

        // Vendor A -> 3 Requests
        for (Integer i = 0; i < 3; i++) {

            existingRequests.add(
                new Maintenance_Request__c(
                    Property__c = property.Id,
                    Vendor__c = vendorA.Id,
                    Status__c = 'Open',
                    Description__c = 'Existing Request'
                )
            );
        }

        // Vendor B -> 1 Request
        existingRequests.add(
            new Maintenance_Request__c(
                Property__c = property.Id,
                Vendor__c = vendorB.Id,
                Status__c = 'Open',
                Description__c = 'Existing Request'
            )
        );

        insert existingRequests;

        // New Request (Vendor should be assigned by trigger)
        Maintenance_Request__c newRequest = new Maintenance_Request__c(
            Property__c = property.Id,
            Status__c = 'Open',
            Description__c = 'AC Repair'
        );

        Test.startTest();
        insert newRequest;
        Test.stopTest();

        newRequest = [
            SELECT Vendor__c
            FROM Maintenance_Request__c
            WHERE Id = :newRequest.Id
        ];

        System.assertEquals(
            vendorC.Id,
            newRequest.Vendor__c,
            'Request should be assigned to Vendor C.'
        );
    }

    /**
     * Verify bulk insert of 200 records.
     */
    @IsTest
    static void testBulkVendorAssignment() {

        Property__c property = [
            SELECT Id
            FROM Property__c
            LIMIT 1
        ];

        List<Maintenance_Request__c> requests = new List<Maintenance_Request__c>();

        for (Integer i = 0; i < 200; i++) {

            requests.add(
                new Maintenance_Request__c(
                    Property__c = property.Id,
                    Status__c = 'Open',
                    Description__c = 'Bulk Request'
                )
            );
        }

        Test.startTest();
        insert requests;
        Test.stopTest();

        Integer assignedCount = [
            SELECT COUNT()
            FROM Maintenance_Request__c
            WHERE Vendor__c != NULL
        ];

        System.assertEquals(
            200,
            assignedCount,
            'All requests should have a vendor assigned.'
        );
    }

    /**
     * Verify behavior when no vendors exist.
     */
    @IsTest
    static void testNoVendorAvailable() {

        delete [SELECT Id FROM Vendor__c];

        Property__c property = [
            SELECT Id
            FROM Property__c
            LIMIT 1
        ];

        Maintenance_Request__c request = new Maintenance_Request__c(
            Property__c = property.Id,
            Status__c = 'Open',
            Description__c = 'No Vendor'
        );

        Test.startTest();
        insert request;
        Test.stopTest();

        request = [
            SELECT Vendor__c
            FROM Maintenance_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals(
            null,
            request.Vendor__c,
            'Vendor should remain null when no vendors exist.'
        );
    }
}