import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CreateLeaseAgreement extends LightningElement {

    handleSuccess() {

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Lease Agreement created successfully.',
                variant: 'success'
            })
        );

        this.dispatchEvent(
            new CustomEvent('success')
        );

    }

    handleCancel() {

        this.dispatchEvent(
            new CustomEvent('cancel')
        );

    }

}