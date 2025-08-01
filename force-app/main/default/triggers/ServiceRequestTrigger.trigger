trigger ServiceRequestTrigger on Service_Request__c (before insert) {
    List<Service_Request__c> newRequests = Trigger.new;
    ServiceRequestHandler.assignHighPriorityRequests(newRequests);
}
