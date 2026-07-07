/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 07-06-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@IsTest
private class PropertyControllerTest {

    @TestSetup
    static void setupData() {

        List<Property__c> properties = new List<Property__c>();

        for(Integer i = 1; i <= 5; i++) {

            properties.add(new Property__c(
                Name = 'Property ' + i,
                Address__c = 'Address ' + i,
                City__c = 'Chennai',
                State__c = 'Tamil Nadu',
                Postal_Code__c = '600001',
                Country__c = 'India',
                Type__c = 'Residential',
                Furnishing_Status__c = 'Furnished',
                Status__c = 'Available',
                Rent__c = 10000 * i,
                Description__c = 'New Property Created'
            ));
        }

        insert properties;
    }

    @IsTest
    static void testGetProperties() {

        Test.startTest();

        List<Property__c> result =
            PropertyController.getProperties(
                25,
                1,
                null,
                null,
                null
            );

        Test.stopTest();

        System.assert(result.size() > 0);
    }

    @IsTest
    static void testGetPropertiesWithFilters() {

        Test.startTest();

        List<Property__c> result =
            PropertyController.getProperties(
                25,
                1,
                20000,
                'Available',
                'Furnished'
            );

        Test.stopTest();

        System.assert(result.size() > 0);

        for(Property__c p : result){

            System.assert(p.Rent__c >= 20000);
            System.assertEquals('Available', p.Status__c);
            System.assertEquals('Furnished', p.Furnishing_Status__c);
        }
    }

    @IsTest
    static void testGetPropertyCount() {

        Test.startTest();

        Integer count =
            PropertyController.getPropertyCount(
                null,
                null,
                null
            );

        Test.stopTest();

        System.assertEquals(5, count);
    }

    @IsTest
    static void testCreatePropertyWithImages() {

        Property__c prop = new Property__c(

            Name='New Property',
            Address__c='Test Address',
            City__c='Chennai',
            State__c='Tamil Nadu',
            Postal_Code__c='600001',
            Country__c='India',
            Type__c='Residential',
            Furnishing_Status__c='Furnished',
            Status__c='Available',
            Rent__c=25000,
            Description__c = 'New Property Created'
        );

        PropertyController.FileWrapper file =
            new PropertyController.FileWrapper();

        file.fileName = 'House.jpg';

        Blob body = Blob.valueOf('Dummy Image');

        file.base64Data =
            EncodingUtil.base64Encode(body);

        List<PropertyController.FileWrapper> files =
            new List<PropertyController.FileWrapper>{file};

        Test.startTest();

        Id propertyId =
            PropertyController.createPropertyWithImages(
                prop,
                files
            );

        Test.stopTest();

        System.assertNotEquals(null, propertyId);

        List<ContentDocumentLink> links = [

            SELECT Id
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :propertyId
        ];

        System.assertEquals(1, links.size());
    }

    @IsTest
    static void testCreatePropertyWithoutImages() {

        Property__c prop = new Property__c(

            Name='Property Without Image',
            Address__c='Address',
            City__c='Chennai',
            State__c='Tamil Nadu',
            Postal_Code__c='600001',
            Country__c='India',
            Type__c='Residential',
            Furnishing_Status__c='Furnished',
            Status__c='Available',
            Rent__c=15000,
            Description__c = 'New Property Created'
        );

        Test.startTest();

        try{

            PropertyController.createPropertyWithImages(
                prop,
                new List<PropertyController.FileWrapper>()
            );

            System.assert(false);

        }catch(AuraHandledException e){

            System.assert(
                e.getMessage().contains('At least one image is required.')
            );
        }

        Test.stopTest();
    }

    @IsTest
    static void testCreatePropertyInvalidImage() {

        Property__c prop = new Property__c(

            Name='Invalid Image Property',
            Address__c='Address',
            City__c='Chennai',
            State__c='Tamil Nadu',
            Postal_Code__c='600001',
            Country__c='India',
            Type__c='Residential',
            Furnishing_Status__c='Furnished',
            Status__c='Available',
            Rent__c=18000,
            Description__c = 'New Property Created'
        );

        PropertyController.FileWrapper file =
            new PropertyController.FileWrapper();

        file.fileName = '';
        file.base64Data = '';

        Test.startTest();

        try{

            PropertyController.createPropertyWithImages(
                prop,
                new List<PropertyController.FileWrapper>{file}
            );

            System.assert(false);

        }catch(AuraHandledException e){

            System.assert(
                e.getMessage().contains('selected images are invalid')
            );
        }

        Test.stopTest();
    }
}