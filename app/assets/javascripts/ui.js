(function () {
  function onReady(callback) {
    document.addEventListener("turbolinks:load", callback);
    document.addEventListener("DOMContentLoaded", callback);
  }

  function hideOpenModals() {
    document.querySelectorAll(".modal.show").forEach(function (modalEl) {
      var instance = bootstrap.Modal.getInstance(modalEl);
      if (instance) instance.hide();
    });
    document.querySelectorAll(".modal-backdrop").forEach(function (backdrop) {
      backdrop.remove();
    });
    document.body.classList.remove("modal-open");
    document.body.style.removeProperty("overflow");
    document.body.style.removeProperty("padding-right");
  }

  function setupDeleteModal() {
    var modalEl = document.getElementById("confirmDeleteModal");
    if (!modalEl || modalEl.dataset.bound === "true") return;

    modalEl.dataset.bound = "true";
    modalEl.addEventListener("show.bs.modal", function (event) {
      var button = event.relatedTarget;
      if (!button) return;

      var form = document.getElementById("confirmDeleteForm");
      var message = document.getElementById("confirmDeleteMessage");
      var name = button.getAttribute("data-delete-name") || "this record";

      form.setAttribute("action", button.getAttribute("data-delete-url"));
      message.textContent = "Delete " + name + "? This action cannot be undone.";
    });
  }

  function setupSubmitLock() {
    document.querySelectorAll("form").forEach(function (form) {
      if (form.dataset.submitLock === "true") return;
      form.dataset.submitLock = "true";

      form.addEventListener("submit", function () {
        var submitter = form.querySelector("[type='submit']");
        if (!submitter || submitter.disabled) return;

        submitter.disabled = true;
        if (submitter.tagName === "INPUT") {
          submitter.dataset.originalText = submitter.value;
          submitter.value = "Please wait...";
        } else {
          submitter.dataset.originalText = submitter.textContent;
          submitter.textContent = "Please wait...";
        }
      });
    });
  }

  function setupFlashDismiss() {
    document.querySelectorAll(".alert-auto-dismiss").forEach(function (alertEl) {
      window.setTimeout(function () {
        if (!alertEl.isConnected) return;
        var alert = bootstrap.Alert.getOrCreateInstance(alertEl);
        alert.close();
      }, 4500);
    });
  }

  onReady(function () {
    setupDeleteModal();
    setupSubmitLock();
    setupFlashDismiss();
  });

  document.addEventListener("turbolinks:before-cache", hideOpenModals);
})();
