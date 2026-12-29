// Easy Phonebook interactions (vanilla JS, no jQuery needed).
//
// The contact dialog is a Bootstrap 5 modal, opened via the global
// `bootstrap.Modal` API after loading the form with fetch. Destructive and
// mutating actions (delete, save) ask for confirmation through a second,
// generic modal instead of the native window.confirm().

document.addEventListener('DOMContentLoaded', () => {
  const contactModalEl = document.getElementById('contactModal');
  const contactModal = contactModalEl ? new bootstrap.Modal(contactModalEl) : null;

  const confirmModalEl = document.getElementById('confirmModal');
  const confirmModal = confirmModalEl ? new bootstrap.Modal(confirmModalEl) : null;
  const confirmTitle = document.getElementById('confirmModalTitle');
  const confirmMessage = document.getElementById('confirmModalMessage');
  const confirmButton = document.getElementById('confirmModalButton');

  // Form waiting for confirmation, plus which action it performs.
  let pendingForm = null;
  let pendingAction = null;
  let confirmed = false;

  const CONFIRM_TEXTS = {
    delete: {
      title: 'Delete contact',
      button: 'Delete',
      buttonClass: 'btn btn-danger',
      message: (form) => `Do you really want to delete the contact "${form.dataset.contactName}"? This action cannot be undone.`,
    },
    save: {
      title: 'Save changes',
      button: 'Save changes',
      buttonClass: 'btn btn-success',
      message: () => 'Do you want to save the changes to this contact?',
    },
  };

  const openConfirmModal = () => {
    const texts = CONFIRM_TEXTS[pendingAction];
    confirmTitle.textContent = texts.title;
    confirmMessage.textContent = texts.message(pendingForm);
    confirmButton.textContent = texts.button;
    confirmButton.className = texts.buttonClass;
    confirmModal.show();
  };

  if (contactModalEl && contactModal) {
    // Edit buttons: load the contact form and open the modal.
    document.querySelectorAll('.contact_action[data-action="edit"]').forEach((button) => {
      button.addEventListener('click', async (event) => {
        event.preventDefault();

        const { letter, file } = button.dataset;
        const body = contactModalEl.querySelector('.modal-body');

        try {
          const response = await fetch(`/contact/show/${letter}/${file}`);
          if (!response.ok) {
            throw new Error(`Unexpected status ${response.status}`);
          }
          body.innerHTML = await response.text();
          contactModal.show();
        } catch (error) {
          console.error('Could not load the contact form:', error);
        }
      });
    });

    // Save flow: the edit form lives inside the contact modal, so the
    // contact modal is hidden first and the confirm modal opens only after
    // it is fully hidden — stacked modals share one backdrop and misbehave.
    contactModalEl.addEventListener('hidden.bs.modal', () => {
      if (pendingForm && pendingAction === 'save' && !confirmed) {
        openConfirmModal();
      }
    });
  }

  if (confirmModalEl && confirmModal) {
    // Cancelling the confirm modal releases the pending form; for a save,
    // the contact modal (with the untouched form) is shown again.
    confirmModalEl.addEventListener('hidden.bs.modal', () => {
      if (pendingForm && !confirmed) {
        if (pendingAction === 'save' && contactModal) {
          contactModal.show();
        }
        pendingForm = null;
        pendingAction = null;
      }
    });

    confirmButton.addEventListener('click', () => {
      if (!pendingForm) {
        return;
      }
      confirmed = true;
      const form = pendingForm;
      pendingForm = null;
      pendingAction = null;
      confirmModal.hide();
      // Native submit: bypasses the delegated listener below, so no loop.
      form.submit();
    });
  }

  // Delegated so it also catches the edit form, which is loaded later
  // via fetch into the contact modal.
  document.addEventListener('submit', (event) => {
    const form = event.target.closest ? event.target.closest('form[data-confirm]') : null;
    if (!form || !confirmModal || !CONFIRM_TEXTS[form.dataset.confirm]) {
      return;
    }
    event.preventDefault();
    pendingForm = form;
    pendingAction = form.dataset.confirm;
    confirmed = false;

    if (pendingAction === 'save' && contactModal) {
      contactModal.hide();
    } else {
      openConfirmModal();
    }
  });
});
