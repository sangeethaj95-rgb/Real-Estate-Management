/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 07-06-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@IsTest
private class TenantControllerTest {

    @TestSetup
    static void setupData() {

        List<Tenant__c> tenants = new List<Tenant__c>();

        for (Integer i = 1; i <= 30; i++) {
            tenants.add(new Tenant__c(
                Name = 'Tenant ' + i,
                Phone_Number__c = '98765432' + String.valueOf(i).leftPad(2, '0'),
                Email__c = 'tenant' + i + '@test.com'
            ));
        }

        insert tenants;
    }

    @IsTest
    static void testGetTenants_FirstPage() {

        Test.startTest();

        List<Tenant__c> result = TenantController.getTenants(25, 1);

        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(25, result.size(),
            'First page should return 25 records.');
    }

    @IsTest
    static void testGetTenants_SecondPage() {

        Test.startTest();

        List<Tenant__c> result = TenantController.getTenants(25, 2);

        Test.stopTest();

        System.assertEquals(5, result.size(),
            'Second page should return remaining 5 records.');
    }

    @IsTest
    static void testGetTenants_NoRecords() {

        Test.startTest();

        List<Tenant__c> result = TenantController.getTenants(25, 3);

        Test.stopTest();

        System.assertEquals(0, result.size(),
            'Third page should return no records.');
    }
}