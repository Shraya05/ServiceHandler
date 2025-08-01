import { LightningElement, track } from 'lwc';
import getHighPriorityRequests from '@salesforce/apex/ServiceHandlerController.getHighPriorityRequests';

export default class ServiceHandler extends LightningElement {
    @track requests;
    @track error;

    columns = [
        { label: 'Request ID', fieldName: 'Id' },
        { label: 'Priority', fieldName: 'Priority__c' },
        { label: 'Assigned Agent', fieldName: 'Assigned_Agent__c' }
    ];

    loadHighPriorityRequests() {
        getHighPriorityRequests()
            .then(result => {
                this.requests = result;
                this.error = undefined;
            })
            .catch(error => {
                this.error = error.body.message;
                this.requests = undefined;
            });
    }
}
