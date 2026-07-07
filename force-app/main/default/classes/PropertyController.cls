/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 07-06-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public with sharing class PropertyController {


    @AuraEnabled(cacheable=true)
public static List<Property__c> getProperties(
    Integer pageSize,
    Integer pageNumber,
    Decimal minPrice,
    String status,
    String furnishingStatus
) {

    if (pageSize == null) pageSize = 25;
    if (pageNumber == null) pageNumber = 1;

    Integer offsetValue = (pageNumber - 1) * pageSize;

    String query =
        'SELECT Id, Name, Address__c, City__c, State__c, Country__c,' +
        ' Type__c, Status__c, Furnishing_Status__c, Rent__c ' +
        'FROM Property__c WHERE Id != null';

    // Rent Filter
    if (minPrice != null) {
        query += ' AND Rent__c >= ' + minPrice;
    }

    // Status Filter
    if (!String.isBlank(status)) {
        query += ' AND Status__c = \'' +
                 String.escapeSingleQuotes(status) + '\'';
    }

    // Furnishing Status Filter
    if (!String.isBlank(furnishingStatus)) {
        query += ' AND Furnishing_Status__c = \'' +
                 String.escapeSingleQuotes(furnishingStatus) + '\'';
    }

    query += ' ORDER BY CreatedDate DESC';
    query += ' LIMIT ' + pageSize;
    query += ' OFFSET ' + offsetValue;

    System.debug('Query = ' + query);

    return Database.query(query);
}


@AuraEnabled(cacheable=true)
public static Integer getPropertyCount(
    Decimal minRent,
    String status,
    String furnishingStatus
) {

    String query =
        'SELECT COUNT() FROM Property__c WHERE Id != null';

    if (minRent != null) {
    query += ' AND Rent__c >= ' + minRent;
}

if (!String.isBlank(status)) {
    query += ' AND Status__c = \'' + String.escapeSingleQuotes(status) + '\'';
}

if (!String.isBlank(furnishingStatus)) {
    query += ' AND Furnishing_Status__c = \'' + String.escapeSingleQuotes(furnishingStatus) + '\'';
}

    return Database.countQuery(query);
}


    public class FileWrapper {
    @AuraEnabled
    public String fileName { get; set; }

    @AuraEnabled
    public String base64Data { get; set; }
}

    @AuraEnabled
    public static Id createPropertyWithImages(
        Property__c propertyRec,
        List<FileWrapper> files
    ) {

        // STRICT RULE
        if (files == null || files.isEmpty()) {
            throw new AuraHandledException('At least one image is required.');
        }

        insert propertyRec;

        List<ContentVersion> versions = new List<ContentVersion>();

        for (FileWrapper f : files) {


    if (f == null ||
        String.isBlank(f.fileName) ||
        String.isBlank(f.base64Data)) {

        throw new AuraHandledException('One or more selected images are invalid. Please select the images again.');
    }

    versions.add(new ContentVersion(
        Title = f.fileName,
        PathOnClient = f.fileName,
        VersionData = EncodingUtil.base64Decode(f.base64Data)
    ));
}

        insert versions;

        List<ContentVersion> inserted = [
            SELECT Id, ContentDocumentId
            FROM ContentVersion
            WHERE Id IN :versions
        ];

        List<ContentDocumentLink> links = new List<ContentDocumentLink>();

        for (ContentVersion cv : inserted) {

            links.add(new ContentDocumentLink(
                LinkedEntityId = propertyRec.Id,
                ContentDocumentId = cv.ContentDocumentId,
                ShareType = 'V'
            ));
        }

        insert links;

        return propertyRec.Id;
    }
}