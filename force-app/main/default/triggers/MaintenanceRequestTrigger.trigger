/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 07-05-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
trigger MaintenanceRequestTrigger on Maintenance_Request__c (before insert) {

    if (Trigger.isBefore && Trigger.isInsert) {
        MaintenanceRequestTriggerHandler.assignVendor(Trigger.new);
    }

}