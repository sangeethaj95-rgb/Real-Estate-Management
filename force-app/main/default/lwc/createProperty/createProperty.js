import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import createPropertyWithImages
    from '@salesforce/apex/PropertyController.createPropertyWithImages';

import PROPERTY_OBJECT from '@salesforce/schema/Property__c';

import TYPE_FIELD from '@salesforce/schema/Property__c.Type__c';
import STATUS_FIELD from '@salesforce/schema/Property__c.Status__c';
import FURNISHING_FIELD from '@salesforce/schema/Property__c.Furnishing_Status__c';
import COUNTRY_FIELD from '@salesforce/schema/Property__c.Country__c';
import STATE_FIELD from '@salesforce/schema/Property__c.State__c';
import CITY_FIELD from '@salesforce/schema/Property__c.City__c';

import { getObjectInfo, getPicklistValues }
from 'lightning/uiObjectInfoApi';

export default class CreateProperty extends LightningElement {

    @track property = {};

    @track previewImages = [];

    files = [];

    // Picklist Options
    typeOptions = [];
    statusOptions = [];
    furnishingOptions = [];
    countryOptions = [];
    stateOptions = [];
    cityOptions = [];

    // Record Type

    @wire(getObjectInfo, { objectApiName: PROPERTY_OBJECT })
    objectInfo;

    // Type

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: TYPE_FIELD
    })
    wiredType({ data }) {
        if (data) {
            this.typeOptions = data.values;
        }
    }

    // Status

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: STATUS_FIELD
    })
    wiredStatus({ data }) {
        if (data) {
            this.statusOptions = data.values;
        }
    }

    // Furnishing

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: FURNISHING_FIELD
    })
    wiredFurnishing({ data }) {
        if (data) {
            this.furnishingOptions = data.values;
        }
    }

    // Country

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: COUNTRY_FIELD
    })
    wiredCountry({ data }) {
        if (data) {
            this.countryOptions = data.values;
        }
    }

    // State

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: STATE_FIELD
    })
    wiredState({ data }) {
        if (data) {
            this.stateOptions = data.values;
        }
    }

    // City

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: CITY_FIELD
    })
    wiredCity({ data }) {
        if (data) {
            this.cityOptions = data.values;
        }
    }

    // Field Change

    handleChange(event) {

        const field = event.target.dataset.field;

        this.property[field] = event.detail.value || event.target.value;

    }

    // File Upload

    async handleFileChange(event) {

    this.files = [];
    this.previewImages = [];

    const selectedFiles = Array.from(event.target.files);

    for (const file of selectedFiles) {

        const base64 = await this.readFile(file);

        this.files.push({
            fileName: file.name,
            base64Data: base64
        });

        this.previewImages.push({
            name: file.name,
            url: URL.createObjectURL(file)
        });
    }
}

readFile(file) {
    return new Promise((resolve, reject) => {

        const reader = new FileReader();

        reader.onload = () => {
            resolve(reader.result.split(',')[1]);
        };

        reader.onerror = reject;

        reader.readAsDataURL(file);
    });
}

    // Save

    saveProperty() {

        // Image Required

        if (this.files.length === 0) {
    this.showToast('Error', 'Please upload at least one image.', 'error');
    return;
}

if (this.files.some(file => !file.base64Data)) {
    this.showToast(
        'Error',
        'Please wait until the images finish loading.',
        'error'
    );
    return;
}

        // Required Fields

        if (
            !this.property.Name ||
            !this.property.Address__c ||
            !this.property.City__c ||
            !this.property.State__c ||
            !this.property.Country__c ||
            !this.property.Postal_Code__c ||
            !this.property.Type__c ||
            !this.property.Status__c ||
            !this.property.Rent__c ||
            !this.property.Description__c
        ) {

            this.showToast(
                'Error',
                'Please fill all required fields.',
                'error'
            );

            return;

        }

        

        createPropertyWithImages({

            propertyRec: this.property,

            files: this.files

        })

        .then(() => {

            this.showToast(
                'Success',
                'Property created successfully.',
                'success'
            );

            this.dispatchEvent(new CustomEvent('success'));

        })

        .catch(error => {

            this.showToast(
                'Error',
                error.body.message,
                'error'
            );

        });

        console.log('Files:', JSON.stringify(this.files));
        console.log('Property:', JSON.stringify(this.property));

    }

    handleCancel() {

        this.dispatchEvent(
            new CustomEvent('cancel')
        );

    }

    showToast(title, message, variant) {

        this.dispatchEvent(

            new ShowToastEvent({

                title,

                message,

                variant

            })

        );

    }

    get hasPreviewImages() {
    return this.previewImages.length > 0;
}

}