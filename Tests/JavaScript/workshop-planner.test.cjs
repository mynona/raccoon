const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');

function loadWorkshopPlannerCore() {
  const windowObj = {};
  const context = {
    window: windowObj,
    document: {
      addEventListener: () => {},
    },
  };
  vm.runInNewContext(
    fs.readFileSync(path.join(__dirname, '../../Public/js/raccoon-workshop-planner.js'), 'utf8'),
    context
  );
  return windowObj.WorkshopPlannerCore;
}

test('COCREATION_PRESETS contains Set the stage, Opportunity Canvas, and User Journey (Group work)', () => {
  const core = loadWorkshopPlannerCore();
  assert.equal(core.COCREATION_PRESETS.length, 3);

  const stage = core.COCREATION_PRESETS[0];
  assert.equal(stage.id, 'set-the-stage');
  assert.equal(stage.title, 'Set the stage');
  assert.equal(
    stage.helperText,
    'What is the goal and what can participants expect as result, why participation matters'
  );
  assert.deepEqual(
    JSON.parse(JSON.stringify(stage.steps.map((s) => ({ title: s.title, minutes: s.minutes })))),
    [
      { title: 'Goal of the workshop', minutes: 1 },
      { title: 'Why did we invite you', minutes: 1 },
      { title: 'Expected outcomes', minutes: 1 },
      { title: 'Agenda of the workshop', minutes: 2 },
      { title: 'How we will work today', minutes: 2 },
      { title: 'Workshop rules', minutes: 2 },
    ]
  );

  const canvas = core.COCREATION_PRESETS[1];
  assert.equal(canvas.id, 'opportunity-canvas');
  assert.equal(canvas.title, 'Opportunity Canvas');
  assert.equal(canvas.helperText, 'Group work: evaluate future opportunities together');
  assert.deepEqual(
    JSON.parse(JSON.stringify(canvas.steps.map((s) => ({ title: s.title, minutes: s.minutes })))),
    [
      { title: 'Introduction to the tool with an example – what is an opportunity canvas', minutes: 5 },
      { title: 'Problem we want to explore', minutes: 5 },
      { title: 'Current situation', minutes: 10 },
      { title: 'Solution assumption', minutes: 10 },
      { title: 'Metrics: how can we measure the adoption of the solution?', minutes: 5 },
    ]
  );

  const journey = core.COCREATION_PRESETS[2];
  assert.equal(journey.id, 'user-journey-group-work');
  assert.equal(journey.title, 'User Journey (Group work)');
  assert.equal(journey.groupSize, 2);
  assert.deepEqual(
    JSON.parse(JSON.stringify(journey.steps.map((s) => ({
      title: s.title,
      minutes: s.minutes,
      perGroup: Boolean(s.perGroup),
      perParticipant: Boolean(s.perParticipant),
    })))),
    [
      { title: 'Introduction to the tool', minutes: 2, perGroup: false, perParticipant: false },
      { title: 'Group work', minutes: 30, perGroup: false, perParticipant: false },
      { title: 'Share results with others', minutes: 5, perGroup: true, perParticipant: false },
      { title: 'Feedback others', minutes: 3, perGroup: false, perParticipant: false },
    ]
  );
});

test('group count and perGroup duration calculation handle even and uneven participant counts', () => {
  const core = loadWorkshopPlannerCore();
  const journey = core.COCREATION_PRESETS[2];

  assert.equal(core.calculateGroupCount(8, 2), 4);
  assert.equal(core.calculateGroupCount(9, 2), 4);
  assert.equal(core.calculateGroupCount(8, 5), 2);
  assert.equal(core.calculateGroupCount(10, 3), 3);
  assert.equal(core.calculateGroupCount(11, 3), 4);
  assert.equal(core.calculateGroupCount(1, 2), 1);

  // 8 participants, groupSize 2 => 4 groups * 5 min = 20 min sharing + 2 + 30 + 3 = 55 min
  assert.equal(core.calculateDuration({ block: journey, participants: 8 }), 55);
  // 9 participants, groupSize 2 => 4 groups (one group has 3) => still 55 min
  assert.equal(core.calculateDuration({ block: journey, participants: 9 }), 55);
  // 9 participants, groupSize 3 => 3 groups * 5 min = 15 min sharing + 35 = 50 min
  assert.equal(core.calculateDuration({ block: { ...journey, groupSize: 3 }, participants: 9 }), 50);
});

test('Lunch break is preserved on import and counted in breaksMinutes', () => {
  const core = loadWorkshopPlannerCore();
  const imported = core.importJSON({
    format: 'onsite',
    participants: 8,
    startTime: '09:00',
    blocks: [
      {
        title: 'Lunch break',
        type: 'lunch',
        category: 'break',
        steps: [{ title: 'Lunch break', minutes: 60, perParticipant: false }],
      },
    ],
  });
  const schedule = core.computeSchedule(imported);
  assert.equal(schedule.breaksMinutes, 60);
  assert.equal(schedule.blocks[0].type, 'lunch');
  assert.equal(schedule.blocks[0].durationMinutes, 60);
});

test('createDefaultWorkshop onsite uses On-site onboarding, Set the stage, Closing the workshop, and Buffer', () => {
  const core = loadWorkshopPlannerCore();
  const workshop = core.createDefaultWorkshop({ format: 'onsite' });

  assert.equal(workshop.blocks.length, 4);

  const [start, stage, closing, buffer] = workshop.blocks;
  assert.equal(start.title, 'On-site onboarding');
  assert.equal(
    start.helperText,
    'Welcome participants, introduction round, make sure everyone has mentally arrived'
  );
  assert.deepEqual(
    JSON.parse(JSON.stringify(start.steps.map((s) => ({ title: s.title, minutes: s.minutes })))),
    [
      { title: 'Arriving – waiting time until everyone has arrived', minutes: 10 },
      { title: 'Welcome address', minutes: 2 },
      { title: 'Introduction round', minutes: 5 },
    ]
  );

  assert.equal(stage.title, 'Set the stage');

  assert.equal(closing.title, 'Closing the workshop');
  assert.deepEqual(
    JSON.parse(JSON.stringify(closing.steps.map((s) => ({ title: s.title, minutes: s.minutes })))),
    [
      { title: 'Recap what we achieved', minutes: 2 },
      { title: 'What happens next', minutes: 3 },
      { title: 'Ask for feedback', minutes: 5 },
    ]
  );

  assert.equal(buffer.title, 'Buffer');
  assert.equal(buffer.category, 'buffer');
});

test('createDefaultWorkshop remote uses Remote onboarding with expected steps and helper text', () => {
  const core = loadWorkshopPlannerCore();
  const workshop = core.createDefaultWorkshop({ format: 'remote' });

  const [start] = workshop.blocks;
  assert.equal(start.title, 'Remote onboarding');
  assert.equal(
    start.helperText,
    'Welcome participants, make sure everyone has access to the tools, tool onboarding'
  );
  assert.deepEqual(
    JSON.parse(JSON.stringify(start.steps.map((s) => ({ title: s.title, minutes: s.minutes })))),
    [
      { title: 'Arriving – waiting time until everyone has arrived', minutes: 2 },
      { title: 'Welcome address', minutes: 2 },
      { title: 'Introduction round', minutes: 5 },
      { title: 'Onboarding to the digital tool', minutes: 10 },
    ]
  );
});
