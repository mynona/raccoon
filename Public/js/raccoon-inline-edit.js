// V2.0

/* Alpine component for editing an article item in place (CMS preview, edit mode only):
   a double-click loads the fields of the item, Save sends them, the saved item replaces the old one. */

// Guard against double registration if the script is included twice
if (!window.__inlineEditLoaded) {
    window.__inlineEditLoaded = true;

    // The editors with unsaved changes (id -> function that tells). The browser warns before the page is left.
    const dirtyEditors = new Map();

    window.addEventListener('beforeunload', (event) => {
        for (const hasChanges of dirtyEditors.values()) {
            if (hasChanges()) {
                event.preventDefault();
                event.returnValue = '';
                return;
            }
        }
    });

    // The reason of a failed request: `{ "reason": "..." }` of Vapor, or the status
    async function failureReason(response) {
        try {
            const body = await response.json();
            if (body && body.reason) return body.reason;
        } catch (error) {
            // not JSON
        }
        return String(response.status);
    }

    // The values of a form, to find out whether the user changed something
    function serialize(form) {
        return form ? new URLSearchParams(new FormData(form)).toString() : '';
    }

    // Scripts that arrive with inserted HTML do not run, and the components of the fields register with Alpine
    // while the page loads. The page has to include the scripts of the components of the fields (see the CMS
    // article view), so the ones in the HTML are dropped.
    function dropScripts(fragment) {
        fragment.querySelectorAll('script').forEach((script) => script.remove());
    }

    const register = () => {
        Alpine.data('inlineItemEditor', (config = {}) => ({
            // State of the delete modal of the item wrapper this component sits on
            open: false,
            // State of the dialog to move the item to another article
            moveOpen: false,
            moveMessage: '',

            editing: false,
            loading: false,
            saving: false,
            confirmDiscard: false,
            message: '',
            snapshot: '',
            // Set when the server rejected the values: the form is shown again with the user's values
            rejected: false,

            get isViewing() {
                return !this.editing;
            },
            get hasMessage() {
                return this.message !== '';
            },

            get hasMoveMessage() {
                return this.moveMessage !== '';
            },

            init() {
                // Closes a clean editor when the edit mode is switched off. One with changes stays open.
                const group = this.$el.closest('[data-edit-mode]');
                if (group) {
                    new MutationObserver(() => {
                        if (!this.isEditMode() && this.editing && !this.hasChanges()) {
                            this.close();
                        }
                    }).observe(group, { attributes: true, attributeFilter: ['data-edit-mode'] });
                }

                // The page was opened for this item (`?edit=`, e.g. from the search): show it and edit it
                if (config.autoOpen) {
                    this.$nextTick(() => {
                        this.$el.scrollIntoView({ block: 'center' });
                        // A reload must not open the editor again
                        const url = new URL(location.href);
                        url.searchParams.delete('edit');
                        history.replaceState(null, '', url);
                        this.startEditing();
                    });
                }
            },

            isEditMode() {
                const group = this.$el.closest('[data-edit-mode]');
                return !group || group.getAttribute('data-edit-mode') !== 'false';
            },

            formElement() {
                return this.$refs.form.querySelector('form');
            },

            // While the form loads there is nothing to lose
            hasChanges() {
                return (
                    this.editing && !this.loading &&
                    (this.rejected || serialize(this.formElement()) !== this.snapshot)
                );
            },

            // The clicks of the content (open an accordion, copy, sort a table) keep working in edit mode: only the
            // double-click opens the editor. Two things would get in the way of it, because the first click of the
            // double-click would trigger them: a link would leave the page, and the click on an image would open its
            // lightbox (`config.blockClicks`). Cmd/Ctrl+click keeps their behavior. The handler runs in the capture
            // phase, before the content.
            guardClick(event) {
                if (!this.isEditMode() || event.ctrlKey || event.metaKey) return;
                if (config.blockClicks) {
                    event.preventDefault();
                    event.stopPropagation();
                    return;
                }
                if (event.target.closest('a[href]')) {
                    event.preventDefault();
                }
            },

            async startEditing() {
                if (!this.isEditMode() || this.editing) return;

                // Only one item is edited at a time: a clean editor closes, one with changes blocks this one
                const request = { id: config.id, blocked: false };
                window.dispatchEvent(new CustomEvent('inline-edit-request', { detail: request }));
                if (request.blocked) return;

                const selection = window.getSelection();
                if (selection) selection.removeAllRanges();

                this.editing = true;
                this.loading = true;
                this.rejected = false;
                this.confirmDiscard = false;
                this.message = config.loadingText;
                dirtyEditors.set(config.id, () => this.hasChanges());
                try {
                    const response = await fetch(config.formUrl, { headers: { Accept: 'text/html' } });
                    if (!response.ok) {
                        throw new Error(await failureReason(response));
                    }
                    await this.showForm(await response.text());
                    this.message = '';
                }
                catch (error) {
                    this.message = config.loadErrorText + ' ' + error.message;
                }
                finally {
                    this.loading = false;
                }
            },

            // Puts the form into the editor and remembers its values
            async showForm(html) {
                const template = document.createElement('template');
                template.innerHTML = html;
                dropScripts(template.content);
                this.$refs.form.replaceChildren(template.content);
                await this.$nextTick();
                // The components of the fields set their values when they start
                await new Promise((resolve) => setTimeout(resolve, 150));
                // Cancelled while loading
                if (!this.editing) return;
                this.snapshot = serialize(this.formElement());
                // The first field with content: the article and the type come first in the form
                const field = this.$refs.form.querySelector('textarea, input[type=text]:not([role=combobox])');
                if (field) field.focus();
            },

            // Another item wants to be edited
            onOtherRequest(event) {
                const request = event.detail;
                if (!this.editing || request.id === config.id) return;
                if (this.hasChanges()) {
                    request.blocked = true;
                    this.message = config.blockedText;
                }
                else {
                    this.close();
                }
            },

            // Escape in a text field is Cancel. In a list of options it closes the list only.
            onEscape(event) {
                const target = event.target;
                if (!target.matches('textarea, input')) return;
                if (target.closest('[role=listbox], [role=combobox], [aria-expanded=true]')) return;
                event.preventDefault();
                this.cancel();
            },

            // Cancel: changed values have to be discarded explicitly
            cancel() {
                if (this.saving) return;
                if (this.hasChanges()) {
                    this.confirmDiscard = true;
                    return;
                }
                this.close();
            },

            keepEditing() {
                this.confirmDiscard = false;
            },

            discard() {
                this.close();
            },

            close() {
                this.editing = false;
                this.confirmDiscard = false;
                this.rejected = false;
                this.message = '';
                this.snapshot = '';
                dirtyEditors.delete(config.id);
                this.$refs.form.replaceChildren();
            },

            // The dialog to move the item to another article: its form (the list of the articles) is loaded when it opens
            async openMove() {
                this.moveMessage = '';
                this.moveOpen = true;
                this.$store.modal = true;
                try {
                    const response = await fetch(config.moveFormUrl, { headers: { Accept: 'text/html' } });
                    if (!response.ok) {
                        throw new Error(await failureReason(response));
                    }
                    const template = document.createElement('template');
                    template.innerHTML = await response.text();
                    dropScripts(template.content);
                    this.$refs.moveForm.replaceChildren(template.content);
                }
                catch (error) {
                    this.moveMessage = config.loadErrorText + ' ' + error.message;
                }
            },

            closeMove() {
                this.moveOpen = false;
                this.$store.modal = false;
                this.$refs.moveForm.replaceChildren();
            },

            // Save: the form checks its fields, and then submits (see submitForm)
            save() {
                if (this.saving || this.loading) return;
                const form = this.formElement();
                if (!form) return;
                if (!this.hasChanges()) {
                    this.close();
                    return;
                }
                form.requestSubmit();
            },

            // The form checks its fields first and prevents the submit when one is wrong
            submitForm(event) {
                if (event.defaultPrevented || event.target !== this.formElement()) return;
                event.preventDefault();
                this.send(event.target);
            },

            async send(form) {
                this.saving = true;
                this.confirmDiscard = false;
                this.message = config.savingText;
                try {
                    const response = await fetch(form.action, {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
                            'X-CSRF-Token': config.csrf || ''
                        },
                        body: new URLSearchParams(new FormData(form))
                    });

                    // A value is invalid: the server sends the form again, with the messages
                    if (response.status === 422) {
                        await this.showForm(await response.text());
                        this.rejected = true;
                        this.message = '';
                        return;
                    }
                    if (!response.ok) {
                        throw new Error(await failureReason(response));
                    }
                    // The server returns the HTML of the item, as the page renders it
                    this.$refs.rendered.innerHTML = await response.text();
                    this.close();
                }
                catch (error) {
                    this.message = config.errorText + ' ' + error.message;
                }
                finally {
                    this.saving = false;
                }
            }
        }));
    };

    if (window.Alpine) {
        register();
    }
    else {
        document.addEventListener('alpine:init', register);
    }
}
