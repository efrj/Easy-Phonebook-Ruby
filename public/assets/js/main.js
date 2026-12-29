// Easy Phonebook interactions (vanilla JS, no jQuery needed).
//
// The contact dialog is a native <dialog> element, so the browser handles
// the backdrop, focus trapping and the Escape key by itself.

document.addEventListener('DOMContentLoaded', () => {
  const dialog = document.getElementById('contactDialog');

  const closeDialog = () => {
    if (dialog && dialog.open) {
      dialog.close();
    }
  };

  if (dialog) {
    // Close when clicking on the backdrop (outside the dialog box).
    dialog.addEventListener('click', (event) => {
      if (event.target === dialog) {
        dialog.close();
      }
    });

    // Close buttons inside the dialog header and loaded forms.
    dialog.addEventListener('click', (event) => {
      if (event.target.closest('[data-close-dialog]')) {
        dialog.close();
      }
    });

    // Edit buttons: load the contact form and open the dialog.
    document.querySelectorAll('.contact_action[data-action="edit"]').forEach((button) => {
      button.addEventListener('click', async (event) => {
        event.preventDefault();

        const { letter, file } = button.dataset;
        const body = dialog.querySelector('.dialog-body');

        try {
          const response = await fetch(`/contact/show/${letter}/${file}`);
          if (!response.ok) {
            throw new Error(`Unexpected status ${response.status}`);
          }
          body.innerHTML = await response.text();
          dialog.showModal();
        } catch (error) {
          console.error('Could not load the contact form:', error);
        }
      });
    });
  }

  // Delete forms ask for confirmation before submitting.
  document.querySelectorAll('form[data-confirm]').forEach((form) => {
    form.addEventListener('submit', (event) => {
      if (!window.confirm(form.dataset.confirm)) {
        event.preventDefault();
      }
    });
  });

  // Any other close trigger on the page (defensive, no-op when absent).
  document.querySelectorAll('[data-close-dialog]').forEach((button) => {
    if (dialog && dialog.contains(button)) {
      return;
    }
    button.addEventListener('click', closeDialog);
  });
});
