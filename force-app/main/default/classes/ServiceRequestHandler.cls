public class ServiceRequestHandler {
   public static void assignHighPriorityRequests(List<Service_Request__c> newRequests) {
        Id supportAgentRoleId = '00EdM00000FhfPxUAJ';

        List<User> supportAgents = [SELECT Id FROM User WHERE UserRoleId = :supportAgentRoleId];

        if (supportAgents.isEmpty()) {
            System.debug('No support agents found.');
            return;
        }

        Integer agentIndex = 0;
        Integer agentCount = supportAgents.size();

        for (Service_Request__c req : newRequests) {
            if (req.Priority__c == 'High' && req.Assigned_Agent__c == null) {
                req.Assigned_Agent__c = supportAgents[agentIndex].Id;
                agentIndex++;
                if (agentIndex >= agentCount) {
                    agentIndex = 0;
                }
            }
        }
    }
}
