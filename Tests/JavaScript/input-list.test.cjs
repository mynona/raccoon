const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');

function createList(values) {
  let factory;
  const context = {
    window: {},
    document: { addEventListener: (_, callback) => callback() },
    Alpine: { data: (_, value) => { factory = value; } },
  };
  vm.runInNewContext(
    fs.readFileSync(path.join(__dirname, '../../Public/js/raccoon-input-list.js'), 'utf8'),
    context
  );
  const list = factory(values, '^valid$', 'Invalid');
  list.init();
  return list;
}

test('moving rows preserves values, identities and validation state', () => {
  const list = createList(['valid', 'invalid', 'valid']);
  const originalIds = Array.from(list.rowIds);
  list.sortItem(originalIds[1], 0);
  assert.deepEqual(Array.from(list.values), ['invalid', 'valid', 'valid']);
  assert.deepEqual(Array.from(list.rowIds), [originalIds[1], originalIds[0], originalIds[2]]);
  assert.deepEqual(Array.from(list.rowValid), [false, true, true]);
  assert.deepEqual(Array.from(list.rowErrors), ['Invalid', '', '']);
  assert.equal(list.reorderAnnouncement, 'Moved invalid to position 1.');
  assert.equal(list.moveItem(0, -1), false);
  assert.equal(list.moveItem(-1, 0), false);
  assert.equal(list.moveItem(0, 3), false);
});

test('row identities remain unique after removing, adding and clearing', () => {
  const list = createList(['valid', 'invalid']);
  const removedId = list.rowIds[0];
  list.remove(0);
  list.newValue = 'valid';
  list.add();
  assert.notEqual(list.rowIds[1], removedId);
  list.clearAll();
  list.newValue = 'valid';
  list.add();
  assert.equal(list.rowIds.length, 1);
  assert.notEqual(list.rowIds[0], removedId);
});

test('menu moves the selected row and returns focus to its handle', () => {
  const list = createList(['valid', 'invalid']);
  let focused = false;
  const handle = { focus() { focused = true; } };
  const event = { currentTarget: { closest() { return { querySelector() { return handle; } }; } } };
  list.$nextTick = callback => callback();
  list.toggleReorderMenu(1);
  assert.equal(list.reorderMenuId, list.rowIds[1]);
  list.closeReorderMenu(0);
  assert.equal(list.reorderMenuId, list.rowIds[1]);
  list.moveBy(1, -1, event);
  assert.deepEqual(Array.from(list.values), ['invalid', 'valid']);
  assert.equal(list.reorderMenuId, null);
  assert.equal(focused, true);
});
