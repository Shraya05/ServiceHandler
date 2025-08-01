@isTest
public class ServiceRequestHandlerTest {

    static User createTestUser(Id roleId) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            FirstName = 'Test',
            LastName = 'Agent',
            Email = 'testagent' + Math.random() + '@example.com',
            Username = 'testagent' + Math.random() + '@example.com',
            Alias = 'tagent',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            UserRoleId = roleId,
            ProfileId = p.Id
        );
        return u;
    }

    @isTest
    static void testAssignHighPriorityRequests_UsingExistingAgents() {
        Id supportAgentRoleId = '00EdM00000FhfPxUAJ';

        if ([SELECT COUNT() FROM User WHERE UserRoleId = :supportAgentRoleId] == 0) {
            insert createTestUser(supportAgentRoleId);
        }

        List<User> existingAgents = [SELECT Id FROM User WHERE UserRoleId = :supportAgentRoleId];
        System.assert(existingAgents.size() > 0, 'Support agent creation failed');

        Set<Id> agentIds = new Set<Id>();
        for (User agent : existingAgents) {
            agentIds.add(agent.Id);
        }

        List<Service_Request__c> reqs = new List<Service_Request__c>();
        for (Integer i = 0; i < 3; i++) {
            reqs.add(new Service_Request__c(Priority__c = 'High'));
        }

        Test.startTest();
        insert reqs; 
        Test.stopTest();

        List<Service_Request__c> insertedReqs = [
            SELECT Id, Assigned_Agent__c FROM Service_Request__c 
            WHERE Id IN :reqs
        ];

        for (Service_Request__c req : insertedReqs) {
            System.assertNotEquals(null, req.Assigned_Agent__c, 'Assigned_Agent__c should not be null');
            System.assert(agentIds.contains(req.Assigned_Agent__c), 'Assigned agent not valid');
        }
    }

    @isTest
    static void testAssignHighPriorityRequests_NoAgents() {
 
        Id dummyRoleId = '00E000000000000'; 
        List<Service_Request__c> reqs = new List<Service_Request__c>{
            new Service_Request__c(Priority__c = 'High')
        };

        Test.startTest();
        ServiceRequestHandler.assignHighPriorityRequests(reqs);
        Test.stopTest();
    }

    @isTest
    static void testGetHighPriorityRequests() {
        Service_Request__c req = new Service_Request__c(
            Priority__c = 'High'
        );
        insert req;

        Test.startTest();
        List<Service_Request__c> result = ServiceHandlerController.getHighPriorityRequests();
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.size() > 0, 'Should return at least one high-priority request');
    }
}
