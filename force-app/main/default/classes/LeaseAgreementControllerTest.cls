/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 07-06-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@IsTest
private class LeaseAgreementControllerTest {

    @TestSetup
    static void setupData() {

        // Create Properties
        List<Property__c> properties = new List<Property__c>();

        for (Integer i = 1; i <= 30; i++) {
            properties.add(new Property__c(
                Name = 'Property ' + i,
                Address__c = 'Address ' + i,
                City__c = 'Chennai',
                State__c = 'Tamil Nadu',
                Postal_Code__c = '600001',
                Country__c = 'India',
                Type__c = 'Residential',
                Status__c = 'Available',
                Rent__c = 20000,
                Description__c = 'New Property Created'
            ));
        }

        insert properties;

        // Create Tenants
        List<Tenant__c> tenants = new List<Tenant__c>();

        for (Integer i = 1; i <= 30; i++) {
            tenants.add(new Tenant__c(
                Name = 'Tenant ' + i,
                Phone_Number__c = '98765432' + String.valueOf(i).leftPad(2, '0'),
                Email__c = 'tenant' + i + '@test.com'
            ));
        }

        insert tenants;

        // Create Lease Agreements
        List<Lease_Agreement__c> agreements = new List<Lease_Agreement__c>();

for (Integer i = 0; i < 30; i++) {
    agreements.add(new Lease_Agreement__c(
        Property__c = properties[i].Id,
        Tenant__c = tenants[i].Id,
        Agreed_Monthly_Rent__c = 15000,
        Start_Date__c = Date.today(),
        End_Date__c = Date.today().addMonths(12)
    ));
}

insert agreements;
    }

    @IsTest
    static void testGetLeaseAgreements_FirstPage() {

        Test.startTest();

        List<Lease_Agreement__c> result =
            LeaseAgreementController.getLeaseAgreements(25, 1);

        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(25, result.size());

        System.assertNotEquals(null, result[0].Property__r.Name);
        System.assertNotEquals(null, result[0].Tenant__r.Name);
    }

    @IsTest
    static void testGetLeaseAgreements_SecondPage() {

        Test.startTest();

        List<Lease_Agreement__c> result =
            LeaseAgreementController.getLeaseAgreements(25, 2);

        Test.stopTest();

        System.assertEquals(5, result.size());
    }

    @IsTest
    static void testGetLeaseAgreements_NoRecords() {

        Test.startTest();

        List<Lease_Agreement__c> result =
            LeaseAgreementController.getLeaseAgreements(25, 3);

        Test.stopTest();

        System.assertEquals(0, result.size());
    }
}