import { LightningElement } from 'lwc';
import getProperties from '@salesforce/apex/PropertyController.getProperties';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const columns = [
    { label: 'Property Name', fieldName: 'Name' },
    { label: 'City', fieldName: 'City__c' },
    { label: 'Availability Status', fieldName: 'Status__c' },
    { label: 'Furnishing Status', fieldName: 'Furnishing_Status__c' },
    {
        label: 'Rent',
        fieldName: 'Rent__c',
        type: 'currency'
    }
];

export default class PropertyList extends LightningElement {

    // Datatable
    properties = [];
    columns = columns;

    // Pagination
    pageSize = 25;
    pageNumber = 1;

    // Filters
    minPrice;
    status = '';
    furnishingStatus = '';

    // Modal
    showModal = false;

    // Picklist Options
    statusOptions = [
        { label: 'All', value: '' },
        { label: 'Available', value: 'Available' },
        { label: 'Occupied', value: 'Occupied' }
    ];

    furnishingStatusOptions = [
        { label: 'All', value: '' },
        { label: 'Furnished', value: 'Furnished' },
        { label: 'Semi-Furnished', value: 'Semi-Furnished' },
        { label: 'Unfurnished', value: 'Unfurnished' }
    ];

    connectedCallback() {
        this.loadProperties();
    }

    // Load Properties
    loadProperties() {

        getProperties({
            pageSize: this.pageSize,
            pageNumber: this.pageNumber,
            minPrice: this.minPrice,
            status: this.status,
            furnishingStatus: this.furnishingStatus
        })
        .then(result => {
            this.properties = result;
        })
        .catch(error => {
            console.error(error);

            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body?.message || 'Unable to load properties.',
                    variant: 'error'
                })
            );
        });
    }

    // Filter handlers
    handleMinPrice(event) {
    const value = event.target.value;
    this.minPrice = value ? parseFloat(value) : null;

    this.pageNumber = 1;
    this.loadProperties();
}

    handleStatus(event) {
        this.status = event.detail.value;
        this.pageNumber = 1;
        this.loadProperties();
    }

    handleFurnishingStatus(event) {
        this.furnishingStatus = event.detail.value;
        this.pageNumber = 1;
        this.loadProperties();
    }

    // Pagination
    previousPage() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadProperties();
        }
    }

    nextPage() {
        if (this.properties.length === this.pageSize) {
            this.pageNumber++;
            this.loadProperties();
        }
    }

    get disablePrevious() {
        return this.pageNumber === 1;
    }

    get disableNext() {
        return this.properties.length < this.pageSize;
    }

    // Modal
    handleNew() {
        this.showModal = true;
    }

    closeModal() {
        this.showModal = false;
    }

    handleSuccess() {

        this.showModal = false;

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Property created successfully.',
                variant: 'success'
            })
        );

        this.pageNumber = 1;
        this.loadProperties();
    }
}