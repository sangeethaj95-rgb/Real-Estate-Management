import { LightningElement } from 'lwc';
import getLeaseAgreements from '@salesforce/apex/LeaseAgreementController.getLeaseAgreements';

const columns = [
    { label: 'Agreement No', fieldName: 'Name' },
    { label: 'Property', fieldName: 'propertyName' },
    { label: 'Tenant', fieldName: 'tenantName' },
    { label: 'Monthly Rent', fieldName: 'Agreed_Monthly_Rent__c', type: 'currency' },
    { label: 'Start Date', fieldName: 'Start_Date__c', type: 'date' },
    { label: 'End Date', fieldName: 'End_Date__c', type: 'date' }
];

export default class LeaseAgreementList extends LightningElement {

    agreements = [];
    columns = columns;
    showModal = false;

    pageSize = 25;
    pageNumber = 1;

    connectedCallback() {
        this.loadAgreements();
    }

    loadAgreements() {

        getLeaseAgreements({
            pageSize: this.pageSize,
            pageNumber: this.pageNumber
        })
        .then(result => {

            this.agreements = result.map(record => {
                return {
                    ...record,
                    propertyName: record.Property__r ? record.Property__r.Name : '',
                    tenantName: record.Tenant__r ? record.Tenant__r.Name : ''
                };
            });

        })
        .catch(error => {
            console.error(error);
        });

    }

    previousPage() {

        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadAgreements();
        }

    }

    nextPage() {

        this.pageNumber++;
        this.loadAgreements();

    }


    handleNew() {

    this.showModal = true;

}

closeModal() {

    this.showModal = false;

}

handleSuccess() {

    this.showModal = false;

    this.loadAgreements();

}

}