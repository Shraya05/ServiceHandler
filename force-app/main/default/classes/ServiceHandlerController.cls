public with sharing class ServiceHandlerController {

    public ServiceHandlerController() {}

    // Method to get the list of high priority service requests
    @AuraEnabled(cacheable=true)
    public static List<Service_Request__c> getHighPriorityRequests() {
        try {
            return [
                SELECT Id, Name, Priority__c, 
                       Assigned_Agent__c, Assigned_Agent__r.Name,
                       Client__c, Client__r.Name, Client__r.Email__c,
                       ProductObj__c, ProductObj__r.Name
                FROM Service_Request__c
                WHERE Priority__c = 'High'
                LIMIT 100
            ];
        } catch (Exception e) {
          
            System.debug('Error in getHighPriorityRequests: ' + e.getMessage());
            return new List<Service_Request__c>();
        }
    }
}
