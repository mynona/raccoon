// V1.2

/* Alpine component: editable list of regex-validated string values (add/remove/validate rows). */

// Guard against double registration if the script is included twice
if (!window.__inputListLoaded) {
  window.__inputListLoaded = true;

  // Messages come from the i18n store (translations are registered by the page); the English text
  // is the fallback when the store is not loaded.
  const text = (key, fallback, variables = null) =>
    window.RaccoonI18n ? window.RaccoonI18n.t(key, variables, fallback) : fallback;

  document.addEventListener('alpine:init', () => {
    Alpine.data('inputListForm', (initialValues = [], regexPattern = '', errorMessage = text('inputlist.errInvalid', 'Invalid value.'), maxEntries = 0) => ({
      values: Array.isArray(initialValues) ? initialValues : [],
      newValue: '',
      newError: '',
      rowErrors: [],
      rowValid: [],
      rowIds: [],
      nextRowId: 1,
      reorderAnnouncement: '',
      reorderMenuId: null,
      regex: new RegExp(regexPattern),
      defaultMessage: errorMessage,
      // 0 or null: no limit
      maxEntries: Number(maxEntries) > 0 ? Number(maxEntries) : 0,

      get hasMax() {
        return this.maxEntries > 0;
      },

      get isFull() {
        return this.hasMax && this.values.length >= this.maxEntries;
      },

      get counterText() {
        return this.values.length + ' / ' + this.maxEntries;
      },

      maxMessage() {
        return text('inputlist.errMax', 'At most ' + this.maxEntries + ' entries are allowed.', { n: this.maxEntries });
      },

      init() {
        // Validate every existing row up front so errors show immediately
        this.rowErrors = Array(this.values.length).fill('');
        this.rowValid  = Array(this.values.length).fill(false);
        this.rowIds = this.values.map(() => this.nextRowId++);
        this.values.forEach((_, index) => this.setValidity(index));
        this.validateNew();
      },

      validate(value) {
        return this.regex.test((value || '').toString());
      },

      // Updates error/valid state for an existing row
      setValidity(index) {
        const val = (this.values[index] || '').trim();
        if (val === '') {
          this.rowErrors[index] = text('inputlist.errEmpty', 'Value cannot be empty.');
          this.rowValid[index] = false;
        } else if (!this.validate(val)) {
          this.rowErrors[index] = this.defaultMessage;
          this.rowValid[index] = false;
        } else {
          this.rowErrors[index] = '';
          this.rowValid[index] = true;
        }
      },

      validateExisting(index) {
        this.setValidity(index);
      },

      // Validates the pending new-value input without adding it
      validateNew() {
        const val = (this.newValue || '').trim();
        if (val === '') {
          // Initial values above the limit are kept, so the error stays until enough rows are removed
          this.newError = this.hasMax && this.values.length > this.maxEntries ? this.maxMessage() : '';
        } else if (!this.validate(val)) {
          this.newError = this.defaultMessage;
        } else {
          this.newError = '';
        }
      },

      // Adds the new value as a row if it's non-empty, valid, and unique
      add() {
        if (this.isFull) {
          this.newError = this.maxMessage();
          return;
        }
        const trimmed = (this.newValue || '').trim();
        if (trimmed === '') {
          this.newError = text('inputlist.errEmpty', 'Value cannot be empty.');
          return;
        }
        if (!this.validate(trimmed)) {
          this.newError = this.defaultMessage;
          return;
        }
        if (this.values.includes(trimmed)) {
          this.newError = text('inputlist.errDuplicate', 'This value already exists.');
          return;
        }
        this.values.push(trimmed);
        this.rowIds.push(this.nextRowId++);
        this.newValue = '';
        this.newError = '';
        const idx = this.values.length - 1;
        this.rowValid.splice(idx, 0, true);
        this.rowErrors.splice(idx, 0, '');
      },

      remove(index) {
        if (this.reorderMenuId === this.rowIds[index]) this.reorderMenuId = null;
        this.values.splice(index, 1);
        this.rowErrors.splice(index, 1);
        this.rowValid.splice(index, 1);
        this.rowIds.splice(index, 1);
        this.validateNew();
      },

      clearAll() {
        this.reorderMenuId = null;
        this.values = [];
        this.rowErrors = [];
        this.rowValid = [];
        this.rowIds = [];
        this.validateNew();
      },

      clearInput() {
        this.newValue = '';
        this.newError = '';
      },

      moveItem(from, to) {
        if (from < 0 || to < 0 || from >= this.values.length || to >= this.values.length || from === to) return false;
        for (const items of [this.values, this.rowIds, this.rowErrors, this.rowValid]) {
          items.splice(to, 0, items.splice(from, 1)[0]);
        }
        this.reorderAnnouncement = text(
          'simpletable.moved',
          'Moved ' + this.values[to] + ' to position ' + (to + 1) + '.',
          { key: this.values[to], position: to + 1 }
        );
        return true;
      },

      moveBy(index, direction, event) {
        const target = index + direction;
        const handle = event.currentTarget.closest('td').querySelector('[data-reorder-handle]');
        if (this.moveItem(index, target)) {
          this.reorderMenuId = null;
          this.$nextTick(() => handle.focus());
        }
      },

      toggleReorderMenu(index) {
        const id = this.rowIds[index];
        this.reorderMenuId = this.reorderMenuId === id ? null : id;
      },

      closeReorderMenu(index, event) {
        if (this.reorderMenuId !== this.rowIds[index]) return;
        if (event) event.currentTarget.querySelector('[data-reorder-handle]').focus();
        this.reorderMenuId = null;
      },

      sortItem(id, position) {
        this.reorderMenuId = null;
        this.moveItem(this.rowIds.indexOf(id), position);
      }
    }));
  });
}
