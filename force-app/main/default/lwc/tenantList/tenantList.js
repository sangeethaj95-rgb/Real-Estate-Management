import { LightningElement } from 'lwc';
import getTenants from '@salesforce/apex/TenantController.getTenants';

const columns = [
    { label: 'Tenant Name', fieldName: 'Name' },
    { label: 'Phone Number', fieldName: 'Phone_Number__c', type: 'phone' },
    { label: 'Email', fieldName: 'Email__c', type: 'email' }
];

export default class TenantList extends LightningElement {

    tenants = [];
    columns = columns;

    pageSize = 25;
    pageNumber = 1;

    connectedCallback() {
        this.loadTenants();
    }

    loadTenants() {

        getTenants({
            pageSize: this.pageSize,
            pageNumber: this.pageNumber
        })
        .then(result => {
            this.tenants = result;
        })
        .catch(error => {
            console.error(error);
        });

    }

    previousPage() {

        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadTenants();
        }

    }

    nextPage() {

        this.pageNumber++;
        this.loadTenants();

    }

}