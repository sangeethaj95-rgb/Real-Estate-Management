import { LightningElement } from 'lwc';
import getMaintenanceRequests from '@salesforce/apex/MaintenanceRequestController.getMaintenanceRequests';

const columns = [
    { label: 'Request No', fieldName: 'Name' },
    { label: 'Property', fieldName: 'propertyName' },
    { label: 'Vendor', fieldName: 'vendorName' },
    { label: 'Status', fieldName: 'Status__c' },
    { label: 'Description', fieldName: 'Description__c' }
];

export default class MaintenanceRequestList extends LightningElement {

    requests = [];

    columns = columns;

    pageSize = 25;

    pageNumber = 1;

    connectedCallback() {

        this.loadRequests();

    }

    loadRequests() {

        getMaintenanceRequests({

            pageSize: this.pageSize,

            pageNumber: this.pageNumber

        })
        .then(result => {

            this.requests = result.map(record => {

                return {

                    ...record,

                    propertyName: record.Property__r ? record.Property__r.Name : '',

                    vendorName: record.Vendor__r ? record.Vendor__r.Name : ''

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

            this.loadRequests();

        }

    }

    nextPage() {

        this.pageNumber++;

        this.loadRequests();

    }

}