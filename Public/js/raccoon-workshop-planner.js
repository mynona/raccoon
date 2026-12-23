// V1.0

/* WorkshopPlannerCore: reusable, MCP-ready workshop planning tool + Alpine lightbox wrapper. */

// Guard against double registration if the script is included twice
if (!window.__workshopPlannerLoaded) {
    window.__workshopPlannerLoaded = true;

(function (global) {
    'use strict';

    const DAY_START_MINUTES = 7 * 60;  // 07:00
    const DAY_END_MINUTES = 19 * 60;   // 19:00
    const SNAP_MINUTES = 15;
    const DURATION_STEP_MINUTES = 5;

    const COCREATION_PRESETS = [
        {
            id: 'set-the-stage',
            title: 'Set the stage',
            tag: 'Start',
            helperText: 'What is the goal and what can participants expect as result, why participation matters',
            steps: [
                {
                    title: 'Goal of the workshop',
                    minutes: 1,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Why did we invite you',
                    minutes: 1,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Expected outcomes',
                    minutes: 1,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Agenda of the workshop',
                    minutes: 2,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'How we will work today',
                    minutes: 2,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Workshop rules',
                    minutes: 2,
                    perParticipant: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'opportunity-canvas',
            title: 'Opportunity Canvas',
            helperText: 'Group work: evaluate future opportunities together',
            steps: [
                {
                    title: 'Introduction to the tool with an example – what is an opportunity canvas',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Problem we want to explore',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Current situation',
                    minutes: 10,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Solution assumption',
                    minutes: 10,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Metrics: how can we measure the adoption of the solution?',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'user-journey-group-work',
            title: 'User Journey (Group work)',
            helperText: 'Group work: map and share user journeys together.',
            groupSize: 2,
            steps: [
                {
                    title: 'Introduction to the tool',
                    minutes: 2,
                    perParticipant: false,
                    perGroup: false,
                    helperText: '',
                },
                {
                    title: 'Group work',
                    minutes: 30,
                    perParticipant: false,
                    perGroup: false,
                    helperText: '',
                },
                {
                    title: 'Share results with others',
                    minutes: 5,
                    perParticipant: false,
                    perGroup: true,
                    helperText: '',
                },
                {
                    title: 'Feedback others or voting',
                    minutes: 3,
                    perParticipant: false,
                    perGroup: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'alone-together',
            title: 'Alone Together',
            helperText: 'The [alone together](https://www.raumnebenan.de/reader/toolbox/alone-together/) method allows participants to reflect first on their own ideas when they brainstorm (alone) and later they share it with the whole group (together). Instructions: Please write every idea on a separate post-it. Use capital letters that everyone can read your handwriting. Think how … benefits …',
            steps: [
                {
                    title: 'Introduction',
                    minutes: 2,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Brainstorming',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Sharing',
                    minutes: 2,
                    perParticipant: true,
                    helperText: '',
                },
                {
                    title: 'Clustering',
                    minutes: 3,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Dot voting on the ideas',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'presentation',
            title: 'Presentation',
            helperText: '',
            steps: [
                {
                    title: 'Presentation',
                    minutes: 25,
                    perParticipant: false,
                    helperText: 'Generic presentation',
                },
                {
                    title: 'Q+A',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'warm-up',
            title: 'Warm up',
            helperText: 'Short icebreaker to energize participants, build trust, and get everyone talking before diving into the main work.',
            steps: [
                {
                    title: 'Warm up',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'rapid-prototyping',
            title: 'Rapid prototyping',
            helperText: 'Turn abstract ideas into rough, tangible sketches or low-fidelity prototypes quickly so everyone can react to concrete concepts, spot gaps early, and refine the direction.',
            steps: [
                {
                    title: 'Introduction',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Sketching / Prototyping',
                    minutes: 20,
                    perParticipant: false,
                    helperText: '',
                },
                {
                    title: 'Sharing',
                    minutes: 5,
                    perParticipant: true,
                    helperText: '',
                },
                {
                    title: 'Feedback or voting',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'energizer-or-ice-breaker',
            title: 'Energizer or Ice breaker',
            helperText: 'Quick, playful activity to boost energy, help participants connect, and reset focus after breaks or between intensive working sessions.',
            steps: [
                {
                    title: 'Energizer or Ice breaker',
                    minutes: 5,
                    perParticipant: false,
                    helperText: '',
                },
            ],
        },
        {
            id: 'six-three-five',
            title: '6-3-5',
            helperText: 'The [6-3-5](https://www.raumnebenan.de/reader/toolbox/six-three-five/) method is a structured brainstorming technique where six participants generate three ideas per round and pass them five times, leading to about 108 collaboratively refined ideas in just 25 minutes.',
            steps: [
                {
                    title: 'Setup',
                    minutes: 2,
                    perParticipant: false,
                    helperText: 'Write the problem on the top of the worksheet and provide each of the six participants with a worksheet divided into three columns and six rows.',
                },
                {
                    title: 'Round 1',
                    minutes: 2,
                    perParticipant: false,
                    helperText: 'Each participant writes three ideas in the top row.',
                },
                {
                    title: 'Round 2 – Pass & Build',
                    minutes: 2,
                    perParticipant: false,
                    helperText: 'Pass the sheet to the person on your right, read the ideas, and add three new or improved ideas in the next row.',
                },
                {
                    title: 'Round 3 – Pass & Build',
                    minutes: 2,
                    perParticipant: false,
                    helperText: 'Pass the sheet to the right and add three new or improved ideas in the next row.',
                },
                {
                    title: 'Round 4 – Pass & Build',
                    minutes: 2,
                    perParticipant: false,
                    helperText: 'Pass the sheet to the right and add three new or improved ideas in the next row.',
                },
                {
                    title: 'Round 5 – Pass & Build',
                    minutes: 2,
                    perParticipant: false,
                    helperText: 'Pass the sheet to the right and add three new or improved ideas in the final row.',
                },
            ],
        },
    ];

    function cloneSteps(steps) {
        return (steps || []).map((s) => ({
            id: s.id || makeId('step'),
            title: s.title || 'Step',
            minutes: Math.max(1, parseInt(s.minutes, 10) || 5),
            perParticipant: Boolean(s.perParticipant),
            perGroup: Boolean(s.perGroup),
            helperText: typeof s.helperText === 'string' ? s.helperText : '',
        }));
    }

    function clampStartMinutes(minutes, totalDurationMinutes) {
        const snapped = Math.round(minutes / SNAP_MINUTES) * SNAP_MINUTES;
        const maxStart = Math.max(DAY_START_MINUTES, DAY_END_MINUTES - Math.max(SNAP_MINUTES, totalDurationMinutes || 0));
        return Math.min(Math.max(snapped, DAY_START_MINUTES), maxStart);
    }

    function formatTime(totalMinutes) {
        const clamped = Math.max(0, Math.min(24 * 60, Math.round(totalMinutes)));
        const h = Math.floor(clamped / 60);
        const m = clamped % 60;
        return String(h).padStart(2, '0') + ':' + String(m).padStart(2, '0');
    }

    function parseTimeToMinutes(hhmm) {
        if (typeof hhmm !== 'string') return 9 * 60;
        const parts = hhmm.split(':');
        if (parts.length !== 2) return 9 * 60;
        const h = parseInt(parts[0], 10);
        const m = parseInt(parts[1], 10);
        if (Number.isNaN(h) || Number.isNaN(m)) return 9 * 60;
        return h * 60 + m;
    }

    function makeId(prefix) {
        return prefix + '-' + Math.random().toString(36).slice(2, 9);
    }

    function proposedStartBlocks(format) {
        if (format === 'remote') {
            return [
                {
                    id: makeId('start'),
                    title: 'Remote onboarding',
                    type: 'start',
                    category: 'edge',
                    helperText: 'Welcome participants, make sure everyone has access to the tools, tool onboarding',
                    steps: cloneSteps([
                        {
                            title: 'Arriving – waiting time until everyone has arrived',
                            minutes: 2,
                            perParticipant: false,
                            helperText: '',
                        },
                        {
                            title: 'Welcome address',
                            minutes: 2,
                            perParticipant: false,
                            helperText: '',
                        },
                        {
                            title: 'Introduction round',
                            minutes: 5,
                            perParticipant: false,
                            helperText: '',
                        },
                        {
                            title: 'Onboarding to the digital tool',
                            minutes: 10,
                            perParticipant: false,
                            helperText: '',
                        },
                    ]),
                },
            ];
        }
        return [
            {
                id: makeId('start'),
                title: 'On-site onboarding',
                type: 'start',
                category: 'edge',
                helperText: 'Welcome participants, introduction round, make sure everyone has mentally arrived',
                steps: cloneSteps([
                    {
                        title: 'Arriving – waiting time until everyone has arrived',
                        minutes: 10,
                        perParticipant: false,
                        helperText: '',
                    },
                    {
                        title: 'Welcome address',
                        minutes: 2,
                        perParticipant: false,
                        helperText: '',
                    },
                    {
                        title: 'Introduction round',
                        minutes: 5,
                        perParticipant: false,
                        helperText: '',
                    },
                ]),
            },
        ];
    }

    function proposedEndBlocks() {
        return [
            {
                id: makeId('end'),
                title: 'Closing the workshop',
                type: 'end',
                category: 'edge',
                helperText: 'Recap what was achieved, clarify what happens next with the results and when, and gather participant feedback.',
                steps: cloneSteps([
                    {
                        title: 'Recap what we achieved',
                        minutes: 2,
                        perParticipant: false,
                        helperText: '',
                    },
                    {
                        title: 'What happens next',
                        minutes: 3,
                        perParticipant: false,
                        helperText: '',
                    },
                    {
                        title: 'Ask for feedback',
                        minutes: 5,
                        perParticipant: false,
                        helperText: '',
                    },
                ]),
            },
            {
                id: makeId('end'),
                title: 'Buffer',
                type: 'end',
                category: 'buffer',
                helperText: 'Dedicated time buffer (~10% of working time) to absorb overruns and keep the workshop on schedule without rushing closing.',
                steps: cloneSteps([
                    {
                        title: 'End-of-day buffer',
                        minutes: 15,
                        perParticipant: false,
                        helperText: 'Nobody minds ending a little early, but people dislike running late.',
                    },
                ]),
            },
        ];
    }

    function createDefaultWorkshop(opts = {}) {
        const format = opts.format === 'remote' ? 'remote' : 'onsite';
        const participants = Math.max(1, parseInt(opts.participants, 10) || 8);
        const startMinutes = typeof opts.startMinutes === 'number'
            ? opts.startMinutes
            : parseTimeToMinutes(opts.startTime || '09:00');

        const preset = COCREATION_PRESETS.find((p) => p.id === 'set-the-stage') || COCREATION_PRESETS[0];
        const stageBlock = {
            id: makeId('act'),
            title: preset.title,
            type: 'co-creation',
            category: 'work',
            helperText: preset.helperText || '',
            steps: cloneSteps(preset.steps),
        };
        if (typeof preset.tag === 'string' && preset.tag) {
            stageBlock.tag = preset.tag;
        }
        const blocks = [
            ...proposedStartBlocks(format),
            stageBlock,
            ...proposedEndBlocks(),
        ];

        const totalDuration = blocks.reduce((sum, b) => sum + calculateDuration({ block: b, participants }), 0);

        return {
            format,
            participants,
            startMinutes: clampStartMinutes(startMinutes, totalDuration),
            blocks,
        };
    }

    function calculateGroupCount(participants, groupSize) {
        const p = Math.max(1, parseInt(participants, 10) || 1);
        const g = Math.max(2, parseInt(groupSize, 10) || 2);
        const fullGroups = Math.floor(p / g);
        if (fullGroups === 0) return 1;
        const remainder = p % g;
        return remainder > 1 ? fullGroups + 1 : fullGroups;
    }

    function calculateStepMinutes(step, participants, groupSize) {
        const base = Math.max(1, parseInt(step && step.minutes, 10) || 1);
        if (step && step.perGroup) {
            return base * calculateGroupCount(participants, groupSize);
        }
        return step && step.perParticipant ? base * Math.max(1, participants) : base;
    }

    function roundUpTo5Minutes(minutes) {
        return Math.max(DURATION_STEP_MINUTES, Math.ceil(minutes / DURATION_STEP_MINUTES) * DURATION_STEP_MINUTES);
    }

    function calculateDuration({ block, participants }) {
        if (block && Array.isArray(block.steps) && block.steps.length > 0) {
            const groupSize = block.groupSize || 2;
            const raw = block.steps.reduce((sum, step) => sum + calculateStepMinutes(step, participants, groupSize), 0);
            return block.roundUpTo5 !== false ? roundUpTo5Minutes(raw) : raw;
        }
        const fallback = (block && block.durationMinutes) || DURATION_STEP_MINUTES;
        return block && block.roundUpTo5 !== false
            ? roundUpTo5Minutes(fallback)
            : Math.max(1, fallback);
    }

    function computeSchedule(state) {
        let cursor = state.startMinutes;
        const scheduled = state.blocks.map((block) => {
            const duration = calculateDuration({ block, participants: state.participants });
            const start = cursor;
            const end = cursor + duration;
            cursor = end;
            return {
                ...block,
                durationMinutes: duration,
                startMinutes: start,
                endMinutes: end,
                startTime: formatTime(start),
                endTime: formatTime(end),
            };
        });
        const totalDurationMinutes = cursor - state.startMinutes;
        const coreWorkshopMinutes = scheduled
            .filter((b) => b.category === 'work')
            .reduce((sum, b) => sum + b.durationMinutes, 0);
        const breaksMinutes = scheduled
            .filter((b) => b.type === 'break' || b.type === 'lunch' || b.category === 'break' || b.category === 'pause')
            .reduce((sum, b) => sum + b.durationMinutes, 0);
        const bufferMinutes = scheduled
            .filter((b) => b.category === 'buffer')
            .reduce((sum, b) => sum + b.durationMinutes, 0);
        return {
            startMinutes: state.startMinutes,
            endMinutes: cursor,
            startTime: formatTime(state.startMinutes),
            endTime: formatTime(cursor),
            totalDurationMinutes,
            coreWorkshopMinutes,
            breaksMinutes,
            bufferMinutes,
            exceedsDayEnd: cursor > DAY_END_MINUTES,
            blocks: scheduled,
        };
    }

    function formatSummaryReadout(startTime, endTime, totalDurationMinutes, coreWorkshopMinutes, breaksMinutes, bufferMinutes) {
        return `${startTime} – ${endTime} (${totalDurationMinutes} min) | Core workshop: ${coreWorkshopMinutes} min | Breaks: ${breaksMinutes} min | Buffer: ${bufferMinutes} min`;
    }

    function buildExportPayload(state) {
        const schedule = computeSchedule(state);
        return {
            version: '1.0',
            format: state.format,
            participants: state.participants,
            dayBounds: { start: '07:00', end: '19:00', incrementMinutes: SNAP_MINUTES },
            startTime: schedule.startTime,
            endTime: schedule.endTime,
            totalDurationMinutes: schedule.totalDurationMinutes,
            blocks: schedule.blocks.map((b) => {
                const exported = {
                    id: b.id,
                    title: b.title,
                    type: b.type,
                    category: b.category,
                    helperText: typeof b.helperText === 'string' ? b.helperText : '',
                    startTime: b.startTime,
                    endTime: b.endTime,
                    durationMinutes: b.durationMinutes,
                    roundUpTo5: b.roundUpTo5 !== false,
                    steps: (b.steps || []).map((s) => ({
                        id: s.id,
                        title: s.title,
                        minutes: s.minutes,
                        perParticipant: Boolean(s.perParticipant),
                        perGroup: Boolean(s.perGroup),
                        helperText: typeof s.helperText === 'string' ? s.helperText : '',
                        calculatedMinutes: calculateStepMinutes(s, state.participants, b.groupSize || 2),
                    })),
                };
                if (typeof b.groupSize === 'number') {
                    exported.groupSize = b.groupSize;
                }
                if (typeof b.tag === 'string' && b.tag) {
                    exported.tag = b.tag;
                }
                return exported;
            }),
        };
    }

    function escapeMarkdownCell(str) {
        return String(str || '').replace(/\|/g, '\\|').replace(/\r?\n/g, ' ');
    }

    function buildMarkdownTable(state) {
        const schedule = computeSchedule(state);
        const lines = [
            '| Time | Activity | Details | Duration |',
            '| --- | --- | --- | --- |',
        ];
        for (const b of schedule.blocks) {
            const details = (b.steps || [])
                .map((s) => `${s.title} (${calculateStepMinutes(s, state.participants, b.groupSize || 2)} min)`)
                .join(', ');
            lines.push(
                `| ${b.startTime} | ${escapeMarkdownCell(b.title)} | ${escapeMarkdownCell(details)} | ${b.durationMinutes} min |`
            );
        }
        lines.push(`| ~${schedule.endTime} | Workshop End | | |`);
        return lines.join('\n') + '\n';
    }

    function keepEndBuffersLast(blocks) {
        const endBuffers = blocks.filter((b) => b.type === 'end' && b.category === 'buffer');
        if (endBuffers.length === 0) return blocks;
        return [...blocks.filter((b) => !(b.type === 'end' && b.category === 'buffer')), ...endBuffers];
    }

    function importJSON(payload) {
        const data = typeof payload === 'string' ? JSON.parse(payload) : payload;
        if (!data || typeof data !== 'object' || !Array.isArray(data.blocks) || data.blocks.length === 0) {
            throw new Error('Invalid workshop JSON: missing blocks.');
        }

        const format = data.format === 'remote' ? 'remote' : 'onsite';
        const participants = Math.max(1, parseInt(data.participants, 10) || 8);
        const startMinutes = typeof data.startTime === 'string'
            ? parseTimeToMinutes(data.startTime)
            : 9 * 60;

        const blocks = data.blocks.map((b) => {
            const rawTitle = typeof b.title === 'string' && b.title.trim() ? b.title.trim() : 'Activity';
            const title = rawTitle === 'Closing, recap & feedback' ? 'Closing' : rawTitle;
            const type = ['start', 'co-creation', 'end', 'break', 'lunch', 'buffer'].includes(b.type) ? b.type : 'co-creation';
            const category = ['edge', 'work', 'buffer', 'break'].includes(b.category)
                ? b.category
                : (type === 'co-creation' ? 'work' : (type === 'break' || type === 'lunch') ? 'break' : 'edge');

            let steps;
            if (Array.isArray(b.steps) && b.steps.length > 0) {
                steps = cloneSteps(b.steps);
            } else {
                const fallbackMin = Math.max(1, parseInt(b.durationMinutes, 10) || 15);
                steps = cloneSteps([{ title, minutes: fallbackMin, perParticipant: false }]);
            }

            const importedBlock = {
                id: typeof b.id === 'string' && b.id ? b.id : makeId('act'),
                title,
                type,
                category,
                helperText: typeof b.helperText === 'string' ? b.helperText : '',
                roundUpTo5: b.roundUpTo5 !== false,
                steps,
            };
            const parsedGroupSize = parseInt(b.groupSize, 10);
            if ([2, 3, 4, 5].includes(parsedGroupSize)) {
                importedBlock.groupSize = parsedGroupSize;
            } else if (steps.some((s) => s.perGroup)) {
                importedBlock.groupSize = 2;
            }
            if (typeof b.tag === 'string' && b.tag.trim()) {
                importedBlock.tag = b.tag.trim();
            }
            return importedBlock;
        });

        const orderedBlocks = keepEndBuffersLast(blocks);

        const totalDuration = orderedBlocks.reduce((sum, b) => sum + calculateDuration({ block: b, participants }), 0);

        return {
            format,
            participants,
            startMinutes: clampStartMinutes(startMinutes, totalDuration),
            blocks: orderedBlocks,
        };
    }

    function escapeHtml(str) {
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function stripMarkdownLinks(str) {
        return String(str).replace(/\[([^\]]+)\]\((https?:\/\/[^\s)]+)\)/g, '$1');
    }

    function renderHelperTextHtml(str) {
        const text = String(str || '');
        const linkRegex = /\[([^\]]+)\]\((https?:\/\/[^\s)]+)\)/g;
        let result = '';
        let lastIndex = 0;
        let match;
        while ((match = linkRegex.exec(text)) !== null) {
            result += escapeHtml(text.slice(lastIndex, match.index));
            result += `<a href="${escapeHtml(match[2])}" target="_blank" rel="noopener noreferrer" class="underline hover:no-underline text-primary">${escapeHtml(match[1])}</a>`;
            lastIndex = linkRegex.lastIndex;
        }
        result += escapeHtml(text.slice(lastIndex));
        return result;
    }

    const RWP_CLASSES = {
        fieldContainer: 'relative rounded-md border-1 border-on-surface px-3 pb-1.5 pt-2.5 bg-surface print:bg-white hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md',
        fieldLabel: 'block text-xs font-medium tracking-wide text-on-surface print:text-print',
        inputReset: 'block w-full p-0 text-sm leading-6 font-sans text-on-surface-bright print:text-print placeholder:text-on-surface-dim print:placeholder:text-print shadow-none ring-0 border-0 focus:ring-0 focus:outline-hidden focus-within:outline-hidden focus-visible:outline-hidden bg-transparent',
        dropdownTrigger: 'flex items-center justify-between w-full p-0 text-sm leading-6 text-left transition-colors bg-transparent focus:outline-none cursor-pointer text-on-surface-bright print:text-print gap-2',
        dropdownPanel: 'absolute left-0 mt-2 min-w-full w-max max-h-60 overflow-y-auto z-50 p-2 flex flex-col gap-3 border shadow-md rounded-md bg-surface print:bg-white border-on-surface',
        dropdownItem: 'flex items-center justify-between gap-3 w-full px-3 py-1 text-left transition-colors cursor-pointer rounded-md font-sans whitespace-nowrap text-sm text-on-surface print:text-print hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md hover:!no-underline focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md focus:!no-underline',
        btnPrimary: 'cursor-pointer font-sans font-medium text-base px-4 py-1.5 transition text-on-primary print:text-print bg-primary print:bg-white rounded-md border border-primary print:border-print focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md focus:!no-underline hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md hover:!no-underline',
        btnSecondary: 'cursor-pointer font-sans font-medium text-base px-4 py-1.5 transition text-on-secondary print:text-print bg-secondary print:bg-white rounded-md border border-on-secondary print:border-print focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md focus:!no-underline hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md hover:!no-underline',
        btnSecondarySmall: 'cursor-pointer font-sans font-medium text-sm px-3 py-1 transition text-on-secondary print:text-print bg-secondary print:bg-white rounded-md border border-on-secondary print:border-print focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md focus:!no-underline hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md hover:!no-underline',
        btnPrimarySmall: 'cursor-pointer font-sans font-medium text-sm px-3 py-1 transition text-on-primary print:text-print bg-primary print:bg-white rounded-md border border-primary print:border-print focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md focus:!no-underline hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md hover:!no-underline',
        btnIcon: 'cursor-pointer font-sans font-medium text-base p-1.5 text-on-icon print:text-print bg-icon print:bg-white rounded-md border-0 focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md focus:!no-underline hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md hover:!no-underline',
        dragHandle: 'cursor-pointer font-sans font-medium text-base p-1.5 text-on-icon print:text-print bg-icon print:bg-white rounded-md border-0 focus:outline-none focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring focus-within:rounded-md hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring hover:rounded-md inline-flex items-center justify-center !cursor-grab touch-none size-10',
        checkbox: 'text-primary-dim check-input accent-white dark:accent-black disabled:text-on-disabled print:text-print rounded-xs border-1 border-on-surface cursor-pointer focus:outline-none focus-within:ring-2 focus-within:ring-offset-2 ring-offset-white dark:ring-offset-black focus-within:ring-focusring hover:ring-2 hover:ring-offset-2 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring',
        checkboxLabel: 'font-normal text-sm leading-6 text-on-surface print:text-print cursor-pointer select-none',
    };

    const CHEVRON_DOWN_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="14" height="14" aria-hidden="true" style="flex-shrink:0"><path fill-rule="evenodd" d="M1.646 4.646a.5.5 0 0 1 .708 0L8 10.293l5.646-5.647a.5.5 0 0 1 .708.708l-6 6a.5.5 0 0 1-.708 0l-6-6a.5.5 0 0 1 0-.708"/></svg>';
    const CHECK_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="14" height="14" aria-hidden="true" style="flex-shrink:0"><path d="M10.97 4.97a.75.75 0 0 1 1.07 1.05l-3.99 4.99a.75.75 0 0 1-1.08.02L4.324 8.384a.75.75 0 1 1 1.06-1.06l2.094 2.093 3.473-4.425z"/></svg>';
    const X_LG_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="16" height="16" role="presentation" aria-hidden="true" style="flex-shrink:0"><path d="M2.146 2.854a.5.5 0 1 1 .708-.708L8 7.293l5.146-5.147a.5.5 0 0 1 .708.708L8.707 8l5.147 5.146a.5.5 0 0 1-.708.708L8 8.707l-5.146 5.147a.5.5 0 0 1-.708-.708L7.293 8z"/></svg>';
    const GRIP_VERTICAL_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="16" height="16" role="presentation" aria-hidden="true" style="flex-shrink:0"><path d="M7 2a1 1 0 1 1-2 0 1 1 0 0 1 2 0m3 0a1 1 0 1 1-2 0 1 1 0 0 1 2 0M7 5a1 1 0 1 1-2 0 1 1 0 0 1 2 0m3 0a1 1 0 1 1-2 0 1 1 0 0 1 2 0M7 8a1 1 0 1 1-2 0 1 1 0 0 1 2 0m3 0a1 1 0 1 1-2 0 1 1 0 0 1 2 0m-3 3a1 1 0 1 1-2 0 1 1 0 0 1 2 0m3 0a1 1 0 1 1-2 0 1 1 0 0 1 2 0m-3 3a1 1 0 1 1-2 0 1 1 0 0 1 2 0m3 0a1 1 0 1 1-2 0 1 1 0 0 1 2 0"/></svg>';
    const TRASH_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="16" height="16" role="presentation" aria-hidden="true" style="flex-shrink:0"><path d="M6.5 1h3a.5.5 0 0 1 .5.5v1H6v-1a.5.5 0 0 1 .5-.5M11 2.5v-1A1.5 1.5 0 0 0 9.5 0h-3A1.5 1.5 0 0 0 5 1.5v1H1.5a.5.5 0 0 0 0 1h.538l.853 10.66A2 2 0 0 0 4.885 16h6.23a2 2 0 0 0 1.994-1.84l.853-10.66h.538a.5.5 0 0 0 0-1zm1.958 1-.846 10.58a1 1 0 0 1-.997.92h-6.23a1 1 0 0 1-.997-.92L3.042 3.5zm-7.487 1a.5.5 0 0 1 .528.47l.5 8.5a.5.5 0 0 1-.998.06L5 5.03a.5.5 0 0 1 .47-.53Zm5.058 0a.5.5 0 0 1 .47.53l-.5 8.5a.5.5 0 1 1-.998-.06l.5-8.5a.5.5 0 0 1 .528-.47M8 4.5a.5.5 0 0 1 .5.5v8.5a.5.5 0 0 1-1 0V5a.5.5 0 0 1 .5-.5"/></svg>';
    const PLUS_CIRCLE_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="16" height="16" role="presentation" aria-hidden="true" style="flex-shrink:0"><path d="M8 15A7 7 0 1 1 8 1a7 7 0 0 1 0 14m0 1A8 8 0 1 0 8 0a8 8 0 0 0 0 16"/><path d="M8 4a.5.5 0 0 1 .5.5v3h3a.5.5 0 0 1 0 1h-3v3a.5.5 0 0 1-1 0v-3h-3a.5.5 0 0 1 0-1h3v-3A.5.5 0 0 1 8 4"/></svg>';
    const ARROW_UP_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="14" height="14" role="presentation" aria-hidden="true" style="flex-shrink:0"><path fill-rule="evenodd" d="M8 15a.5.5 0 0 0 .5-.5V2.707l3.146 3.147a.5.5 0 0 0 .708-.708l-4-4a.5.5 0 0 0-.708 0l-4 4a.5.5 0 1 0 .708.708L7.5 2.707V14.5a.5.5 0 0 0 .5.5"/></svg>';
    const ARROW_DOWN_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="14" height="14" role="presentation" aria-hidden="true" style="flex-shrink:0"><path fill-rule="evenodd" d="M8 1a.5.5 0 0 1 .5.5v11.793l3.146-3.147a.5.5 0 0 1 .708.708l-4 4a.5.5 0 0 1-.708 0l-4-4a.5.5 0 0 1 .708-.708L7.5 13.293V1.5A.5.5 0 0 1 8 1"/></svg>';
    const ARROW_BAR_UP_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="14" height="14" role="presentation" aria-hidden="true" style="flex-shrink:0"><path fill-rule="evenodd" d="M8 10a.5.5 0 0 0 .5-.5V3.707l2.146 2.147a.5.5 0 0 0 .708-.708l-3-3a.5.5 0 0 0-.708 0l-3 3a.5.5 0 1 0 .708.708L7.5 3.707V9.5a.5.5 0 0 0 .5.5m-7 2.5a.5.5 0 0 1 .5-.5h13a.5.5 0 0 1 0 1h-13a.5.5 0 0 1-.5-.5"/></svg>';
    const ARROW_BAR_DOWN_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="14" height="14" role="presentation" aria-hidden="true" style="flex-shrink:0"><path fill-rule="evenodd" d="M1 3.5a.5.5 0 0 1 .5-.5h13a.5.5 0 0 1 0 1h-13a.5.5 0 0 1-.5-.5M8 6a.5.5 0 0 1 .5.5v5.793l2.146-2.147a.5.5 0 0 1 .708.708l-3 3a.5.5 0 0 1-.708 0l-3-3a.5.5 0 0 1 .708-.708L7.5 12.293V6.5A.5.5 0 0 1 8 6"/></svg>';
    const QUESTION_CIRCLE_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="16" height="16" role="presentation" aria-hidden="true" style="flex-shrink:0"><path d="M8 15A7 7 0 1 1 8 1a7 7 0 0 1 0 14m0 1A8 8 0 1 0 8 0a8 8 0 0 0 0 16"/><path d="M5.255 5.786a.237.237 0 0 0 .241.247h.825c.138 0 .248-.113.266-.25.09-.656.54-1.134 1.342-1.134.686 0 1.314.343 1.314 1.168 0 .635-.374.927-.965 1.371-.673.489-1.206 1.06-1.168 1.987l.003.217a.25.25 0 0 0 .25.246h.811a.25.25 0 0 0 .25-.25v-.105c0-.718.273-.927 1.01-1.486.609-.463 1.244-.977 1.244-2.056 0-1.511-1.276-2.241-2.673-2.241-1.267 0-2.655.59-2.75 2.286m1.557 5.763c0 .533.425.927 1.01.927.609 0 1.028-.394 1.028-.927 0-.552-.42-.94-1.029-.94-.584 0-1.009.388-1.009.94"/></svg>';
    const EXCLAMATION_CIRCLE_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="20" height="20" role="presentation" aria-hidden="true" style="flex-shrink:0"><path d="M8 15A7 7 0 1 1 8 1a7 7 0 0 1 0 14m0 1A8 8 0 1 0 8 0a8 8 0 0 0 0 16"/><path d="M7.002 11a1 1 0 1 1 2 0 1 1 0 0 1-2 0M7.1 4.995a.905.905 0 1 1 1.8 0l-.35 3.507a.552.552 0 0 1-1.1 0z"/></svg>';
    const CHECK_CIRCLE_SVG = '<svg viewBox="0 0 16 16" fill="currentColor" width="20" height="20" role="presentation" aria-hidden="true" style="flex-shrink:0"><path d="M8 15A7 7 0 1 1 8 1a7 7 0 0 1 0 14m0 1A8 8 0 1 0 8 0a8 8 0 0 0 0 16"/><path d="m10.97 4.97-.02.022-3.473 4.425-2.093-2.094a.75.75 0 0 0-1.06 1.06L6.97 11.03a.75.75 0 0 0 1.079-.02l3.992-4.99a.75.75 0 0 0-1.071-1.05"/></svg>';

    const BREAK_HELPER_TEXT = 'Scheduled pause so participants can recharge between work chunks (recommended 10–15 min after 60–90 minutes of focused work).';
    const LUNCH_BREAK_HELPER_TEXT = 'Scheduled lunch break so participants can eat, step away, and recharge for the afternoon.';
    const BUFFER_HELPER_TEXT = 'Dedicated time buffer (~10% of working time) to absorb overruns and keep the workshop on schedule without rushing closing.';

    function describeBlock(block) {
        if (!block) return '';
        if (typeof block.helperText === 'string' && block.helperText.trim()) {
            return block.helperText.trim();
        }
        const title = (block.title || '').toLowerCase();
        if (title.includes('on-site')) {
            return 'Welcome participants, introduction round, make sure everyone has mentally arrived';
        }
        if (title.includes('remote')) {
            return 'Welcome participants, make sure everyone has access to the tools, tool onboarding';
        }
        if (title.includes('set the stage')) {
            return 'What is the goal and what can participants expect as result, why participation matters';
        }
        if (title.includes('opportunity canvas')) {
            return 'Group work: evaluate future opportunities together';
        }
        if (title.includes('brainstorm')) {
            return 'Generate ideas individually first, then share and cluster them with the group, and prioritize the strongest options via voting.';
        }
        if (title.includes('group work')) {
            return 'Split into small groups to work on a focused task, then present results back to the whole group and collect structured feedback.';
        }
        if (title.includes('matrix')) {
            return 'Evaluate and position ideas or opportunities on an impact/effort matrix, then challenge and refine placements together.';
        }
        if (title.includes('prototyping')) {
            return 'Build quick, tangible prototypes to make ideas concrete and testable before committing to full implementation.';
        }
        if (title.includes('commitment')) {
            return 'Summarize key outcomes, prioritize concrete actions, and agree on owners, next steps, and timelines.';
        }
        if (block.category === 'break' || title === 'break') {
            return 'Scheduled pause so participants can recharge between work chunks (recommended after 60–90 minutes of focused work).';
        }
        if (block.category === 'buffer' || title === 'buffer') {
            return 'Dedicated time buffer to absorb overruns and keep the workshop on schedule without rushing closing.';
        }
        if (block.type === 'end' || title.includes('closing')) {
            return 'Recap what was achieved, clarify what happens next with the results, and gather participant feedback.';
        }
        return 'Co-creation activity where participants collaborate toward a shared outcome. Adjust the title and steps to fit your workshop flow.';
    }

    function injectStylesOnce() {
        if (document.getElementById('raccoon-workshop-planner-styles')) return;
        const style = document.createElement('style');
        style.id = 'raccoon-workshop-planner-styles';
        style.textContent = `
            .rwp-root {
                font-family: var(--font-sans, sans-serif);
                color: var(--color-on-surface);
                background: var(--color-surface);
            }
            .rwp-panel {
                background: var(--color-surface);
                border: 1px solid var(--color-outline-variant);
                border-radius: 0.5rem;
            }
            .rwp-timeline-track {
                position: relative;
                height: calc(18rem + 40px);
                border: 1px solid var(--color-outline-variant);
                border-radius: 0.5rem;
                background: var(--color-surface);
                overflow-x: auto;
                overflow-y: visible;
                user-select: none;
            }
            .rwp-timeline-canvas {
                position: relative;
                height: 100%;
                min-width: 100%;
                overflow: visible;
            }
            .rwp-hour-line {
                position: absolute;
                top: 0;
                bottom: 0;
                border-left: 1px dashed var(--color-outline-variant);
                pointer-events: none;
            }
            .rwp-hour-label {
                position: absolute;
                bottom: 0.4rem;
                transform: translateX(0.15rem) rotate(180deg);
                writing-mode: vertical-rl;
                font-family: var(--font-mono, monospace);
                font-size: 0.72rem;
                font-weight: 600;
                color: var(--color-on-surface-dim);
                pointer-events: none;
            }
            .rwp-workshop-strip {
                position: absolute;
                top: 1rem;
                bottom: 3.5rem;
                display: flex;
                cursor: grab;
                border-radius: 0.375rem;
                overflow: visible;
                box-shadow: 0 1px 3px color-mix(in srgb, var(--color-on-surface-bright) 12%, transparent);
            }
            .rwp-workshop-strip.is-dragging {
                cursor: grabbing;
                outline: 2px solid var(--color-focusring);
            }
            .rwp-axis-block {
                position: relative;
                height: 100%;
                border-right: 1px solid var(--color-surface);
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 0.5rem 0.15rem;
                cursor: pointer;
                overflow: visible;
                z-index: 1;
                transition: filter 0.12s ease, box-shadow 0.12s ease;
            }
            .rwp-axis-block:hover {
                box-shadow: inset 0 0 0 2px var(--color-hoverring);
                z-index: 5;
            }
            .rwp-axis-block.is-selected,
            .rwp-axis-block.is-selected:hover {
                box-shadow: inset 0 0 0 2px var(--color-hoverring);
                z-index: 20;
            }
            .rwp-axis-block.is-dragging-block {
                opacity: 0.8;
                box-shadow: 0 4px 12px color-mix(in srgb, var(--color-on-surface-bright) 25%, transparent), inset 0 0 0 2px var(--color-hoverring);
                z-index: 30;
                cursor: grabbing;
            }
            .rwp-axis-block:first-child {
                border-top-left-radius: 0.375rem;
                border-bottom-left-radius: 0.375rem;
            }
            .rwp-axis-block:last-child {
                border-right: none;
                border-top-right-radius: 0.375rem;
                border-bottom-right-radius: 0.375rem;
            }
            .rwp-axis-block-title {
                writing-mode: vertical-rl;
                transform: rotate(180deg);
                font-size: 0.78rem;
                font-weight: 600;
                line-height: 1.15;
                max-height: 100%;
                overflow: hidden;
                text-overflow: ellipsis;
                white-space: nowrap;
                pointer-events: none;
            }
            .rwp-axis-inserter {
                position: absolute;
                top: 50%;
                right: -0.75rem;
                transform: translateY(-50%);
                display: flex;
                align-items: center;
                justify-content: center;
                z-index: 40;
                pointer-events: auto;
            }
            .rwp-inserter-menu {
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%);
                z-index: 50;
            }
            .rwp-block-work {
                background: color-mix(in srgb, var(--color-on-theme) 22%, var(--color-surface));
                color: var(--color-on-surface-bright);
                border-color: var(--color-on-theme);
            }
            .rwp-block-edge {
                background: color-mix(in srgb, var(--color-on-theme) 10%, var(--color-surface));
                color: var(--color-on-theme);
            }
            .rwp-block-buffer {
                background: repeating-linear-gradient(
                    45deg,
                    var(--color-surface) 0 4px,
                    color-mix(in srgb, var(--color-on-theme) 28%, transparent) 4px 6px
                );
                color: var(--color-on-surface-bright);
            }
            .rwp-block-break {
                background: var(--color-surface);
                color: var(--color-on-surface-bright);
                border-left: 1px dashed var(--color-outline-variant);
                border-right: 1px dashed var(--color-outline-variant);
            }
            .rwp-inserter-btn {
                width: 1.5rem;
                height: 1.5rem;
                border-radius: 9999px;
                border: 1px solid var(--color-outline);
                background: var(--color-surface);
                color: var(--color-on-surface-bright);
                display: inline-flex;
                align-items: center;
                justify-content: center;
                font-size: 0.85rem;
                font-weight: 700;
                cursor: pointer;
                box-shadow: 0 1px 2px color-mix(in srgb, var(--color-on-surface-bright) 15%, transparent);
                transition: background 0.15s ease, border-color 0.15s ease, transform 0.15s ease;
            }
            .rwp-inserter-btn:hover,
            .rwp-axis-inserter.is-active .rwp-inserter-btn {
                background: var(--color-primary);
                color: var(--color-on-primary);
                border-color: var(--color-primary);
                transform: scale(1.08);
            }
            .rwp-badge {
                display: inline-block;
                font-size: 0.7rem;
                font-weight: 600;
                text-transform: uppercase;
                letter-spacing: 0.03em;
                padding: 0.125rem 0.5rem;
                border-radius: 9999px;
                border: 1px solid var(--color-outline-variant);
            }
            .rwp-warning {
                background: var(--color-surface-warning);
                color: var(--color-on-surface-warning);
                border: 1px solid var(--color-on-surface-warning);
                border-radius: 0.375rem;
                padding: 0.5rem 0.75rem;
                font-size: 0.85rem;
            }
        `;
        document.head.appendChild(style);
    }

    function mount(container, options = {}) {
        if (!container) return null;
        injectStylesOnce();

        const storageKey = (typeof options.storageKey === 'string' && options.storageKey.trim())
            ? options.storageKey.trim()
            : 'raccoon.workshopPlanner';

        function loadState() {
            try {
                if (global.localStorage) {
                    const raw = global.localStorage.getItem(storageKey);
                    if (raw) {
                        return importJSON(raw);
                    }
                }
            } catch (_) {}
            return createDefaultWorkshop({
                format: options.defaultFormat || 'onsite',
                startTime: options.defaultStartTime || '09:00',
                participants: options.defaultParticipants || 8,
            });
        }

        function saveState() {
            try {
                if (global.localStorage) {
                    global.localStorage.setItem(storageKey, JSON.stringify(buildExportPayload(state)));
                }
            } catch (_) {}
        }

        let state = loadState();

        let activeInserterIndex = null;
        let showCustomInsertForm = false;
        let selectedBlockId = null;
        let openDropdown = null; // 'format' | 'start' | null
        let zoomPercent = 150;
        let justFinishedDrag = false;
        let toastState = null; // { type: 'error' | 'success', title: string, text: string } | null
        let toastTimer = null;
        let openStepMenuId = null;
        let showNewConfirmModal = false;
        let showActivityInfoModal = false;
        let baselineSnapshot = JSON.stringify(buildExportPayload(state));

        function clearToast() {
            if (toastTimer) {
                clearTimeout(toastTimer);
                toastTimer = null;
            }
            toastState = null;
        }

        function showToast(type, title, text) {
            clearToast();
            toastState = { type, title, text };
            if (type === 'success') {
                toastTimer = setTimeout(() => {
                    toastTimer = null;
                    toastState = null;
                    render({ persist: false });
                }, 5000);
            }
        }

        function isWorkshopModified() {
            return JSON.stringify(buildExportPayload(state)) !== baselineSnapshot;
        }

        function resetToNewWorkshop() {
            activeInserterIndex = null;
            showCustomInsertForm = false;
            selectedBlockId = null;
            clearToast();
            openStepMenuId = null;
            showNewConfirmModal = false;
            try {
                if (global.localStorage) {
                    global.localStorage.removeItem(storageKey);
                }
            } catch (_) {}
            state = createDefaultWorkshop({
                format: options.defaultFormat || 'onsite',
                startTime: options.defaultStartTime || '09:00',
                participants: options.defaultParticipants || 8,
            });
            baselineSnapshot = JSON.stringify(buildExportPayload(state));
            render({ persist: false });
        }

        function render(renderOpts = {}) {
            if (renderOpts.persist !== false) {
                saveState();
            }
            const schedule = computeSchedule(state);
            const totalDayMinutes = DAY_END_MINUTES - DAY_START_MINUTES;
            const leftPct = ((schedule.startMinutes - DAY_START_MINUTES) / totalDayMinutes) * 100;
            const widthPct = Math.min(100 - leftPct, (schedule.totalDurationMinutes / totalDayMinutes) * 100);

            if (selectedBlockId && !schedule.blocks.some((b) => b.id === selectedBlockId)) {
                selectedBlockId = null;
            }

            const formatLabel = state.format === 'remote' ? 'Remote workshop' : 'On-site workshop';
            const formatOptions = [
                { value: 'onsite', label: 'On-site workshop' },
                { value: 'remote', label: 'Remote workshop' },
            ].map((opt) => {
                const selected = opt.value === state.format;
                return `
                    <button type="button" role="option" aria-selected="${selected ? 'true' : 'false'}" class="${RWP_CLASSES.dropdownItem}" data-rwp-format-option="${opt.value}">
                        <span>${opt.label}</span>
                        ${selected ? `<span class="text-on-success">${CHECK_SVG}</span>` : ''}
                    </button>
                `;
            }).join('');

            const hourMarkers = [];
            for (let h = 7; h <= 19; h++) {
                const pct = (((h * 60) - DAY_START_MINUTES) / totalDayMinutes) * 100;
                const label = String(h).padStart(2, '0') + ':00';
                const labelStyle = h === 7
                    ? 'left:0.25rem;transform:rotate(180deg);'
                    : h === 19
                        ? 'right:0.25rem;left:auto;transform:rotate(180deg);'
                        : `left:${pct}%;`;
                hourMarkers.push(`
                    <div class="rwp-hour-line" style="left:${pct}%"></div>
                    <div class="rwp-hour-label" style="${labelStyle}">${label}</div>
                `);
            }

            const axisBlocks = schedule.blocks.map((block, index) => {
                const pct = schedule.totalDurationMinutes > 0
                    ? (block.durationMinutes / schedule.totalDurationMinutes) * 100
                    : 0;
                const cls = block.category === 'work'
                    ? 'rwp-block-work'
                    : block.category === 'buffer'
                        ? 'rwp-block-buffer'
                        : block.category === 'break'
                            ? 'rwp-block-break'
                            : 'rwp-block-edge';
                const isSelected = block.id === selectedBlockId;
                const canInsertAfter = true;
                const isInserterOpen = activeInserterIndex === index;
                const inserterMenuHtml = isInserterOpen ? `
                    <div class="rwp-inserter-menu ${RWP_CLASSES.dropdownPanel} w-64" role="menu" data-rwp-inserter-menu="${index}">
                        <div class="px-3 py-1.5 text-xs font-semibold text-on-surface-dim">Add co-creation</div>
                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem}" data-rwp-open-custom="${index}">
                            <span>Custom activity</span>
                            <span class="text-xs text-on-surface-dim">30m</span>
                        </button>
                        ${[...COCREATION_PRESETS].sort((a, b) => a.title.localeCompare(b.title)).map((p) => {
                            const rawPresetMin = p.steps.reduce((sum, st) => sum + calculateStepMinutes(st, state.participants, p.groupSize || 2), 0);
                            const presetMin = roundUpTo5Minutes(rawPresetMin);
                            return `
                            <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem}" data-rwp-add-preset="${p.id}" data-rwp-after="${index}" title="${escapeHtml(stripMarkdownLinks(p.helperText || p.title))}">
                                <span>${escapeHtml(p.title)}</span>
                                <span class="text-xs text-on-surface-dim">${presetMin}m</span>
                            </button>
                        `;
                        }).join('')}
                        <div class="my-1" style="border-top:1px solid var(--color-outline-variant)"></div>
                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem}" data-rwp-add-break="${index}">
                            <span>Break</span>
                            <span class="text-xs text-on-surface-dim">15m</span>
                        </button>
                    </div>
                ` : '';

                const inserterHtml = (isSelected && canInsertAfter) ? `
                    <div class="rwp-axis-inserter ${isInserterOpen ? 'is-active' : ''}">
                        <button type="button" class="rwp-inserter-btn" data-rwp-open-inserter="${index}" aria-haspopup="menu" aria-expanded="${isInserterOpen ? 'true' : 'false'}" aria-label="Add activity after ${escapeHtml(block.title)}" title="Add activity">+</button>
                        ${inserterMenuHtml}
                    </div>
                ` : '';

                return `
                    <div class="rwp-axis-block ${cls} ${isSelected ? 'is-selected' : ''}"
                         style="width:${pct}%"
                         data-rwp-select-block="${block.id}"
                         role="button"
                         tabindex="0"
                         aria-pressed="${isSelected ? 'true' : 'false'}"
                         title="${escapeHtml(block.title)} (${block.startTime}–${block.endTime}, ${block.durationMinutes} min)">
                        <span class="rwp-axis-block-title">${escapeHtml(block.title)}</span>
                        ${inserterHtml}
                    </div>
                `;
            }).join('');

            const inserterPopover = '';

            const selectedBlock = selectedBlockId
                ? schedule.blocks.find((b) => b.id === selectedBlockId)
                : null;

            let detailsHtml = '';
            if (selectedBlock) {
                const isCoCreation = selectedBlock.type === 'co-creation';
                const isStartBlock = selectedBlock.type === 'start';
                const isBreakOrBuffer = selectedBlock.category === 'buffer' || selectedBlock.category === 'break';
                const isRemovable = isCoCreation || isBreakOrBuffer;
                const removeButtonLabel = selectedBlock.category === 'break'
                    ? 'Remove break'
                    : selectedBlock.category === 'buffer'
                        ? 'Remove buffer'
                        : 'Remove activity';
                const badgeLabel = selectedBlock.tag || ((selectedBlock.title || '').toLowerCase() === 'set the stage' ? 'Start' : selectedBlock.type);
                const badgeClass = selectedBlock.category === 'work'
                    ? 'rwp-block-work'
                    : selectedBlock.category === 'buffer'
                        ? 'rwp-block-buffer'
                        : selectedBlock.category === 'break'
                            ? 'rwp-block-break'
                            : 'rwp-block-edge';
                const steps = Array.isArray(selectedBlock.steps) ? selectedBlock.steps : [];
                const hasGroupSize = typeof selectedBlock.groupSize === 'number' || steps.some((s) => s.perGroup);
                const currentGroupSize = [2, 3, 4, 5].includes(selectedBlock.groupSize) ? selectedBlock.groupSize : 2;
                const groupCount = calculateGroupCount(state.participants, currentGroupSize);
                const groupSizeOptions = [2, 3, 4, 5].map((size) => {
                    const selected = currentGroupSize === size;
                    return `
                        <button type="button" role="option" aria-selected="${selected ? 'true' : 'false'}" class="${RWP_CLASSES.dropdownItem}" data-rwp-group-size-option="${size}">
                            <span>${size}</span>
                            ${selected ? `<span class="text-on-success">${CHECK_SVG}</span>` : ''}
                        </button>
                    `;
                }).join('');
                const currentBreakBufferKind = selectedBlock.category === 'buffer'
                    ? 'buffer'
                    : selectedBlock.type === 'lunch'
                        ? 'lunch'
                        : 'break';
                const breakBufferLabel = currentBreakBufferKind === 'lunch'
                    ? 'Lunch break'
                    : currentBreakBufferKind === 'break'
                        ? 'Break'
                        : 'Buffer';
                const breakBufferOptions = [
                    { value: 'break', label: 'Break' },
                    { value: 'lunch', label: 'Lunch break' },
                    { value: 'buffer', label: 'Buffer' },
                ].map((opt) => {
                    const selected = currentBreakBufferKind === opt.value;
                    return `
                        <button type="button" role="option" aria-selected="${selected ? 'true' : 'false'}" class="${RWP_CLASSES.dropdownItem}" data-rwp-break-buffer-option="${opt.value}">
                            <span>${opt.label}</span>
                            ${selected ? `<span class="text-on-success">${CHECK_SVG}</span>` : ''}
                        </button>
                    `;
                }).join('');

                const stepRowsHtml = steps.map((step, sIdx) => {
                    const isFirst = sIdx === 0;
                    const isLast = sIdx === steps.length - 1;
                    const isStepMenuOpen = openStepMenuId === step.id;
                    const stepHelper = typeof step.helperText === 'string' && step.helperText.trim()
                        ? `<div class="text-xs leading-5 text-on-surface-dim">${renderHelperTextHtml(step.helperText)}</div>`
                        : '';
                    return `
                        <div class="flex items-start gap-3 py-2.5" data-rwp-step-row="${step.id}" data-rwp-step-index="${sIdx}">
                            <div class="relative" data-rwp-step-menu-container="${step.id}">
                                <button type="button" class="${RWP_CLASSES.dragHandle}" data-rwp-step-handle="${step.id}" aria-haspopup="menu" aria-expanded="${isStepMenuOpen ? 'true' : 'false'}" aria-label="Reorder step ${escapeHtml(step.title)}" title="Drag or click to reorder">
                                    ${GRIP_VERTICAL_SVG}
                                </button>
                                ${isStepMenuOpen ? `
                                    <div class="${RWP_CLASSES.dropdownPanel}" role="menu">
                                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem} ${isFirst ? 'opacity-40 !cursor-not-allowed' : ''}" data-rwp-step-move-top="${step.id}" ${isFirst ? 'disabled' : ''}>
                                            <span class="inline-flex items-center gap-2">${ARROW_BAR_UP_SVG}<span>Move to beginning</span></span>
                                        </button>
                                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem} ${isFirst ? 'opacity-40 !cursor-not-allowed' : ''}" data-rwp-step-move-up="${step.id}" ${isFirst ? 'disabled' : ''}>
                                            <span class="inline-flex items-center gap-2">${ARROW_UP_SVG}<span>Move up</span></span>
                                        </button>
                                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem} ${isLast ? 'opacity-40 !cursor-not-allowed' : ''}" data-rwp-step-move-down="${step.id}" ${isLast ? 'disabled' : ''}>
                                            <span class="inline-flex items-center gap-2">${ARROW_DOWN_SVG}<span>Move down</span></span>
                                        </button>
                                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem} ${isLast ? 'opacity-40 !cursor-not-allowed' : ''}" data-rwp-step-move-end="${step.id}" ${isLast ? 'disabled' : ''}>
                                            <span class="inline-flex items-center gap-2">${ARROW_BAR_DOWN_SVG}<span>Move to end</span></span>
                                        </button>
                                    </div>
                                ` : ''}
                            </div>
                            <div class="flex-1 min-w-0 flex flex-col gap-2">
                                <div class="flex flex-wrap items-center gap-3">
                                    <div class="${RWP_CLASSES.fieldContainer} flex-1 min-w-44">
                                        <label class="${RWP_CLASSES.fieldLabel}" for="rwp-step-title-${step.id}">Step title</label>
                                        <input id="rwp-step-title-${step.id}" type="text" class="${RWP_CLASSES.inputReset}" data-rwp-step-title="${step.id}" value="${escapeHtml(step.title)}">
                                    </div>
                                    <div class="${RWP_CLASSES.fieldContainer} w-28">
                                        <label class="${RWP_CLASSES.fieldLabel}" for="rwp-step-min-${step.id}">Minutes</label>
                                        <input id="rwp-step-min-${step.id}" type="number" class="${RWP_CLASSES.inputReset}" data-rwp-step-minutes="${step.id}" min="1" max="240" step="1" value="${step.minutes}">
                                    </div>
                                    ${hasGroupSize ? `
                                        <label class="inline-flex items-center gap-2 ${RWP_CLASSES.checkboxLabel}">
                                            <input type="checkbox" class="${RWP_CLASSES.checkbox}" data-rwp-step-per-group="${step.id}" ${step.perGroup ? 'checked' : ''}>
                                            <span>Per group</span>
                                        </label>
                                    ` : `
                                        <label class="inline-flex items-center gap-2 ${RWP_CLASSES.checkboxLabel}">
                                            <input type="checkbox" class="${RWP_CLASSES.checkbox}" data-rwp-step-per-participant="${step.id}" ${step.perParticipant ? 'checked' : ''}>
                                            <span>Per participant</span>
                                        </label>
                                    `}
                                    ${steps.length > 1 ? `
                                        <button type="button" class="${RWP_CLASSES.btnIcon}" data-rwp-step-remove="${step.id}" aria-label="Delete step ${escapeHtml(step.title)}" title="Delete step">
                                            ${TRASH_SVG}
                                        </button>
                                    ` : ''}
                                </div>
                                ${stepHelper}
                            </div>
                        </div>
                    `;
                }).join('');

                detailsHtml = `
                    <div class="rwp-panel p-4 flex flex-col gap-4" data-rwp-details-panel>
                        <div class="flex flex-wrap items-center justify-between gap-3">
                            <div class="flex flex-wrap items-center gap-3">
                                <span style="font-family:var(--font-mono,monospace);font-size:0.85rem;color:var(--color-on-surface-bright);font-weight:600">${selectedBlock.startTime}–${selectedBlock.endTime}</span>
                                <span class="rwp-badge ${badgeClass}">${escapeHtml(badgeLabel)}</span>
                                <span class="text-xs font-semibold text-on-surface-bright" data-rwp-block-total>${selectedBlock.durationMinutes} min total</span>
                                <label class="inline-flex items-center gap-2 ${RWP_CLASSES.checkboxLabel}">
                                    <input type="checkbox" class="${RWP_CLASSES.checkbox}" data-rwp-round-up="${selectedBlock.id}" ${selectedBlock.roundUpTo5 !== false ? 'checked' : ''}>
                                    <span>Round up to next 5 minutes interval</span>
                                </label>
                            </div>
                            <div class="flex items-center gap-3">
                                ${isRemovable ? `<button type="button" class="${RWP_CLASSES.btnSecondarySmall}" data-rwp-remove="${selectedBlock.id}" aria-label="Remove ${escapeHtml(selectedBlock.title)}">${removeButtonLabel}</button>` : ''}
                                <button type="button" class="${RWP_CLASSES.btnIcon}" data-rwp-info-open aria-label="About ${escapeHtml(selectedBlock.title)}" title="About this activity">
                                    ${QUESTION_CIRCLE_SVG}
                                </button>
                            </div>
                        </div>
                        <div class="flex flex-wrap items-end justify-between gap-3">
                            <div class="flex flex-col gap-1 flex-1 min-w-48">
                                ${isCoCreation
                                    ? (hasGroupSize
                                        ? `<div class="flex flex-wrap items-end gap-3 w-full"><div class="${RWP_CLASSES.fieldContainer} flex-1 min-w-48"><label class="${RWP_CLASSES.fieldLabel}" for="rwp-edit-title">Activity title</label><input id="rwp-edit-title" type="text" class="${RWP_CLASSES.inputReset} font-medium" data-rwp-edit-title="${selectedBlock.id}" value="${escapeHtml(selectedBlock.title)}" aria-label="Activity title"></div><div class="${RWP_CLASSES.fieldContainer} w-40" data-rwp-dropdown="groupSize"><span class="${RWP_CLASSES.fieldLabel}">Group size (${groupCount} ${groupCount === 1 ? 'group' : 'groups'})</span><button type="button" class="${RWP_CLASSES.dropdownTrigger} whitespace-nowrap" data-rwp-dropdown-toggle="groupSize" aria-haspopup="listbox" aria-expanded="${openDropdown === 'groupSize' ? 'true' : 'false'}"><span>${currentGroupSize}</span>${CHEVRON_DOWN_SVG}</button>${openDropdown === 'groupSize' ? `<div class="${RWP_CLASSES.dropdownPanel} right-0 left-auto" role="listbox">${groupSizeOptions}</div>` : ''}</div></div>`
                                        : `<div class="${RWP_CLASSES.fieldContainer}"><label class="${RWP_CLASSES.fieldLabel}" for="rwp-edit-title">Activity title</label><input id="rwp-edit-title" type="text" class="${RWP_CLASSES.inputReset} font-medium" data-rwp-edit-title="${selectedBlock.id}" value="${escapeHtml(selectedBlock.title)}" aria-label="Activity title"></div>`)
                                    : isStartBlock
                                        ? `<div class="flex flex-wrap items-center justify-between gap-3 w-full"><div class="font-medium text-sm text-on-surface-bright">${escapeHtml(selectedBlock.title)}</div><div class="${RWP_CLASSES.fieldContainer} min-w-56" data-rwp-dropdown="format"><span class="${RWP_CLASSES.fieldLabel}">Format</span><button type="button" class="${RWP_CLASSES.dropdownTrigger} whitespace-nowrap" data-rwp-dropdown-toggle="format" aria-haspopup="listbox" aria-expanded="${openDropdown === 'format' ? 'true' : 'false'}"><span>${formatLabel}</span>${CHEVRON_DOWN_SVG}</button>${openDropdown === 'format' ? `<div class="${RWP_CLASSES.dropdownPanel} right-0 left-auto" role="listbox">${formatOptions}</div>` : ''}</div></div>`
                                        : isBreakOrBuffer
                                            ? `<div class="${RWP_CLASSES.fieldContainer} w-44" data-rwp-dropdown="breakBuffer"><span class="${RWP_CLASSES.fieldLabel}">Type</span><button type="button" class="${RWP_CLASSES.dropdownTrigger}" data-rwp-dropdown-toggle="breakBuffer" aria-haspopup="listbox" aria-expanded="${openDropdown === 'breakBuffer' ? 'true' : 'false'}"><span>${breakBufferLabel}</span>${CHEVRON_DOWN_SVG}</button>${openDropdown === 'breakBuffer' ? `<div class="${RWP_CLASSES.dropdownPanel}" role="listbox">${breakBufferOptions}</div>` : ''}</div>`
                                            : `<div class="font-medium text-sm text-on-surface-bright">${escapeHtml(selectedBlock.title)}</div>`
                                }
                            </div>
                        </div>
                        <p class="text-xs leading-5 text-on-surface-dim" data-rwp-block-helper>${renderHelperTextHtml(describeBlock(selectedBlock))}</p>
                        <div class="flex flex-col gap-3 pt-2" style="border-top:1px solid var(--color-outline-variant)">
                            <div class="divide-y divide-outline" data-rwp-steps-list="${selectedBlock.id}">
                                ${stepRowsHtml}
                            </div>
                            <div class="flex justify-start">
                                <button type="button" class="${RWP_CLASSES.btnSecondarySmall} inline-flex items-center gap-2" data-rwp-step-add="${selectedBlock.id}">
                                    ${PLUS_CIRCLE_SVG}
                                    <span>Add step</span>
                                </button>
                            </div>
                        </div>
                    </div>
                `;
            }

            const newConfirmModalHtml = showNewConfirmModal ? `
                <div class="fixed inset-0 z-50 flex items-center justify-center bg-scrim backdrop-blur-sm" data-rwp-new-modal-backdrop role="dialog" aria-modal="true" aria-labelledby="rwp-new-modal-title">
                    <div class="relative w-full max-w-lg mx-4 my-8 p-6 rounded-lg bg-surface print:bg-white border-1 border-on-surface text-on-surface print:text-print font-sans shadow-xl" data-rwp-new-modal>
                        <button type="button" class="${RWP_CLASSES.btnIcon} absolute right-6 top-7" data-rwp-new-cancel aria-label="Cancel">${X_LG_SVG}</button>
                        <h2 id="rwp-new-modal-title" class="font-serif font-semibold text-left text-2xl pb-3 mr-8 text-on-surface-bright">Start a new workshop plan?</h2>
                        <p class="text-sm leading-6 text-on-surface pb-6">Are you sure you want to start a new workshop plan? Your current changes will be lost.</p>
                        <div class="flex flex-wrap items-center justify-end gap-3">
                            <button type="button" class="${RWP_CLASSES.btnSecondary}" data-rwp-new-cancel>Cancel</button>
                            <button type="button" class="${RWP_CLASSES.btnPrimary}" data-rwp-new-confirm>Yes, create new</button>
                        </div>
                    </div>
                </div>
            ` : '';

            const activityInfoModalHtml = (showActivityInfoModal && selectedBlock) ? `
                <div class="fixed inset-0 z-50 flex items-center justify-center bg-scrim backdrop-blur-sm" data-rwp-info-backdrop role="dialog" aria-modal="true" aria-labelledby="rwp-info-modal-title">
                    <div class="relative w-full max-w-lg mx-4 my-8 p-6 rounded-lg bg-surface print:bg-white border-1 border-on-surface text-on-surface print:text-print font-sans shadow-xl" data-rwp-info-modal>
                        <button type="button" class="${RWP_CLASSES.btnIcon} absolute right-6 top-7" data-rwp-info-close aria-label="Close">${X_LG_SVG}</button>
                        <h2 id="rwp-info-modal-title" class="font-serif font-semibold text-left text-2xl pb-3 mr-8 text-on-surface-bright">${escapeHtml(selectedBlock.title)}</h2>
                        <p class="text-sm leading-6 text-on-surface">${renderHelperTextHtml(describeBlock(selectedBlock))}</p>
                    </div>
                </div>
            ` : '';

            const toastHtml = toastState ? (() => {
                const isError = toastState.type === 'error';
                const variantClasses = isError
                    ? 'bg-surface-error print:bg-white border-on-surface-error text-on-surface-error'
                    : 'bg-surface-success print:bg-white border-on-surface-success text-on-surface-success';
                const iconSvg = isError ? EXCLAMATION_CIRCLE_SVG : CHECK_CIRCLE_SVG;
                return `
                <div class="fixed z-50 flex flex-col gap-2 p-4 pointer-events-none w-full max-w-sm sm:max-w-md bottom-0 right-0 sm:bottom-4 sm:right-4 items-end" aria-label="Notifications">
                    <div class="pointer-events-auto relative overflow-hidden w-full shadow-xl border p-4 rounded-lg ${variantClasses} transition-all duration-300 ease-out motion-reduce:transition-none" role="${isError ? 'alert' : 'status'}" data-rwp-toast>
                        <div class="flex items-start gap-3">
                            <span class="flex-shrink-0 pt-0.5" aria-hidden="true">${iconSvg}</span>
                            <div class="flex-1 min-w-0">
                                <p class="font-semibold text-sm leading-5">${escapeHtml(toastState.title)}</p>
                                <div class="font-normal text-sm mt-1 leading-5">${escapeHtml(toastState.text)}</div>
                            </div>
                            <button type="button" class="${RWP_CLASSES.btnIcon} flex items-center justify-center shrink-0 -mr-1 -mt-1" data-rwp-toast-close aria-label="Close notification">
                                ${X_LG_SVG}
                            </button>
                        </div>
                    </div>
                </div>
                `;
            })() : '';

            container.innerHTML = `
                <div class="rwp-root flex flex-col gap-5">
                    <div class="flex flex-wrap items-end justify-between gap-4 pb-4" style="border-bottom:1px solid var(--color-outline-variant)">
                        <div class="flex flex-wrap items-end gap-3">
                            <div class="${RWP_CLASSES.fieldContainer} w-28">
                                <label class="${RWP_CLASSES.fieldLabel}" for="rwp-participants">Participants</label>
                                <input id="rwp-participants" type="number" class="${RWP_CLASSES.inputReset}" data-rwp-participants min="1" max="200" value="${state.participants}">
                            </div>
                        </div>
                        <div class="flex flex-wrap items-center gap-3">
                            <button type="button" class="${RWP_CLASSES.btnSecondary}" data-rwp-upload-trigger>Import</button>
                            <input type="file" accept="application/json,.json" data-rwp-upload-input class="hidden" aria-label="Import workshop JSON">
                            <div class="relative" data-rwp-dropdown="download">
                                <button type="button" class="${RWP_CLASSES.btnSecondary} inline-flex items-center gap-2" data-rwp-dropdown-toggle="download" aria-haspopup="menu" aria-expanded="${openDropdown === 'download' ? 'true' : 'false'}">
                                    <span>Download</span>
                                    ${CHEVRON_DOWN_SVG}
                                </button>
                                ${openDropdown === 'download' ? `
                                    <div class="${RWP_CLASSES.dropdownPanel} right-0 left-auto" role="menu">
                                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem}" data-rwp-download>
                                            <span>JSON</span>
                                        </button>
                                        <button type="button" role="menuitem" class="${RWP_CLASSES.dropdownItem}" data-rwp-download-md>
                                            <span>Markdown</span>
                                        </button>
                                    </div>
                                ` : ''}
                            </div>
                            <button type="button" class="${RWP_CLASSES.btnPrimary}" data-rwp-new>Reset</button>
                        </div>
                    </div>

                    <div class="flex flex-col gap-2">
                        <div class="flex flex-wrap items-center justify-start gap-3 text-xs">
                            <span style="font-family:var(--font-mono,monospace);color:var(--color-on-surface-dim)" data-rwp-time-range>
                                ${formatSummaryReadout(schedule.startTime, schedule.endTime, schedule.totalDurationMinutes, schedule.coreWorkshopMinutes, schedule.breaksMinutes, schedule.bufferMinutes)}
                            </span>
                        </div>
                        <div class="rwp-timeline-track" data-rwp-track>
                            <div class="rwp-timeline-canvas" data-rwp-canvas style="width:${zoomPercent}%">
                                ${hourMarkers.join('')}
                                <div class="rwp-workshop-strip" data-rwp-strip style="left:${leftPct}%;width:${widthPct}%">
                                    ${axisBlocks}
                                </div>
                            </div>
                        </div>
                        <div class="flex flex-wrap items-center justify-between gap-3 text-xs">
                            <span class="text-on-surface-dim">Drag workshop to shift, click a block to edit details</span>
                            <div class="flex items-center gap-2 text-xs text-on-surface">
                                <label for="rwp-zoom-range" class="font-medium">Zoom</label>
                                <div class="relative flex items-center w-28 h-5 rounded-md focus-within:ring-2 focus-within:ring-offset-4 ring-offset-white dark:ring-offset-black focus-within:ring-focusring hover:ring-2 hover:ring-offset-4 hover:ring-offset-white dark:hover:ring-offset-black hover:ring-hoverring">
                                    <div class="w-full h-1.5 rounded-full overflow-hidden bg-progressinactive print:bg-white">
                                        <div class="h-full bg-progressactive print:bg-print transition-all duration-150" data-rwp-zoom-fill style="width:${((zoomPercent - 100) / 200) * 100}%"></div>
                                    </div>
                                    <div class="absolute top-1/2 -translate-y-1/2 -translate-x-1/2 w-3.5 h-3.5 rounded-full bg-progressactive border-2 border-surface dark:border-surface-dark shadow-md pointer-events-none transition-all duration-150" data-rwp-zoom-thumb style="left:${((zoomPercent - 100) / 200) * 100}%"></div>
                                    <input id="rwp-zoom-range" type="range" min="100" max="300" step="25" value="${zoomPercent}" data-rwp-zoom aria-label="Timeline zoom" class="absolute inset-0 w-full h-full opacity-0 cursor-pointer m-0">
                                </div>
                                <span style="font-family:var(--font-mono,monospace);min-width:3ch" data-rwp-zoom-label>${zoomPercent}%</span>
                            </div>
                        </div>
                        ${schedule.exceedsDayEnd ? `<div class="rwp-warning">Workshop currently ends at ${schedule.endTime}, which is past 19:00.</div>` : ''}
                    </div>

                    ${inserterPopover}
                    ${detailsHtml}
                    ${newConfirmModalHtml}
                    ${activityInfoModalHtml}
                    ${toastHtml}
                </div>
            `;

            bindEvents();
        }

        function bindEvents() {
            container.querySelectorAll('[data-rwp-dropdown-toggle]').forEach((btn) => {
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const name = btn.getAttribute('data-rwp-dropdown-toggle');
                    openDropdown = openDropdown === name ? null : name;
                    render();
                });
            });

            container.querySelectorAll('[data-rwp-format-option]').forEach((btn) => {
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const nextFormat = btn.getAttribute('data-rwp-format-option') === 'remote' ? 'remote' : 'onsite';
                    state.format = nextFormat;
                    const nextStartBlock = proposedStartBlocks(nextFormat)[0];
                    const idx = state.blocks.findIndex((b) => b.type === 'start');
                    if (idx !== -1) {
                        state.blocks[idx] = nextStartBlock;
                    } else {
                        state.blocks.unshift(nextStartBlock);
                    }
                    selectedBlockId = nextStartBlock.id;
                    openDropdown = null;
                    render();
                });
            });

            if (openDropdown) {
                const closeOnOutside = (e) => {
                    if (!e.target.closest(`[data-rwp-dropdown="${openDropdown}"]`)) {
                        openDropdown = null;
                        document.removeEventListener('click', closeOnOutside);
                        render();
                    }
                };
                setTimeout(() => document.addEventListener('click', closeOnOutside), 0);
            }

            container.querySelectorAll('[data-rwp-break-buffer-option]').forEach((btn) => {
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const attr = btn.getAttribute('data-rwp-break-buffer-option');
                    const nextKind = attr === 'break' ? 'break' : attr === 'lunch' ? 'lunch' : 'buffer';
                    const block = selectedBlockId ? state.blocks.find((b) => b.id === selectedBlockId) : null;
                    if (block) {
                        if (nextKind === 'lunch') {
                            block.category = 'break';
                            block.type = 'lunch';
                            block.title = 'Lunch break';
                            block.helperText = LUNCH_BREAK_HELPER_TEXT;
                            if (Array.isArray(block.steps) && block.steps.length === 1) {
                                block.steps[0].title = 'Lunch break';
                                block.steps[0].minutes = 60;
                            }
                        } else if (nextKind === 'break') {
                            block.category = 'break';
                            block.type = 'break';
                            block.title = 'Break';
                            block.helperText = BREAK_HELPER_TEXT;
                            if (Array.isArray(block.steps) && block.steps.length === 1 && (block.steps[0].title === 'Lunch break' || block.steps[0].title === 'Buffer' || block.steps[0].title === 'End-of-day buffer')) {
                                block.steps[0].title = 'Break';
                                block.steps[0].minutes = 15;
                            }
                        } else {
                            block.category = 'buffer';
                            block.type = 'end';
                            block.title = 'Buffer';
                            block.helperText = BUFFER_HELPER_TEXT;
                            if (Array.isArray(block.steps) && block.steps.length === 1 && (block.steps[0].title === 'Lunch break' || block.steps[0].title === 'Break')) {
                                block.steps[0].title = 'Buffer';
                                block.steps[0].minutes = 15;
                            }
                        }
                    }
                    openDropdown = null;
                    render();
                });
            });

            container.querySelectorAll('[data-rwp-group-size-option]').forEach((btn) => {
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const nextSize = parseInt(btn.getAttribute('data-rwp-group-size-option'), 10);
                    const block = selectedBlockId ? state.blocks.find((b) => b.id === selectedBlockId) : null;
                    if (block && [2, 3, 4, 5].includes(nextSize)) {
                        block.groupSize = nextSize;
                    }
                    openDropdown = null;
                    render();
                });
            });

            const participantsInput = container.querySelector('[data-rwp-participants]');
            if (participantsInput) {
                participantsInput.addEventListener('change', (e) => {
                    state.participants = Math.max(1, parseInt(e.target.value, 10) || 1);
                    render();
                });
            }

            const newBtn = container.querySelector('[data-rwp-new]');
            if (newBtn) {
                newBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    if (isWorkshopModified()) {
                        showNewConfirmModal = true;
                        render();
                    } else {
                        resetToNewWorkshop();
                    }
                });
            }

            container.querySelectorAll('[data-rwp-new-cancel]').forEach((btn) => {
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    showNewConfirmModal = false;
                    render();
                });
            });

            const newConfirmBtn = container.querySelector('[data-rwp-new-confirm]');
            if (newConfirmBtn) {
                newConfirmBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    resetToNewWorkshop();
                });
            }

            const infoOpenBtn = container.querySelector('[data-rwp-info-open]');
            if (infoOpenBtn) {
                infoOpenBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    showActivityInfoModal = true;
                    render();
                });
            }

            const infoCloseBtn = container.querySelector('[data-rwp-info-close]');
            if (infoCloseBtn) {
                infoCloseBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    showActivityInfoModal = false;
                    render();
                });
            }

            const infoBackdrop = container.querySelector('[data-rwp-info-backdrop]');
            if (infoBackdrop) {
                infoBackdrop.addEventListener('click', (e) => {
                    e.stopPropagation();
                    if (e.target === infoBackdrop) {
                        showActivityInfoModal = false;
                        render();
                    }
                });
            }

            const newModalBackdrop = container.querySelector('[data-rwp-new-modal-backdrop]');
            if (newModalBackdrop) {
                newModalBackdrop.addEventListener('click', (e) => {
                    e.stopPropagation();
                    if (e.target === newModalBackdrop) {
                        showNewConfirmModal = false;
                        render();
                    }
                });
            }

            const toastCloseBtn = container.querySelector('[data-rwp-toast-close]');
            if (toastCloseBtn) {
                toastCloseBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    clearToast();
                    render({ persist: false });
                });
            }

            const uploadTrigger = container.querySelector('[data-rwp-upload-trigger]');
            const uploadInput = container.querySelector('[data-rwp-upload-input]');
            if (uploadTrigger && uploadInput) {
                uploadTrigger.addEventListener('click', () => {
                    uploadInput.value = '';
                    uploadInput.click();
                });
                uploadInput.addEventListener('change', (e) => {
                    const file = e.target.files && e.target.files[0];
                    if (!file) return;
                    const reader = new FileReader();
                    reader.onload = () => {
                        try {
                            state = importJSON(String(reader.result || ''));
                            baselineSnapshot = JSON.stringify(buildExportPayload(state));
                            activeInserterIndex = null;
                            showCustomInsertForm = false;
                            selectedBlockId = null;
                            showToast('success', 'Import succeeded', 'Workshop plan loaded.');
                            render();
                        } catch (err) {
                            showToast('error', 'Import failed', err && err.message ? err.message : 'Could not load workshop JSON.');
                            render({ persist: false });
                        }
                    };
                    reader.onerror = () => {
                        showToast('error', 'Import failed', 'Could not read workshop JSON file.');
                        render({ persist: false });
                    };
                    reader.readAsText(file);
                });
            }

            const downloadMdBtn = container.querySelector('[data-rwp-download-md]');
            if (downloadMdBtn) {
                downloadMdBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const md = buildMarkdownTable(state);
                    const blob = new Blob([md], { type: 'text/markdown;charset=utf-8' });
                    const url = URL.createObjectURL(blob);
                    const a = document.createElement('a');
                    a.href = url;
                    a.download = 'workshop-plan.md';
                    a.style.display = 'none';
                    document.body.appendChild(a);
                    a.click();
                    setTimeout(() => {
                        a.remove();
                        URL.revokeObjectURL(url);
                    }, 1000);
                    openDropdown = null;
                    render();
                });
            }

            const downloadBtn = container.querySelector('[data-rwp-download]');
            if (downloadBtn) {
                downloadBtn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const payload = buildExportPayload(state);
                    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
                    const url = URL.createObjectURL(blob);
                    const a = document.createElement('a');
                    a.href = url;
                    a.download = 'workshop-plan.json';
                    a.style.display = 'none';
                    document.body.appendChild(a);
                    a.click();
                    setTimeout(() => {
                        a.remove();
                        URL.revokeObjectURL(url);
                    }, 1000);
                    openDropdown = null;
                    render();
                });
            }

            const zoomInput = container.querySelector('[data-rwp-zoom]');
            if (zoomInput) {
                zoomInput.addEventListener('input', (e) => {
                    zoomPercent = Math.min(300, Math.max(100, parseInt(e.target.value, 10) || 100));
                    const pct = ((zoomPercent - 100) / 200) * 100;
                    const canvas = container.querySelector('[data-rwp-canvas]');
                    const zoomLbl = container.querySelector('[data-rwp-zoom-label]');
                    const zoomFill = container.querySelector('[data-rwp-zoom-fill]');
                    const zoomThumb = container.querySelector('[data-rwp-zoom-thumb]');
                    if (canvas) canvas.style.width = zoomPercent + '%';
                    if (zoomLbl) zoomLbl.textContent = zoomPercent + '%';
                    if (zoomFill) zoomFill.style.width = pct + '%';
                    if (zoomThumb) zoomThumb.style.left = pct + '%';
                });
            }

            container.querySelectorAll('[data-rwp-open-inserter]').forEach((btn) => {
                btn.addEventListener('pointerdown', (e) => e.stopPropagation());
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const idx = parseInt(btn.getAttribute('data-rwp-open-inserter'), 10);
                    activeInserterIndex = activeInserterIndex === idx ? null : idx;
                    showCustomInsertForm = false;
                    render();
                });
            });

            container.querySelectorAll('[data-rwp-inserter-menu]').forEach((menu) => {
                menu.addEventListener('pointerdown', (e) => e.stopPropagation());
            });

            container.querySelectorAll('[data-rwp-add-break]').forEach((btn) => {
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const afterIndex = parseInt(btn.getAttribute('data-rwp-add-break'), 10);
                    const newId = makeId('brk');
                    state.blocks.splice(afterIndex + 1, 0, {
                        id: newId,
                        title: 'Break',
                        type: 'break',
                        category: 'break',
                        helperText: BREAK_HELPER_TEXT,
                        steps: cloneSteps([{ title: 'Break', minutes: 15, perParticipant: false, helperText: 'Step away from the board so energy stays high for the next chunk.' }]),
                    });
                    state.blocks = keepEndBuffersLast(state.blocks);
                    activeInserterIndex = null;
                    showCustomInsertForm = false;
                    selectedBlockId = newId;
                    render();
                });
            });

            container.querySelectorAll('[data-rwp-open-custom]').forEach((btn) => {
                btn.addEventListener('click', (e) => {
                    e.stopPropagation();
                    const afterIndex = parseInt(btn.getAttribute('data-rwp-open-custom'), 10);
                    const newId = makeId('act');
                    state.blocks.splice(afterIndex + 1, 0, {
                        id: newId,
                        title: 'Custom activity',
                        type: 'co-creation',
                        category: 'work',
                        helperText: 'Co-creation activity where participants collaborate toward a shared outcome. Split it into intro, work, share, and buffer steps.',
                        steps: cloneSteps([{ title: 'Custom activity', minutes: 30, perParticipant: false, helperText: 'Adjust duration or add steps for intro, individual/group work, sharing, and buffer.' }]),
                    });
                    state.blocks = keepEndBuffersLast(state.blocks);
                    activeInserterIndex = null;
                    showCustomInsertForm = false;
                    selectedBlockId = newId;
                    render();
                });
            });

            container.querySelectorAll('[data-rwp-select-block]').forEach((el) => {
                el.addEventListener('keydown', (e) => {
                    if (e.key === 'Enter' || e.key === ' ') {
                        e.preventDefault();
                        const id = el.getAttribute('data-rwp-select-block');
                        selectedBlockId = selectedBlockId === id ? null : id;
                        render();
                    }
                });
            });

            const cancelBtn = container.querySelector('[data-rwp-cancel-insert]');
            if (cancelBtn) {
                cancelBtn.addEventListener('click', () => {
                    activeInserterIndex = null;
                    render();
                });
            }

            container.querySelectorAll('[data-rwp-add-preset]').forEach((btn) => {
                btn.addEventListener('click', () => {
                    const presetId = btn.getAttribute('data-rwp-add-preset');
                    const afterIndex = parseInt(btn.getAttribute('data-rwp-after'), 10);
                    const preset = COCREATION_PRESETS.find((p) => p.id === presetId);
                    if (!preset) return;
                    const newId = makeId('act');
                    const newBlock = {
                        id: newId,
                        title: preset.title,
                        type: 'co-creation',
                        category: 'work',
                        helperText: preset.helperText || '',
                        steps: cloneSteps(preset.steps),
                    };
                    if (typeof preset.groupSize === 'number') {
                        newBlock.groupSize = preset.groupSize;
                    }
                    if (typeof preset.tag === 'string' && preset.tag) {
                        newBlock.tag = preset.tag;
                    }
                    state.blocks.splice(afterIndex + 1, 0, newBlock);
                    state.blocks = keepEndBuffersLast(state.blocks);
                    activeInserterIndex = null;
                    showCustomInsertForm = false;
                    selectedBlockId = newId;
                    render();
                });
            });

            const addCustomBtn = container.querySelector('[data-rwp-add-custom]');
            if (addCustomBtn) {
                addCustomBtn.addEventListener('click', () => {
                    const afterIndex = parseInt(addCustomBtn.getAttribute('data-rwp-add-custom'), 10);
                    const titleEl = container.querySelector('[data-rwp-custom-title]');
                    const durEl = container.querySelector('[data-rwp-custom-duration]');
                    const title = (titleEl && titleEl.value.trim()) || 'Co-creation activity';
                    const rawDur = parseInt(durEl && durEl.value, 10) || 45;
                    const durationMinutes = Math.max(DURATION_STEP_MINUTES, Math.round(rawDur / DURATION_STEP_MINUTES) * DURATION_STEP_MINUTES);
                    const newId = makeId('act');
                    state.blocks.splice(afterIndex + 1, 0, {
                        id: newId,
                        title,
                        type: 'co-creation',
                        category: 'work',
                        steps: cloneSteps([{ title, minutes: durationMinutes, perParticipant: false }]),
                    });
                    state.blocks = keepEndBuffersLast(state.blocks);
                    activeInserterIndex = null;
                    showCustomInsertForm = false;
                    selectedBlockId = newId;
                    render();
                });
            }

            container.querySelectorAll('[data-rwp-edit-title]').forEach((input) => {
                input.addEventListener('input', (e) => {
                    const id = input.getAttribute('data-rwp-edit-title');
                    const block = state.blocks.find((b) => b.id === id);
                    if (block) {
                        block.title = e.target.value;
                        const axisEl = container.querySelector(`[data-rwp-select-block="${id}"] .rwp-axis-block-title`);
                        if (axisEl) axisEl.textContent = block.title;
                        saveState();
                    }
                });
            });

            // Step configuration & drag reordering
            const selectedBlockObj = selectedBlockId ? state.blocks.find((b) => b.id === selectedBlockId) : null;
            if (selectedBlockObj && Array.isArray(selectedBlockObj.steps)) {
                container.querySelectorAll('[data-rwp-step-title]').forEach((input) => {
                    input.addEventListener('input', (e) => {
                        const stepId = input.getAttribute('data-rwp-step-title');
                        const step = selectedBlockObj.steps.find((s) => s.id === stepId);
                        if (step) {
                            step.title = e.target.value;
                            saveState();
                        }
                    });
                });

                container.querySelectorAll('[data-rwp-step-minutes]').forEach((input) => {
                    input.addEventListener('change', (e) => {
                        const stepId = input.getAttribute('data-rwp-step-minutes');
                        const step = selectedBlockObj.steps.find((s) => s.id === stepId);
                        if (step) {
                            step.minutes = Math.max(1, parseInt(e.target.value, 10) || 1);
                            render();
                        }
                    });
                });

                container.querySelectorAll('[data-rwp-step-per-participant]').forEach((checkbox) => {
                    checkbox.addEventListener('change', (e) => {
                        const stepId = checkbox.getAttribute('data-rwp-step-per-participant');
                        const step = selectedBlockObj.steps.find((s) => s.id === stepId);
                        if (step) {
                            step.perParticipant = Boolean(e.target.checked);
                            render();
                        }
                    });
                });

                container.querySelectorAll('[data-rwp-step-per-group]').forEach((checkbox) => {
                    checkbox.addEventListener('change', (e) => {
                        const stepId = checkbox.getAttribute('data-rwp-step-per-group');
                        const step = selectedBlockObj.steps.find((s) => s.id === stepId);
                        if (step) {
                            step.perGroup = Boolean(e.target.checked);
                            render();
                        }
                    });
                });

                container.querySelectorAll('[data-rwp-step-remove]').forEach((btn) => {
                    btn.addEventListener('click', (e) => {
                        e.stopPropagation();
                        if (!Array.isArray(selectedBlockObj.steps) || selectedBlockObj.steps.length <= 1) return;
                        const stepId = btn.getAttribute('data-rwp-step-remove');
                        const idx = selectedBlockObj.steps.findIndex((s) => s.id === stepId);
                        if (idx !== -1 && selectedBlockObj.steps.length > 1) {
                            selectedBlockObj.steps.splice(idx, 1);
                            render();
                        }
                    });
                });

                const addStepBtn = container.querySelector('[data-rwp-step-add]');
                if (addStepBtn) {
                    addStepBtn.addEventListener('click', () => {
                        selectedBlockObj.steps.push({
                            id: makeId('step'),
                            title: 'New step',
                            minutes: 10,
                            perParticipant: false,
                        });
                        render();
                    });
                }

                container.querySelectorAll('[data-rwp-step-move-top]').forEach((btn) => {
                    btn.addEventListener('click', (e) => {
                        e.stopPropagation();
                        const stepId = btn.getAttribute('data-rwp-step-move-top');
                        const idx = selectedBlockObj.steps.findIndex((s) => s.id === stepId);
                        if (idx > 0) {
                            const [moved] = selectedBlockObj.steps.splice(idx, 1);
                            selectedBlockObj.steps.unshift(moved);
                        }
                        openStepMenuId = null;
                        render();
                    });
                });

                container.querySelectorAll('[data-rwp-step-move-up]').forEach((btn) => {
                    btn.addEventListener('click', (e) => {
                        e.stopPropagation();
                        const stepId = btn.getAttribute('data-rwp-step-move-up');
                        const idx = selectedBlockObj.steps.findIndex((s) => s.id === stepId);
                        if (idx > 0) {
                            const [moved] = selectedBlockObj.steps.splice(idx, 1);
                            selectedBlockObj.steps.splice(idx - 1, 0, moved);
                        }
                        openStepMenuId = null;
                        render();
                    });
                });

                container.querySelectorAll('[data-rwp-step-move-down]').forEach((btn) => {
                    btn.addEventListener('click', (e) => {
                        e.stopPropagation();
                        const stepId = btn.getAttribute('data-rwp-step-move-down');
                        const idx = selectedBlockObj.steps.findIndex((s) => s.id === stepId);
                        if (idx >= 0 && idx < selectedBlockObj.steps.length - 1) {
                            const [moved] = selectedBlockObj.steps.splice(idx, 1);
                            selectedBlockObj.steps.splice(idx + 1, 0, moved);
                        }
                        openStepMenuId = null;
                        render();
                    });
                });

                container.querySelectorAll('[data-rwp-step-move-end]').forEach((btn) => {
                    btn.addEventListener('click', (e) => {
                        e.stopPropagation();
                        const stepId = btn.getAttribute('data-rwp-step-move-end');
                        const idx = selectedBlockObj.steps.findIndex((s) => s.id === stepId);
                        if (idx >= 0 && idx < selectedBlockObj.steps.length - 1) {
                            const [moved] = selectedBlockObj.steps.splice(idx, 1);
                            selectedBlockObj.steps.push(moved);
                        }
                        openStepMenuId = null;
                        render();
                    });
                });

                const stepsList = container.querySelector('[data-rwp-steps-list]');
                if (stepsList) {
                    container.querySelectorAll('[data-rwp-step-handle]').forEach((handle) => {
                        handle.addEventListener('pointerdown', (e) => {
                            e.preventDefault();
                            const stepId = handle.getAttribute('data-rwp-step-handle');
                            const row = handle.closest('[data-rwp-step-row]');
                            if (!row) return;

                            const startY = e.clientY;
                            let didDrag = false;

                            if (handle.setPointerCapture) {
                                try { handle.setPointerCapture(e.pointerId); } catch (_) {}
                            }

                            const onMove = (moveEvent) => {
                                if (Math.abs(moveEvent.clientY - startY) > 4) {
                                    didDrag = true;
                                    row.style.opacity = '0.75';
                                    openStepMenuId = null;
                                }
                                if (!didDrag || selectedBlockObj.steps.length < 2) return;

                                const idx = selectedBlockObj.steps.findIndex((s) => s.id === stepId);
                                if (idx === -1) return;
                                const rows = Array.from(stepsList.querySelectorAll('[data-rwp-step-row]'));
                                const currentRow = rows[idx];
                                if (!currentRow) return;

                                if (idx > 0) {
                                    const prevRect = rows[idx - 1].getBoundingClientRect();
                                    if (moveEvent.clientY < prevRect.top + prevRect.height / 2) {
                                        const [moved] = selectedBlockObj.steps.splice(idx, 1);
                                        selectedBlockObj.steps.splice(idx - 1, 0, moved);
                                        rows[idx - 1].before(currentRow);
                                        return;
                                    }
                                }
                                if (idx < selectedBlockObj.steps.length - 1) {
                                    const nextRect = rows[idx + 1].getBoundingClientRect();
                                    if (moveEvent.clientY > nextRect.top + nextRect.height / 2) {
                                        const [moved] = selectedBlockObj.steps.splice(idx, 1);
                                        selectedBlockObj.steps.splice(idx + 1, 0, moved);
                                        rows[idx + 1].after(currentRow);
                                    }
                                }
                            };

                            const onUp = () => {
                                row.style.opacity = '';
                                window.removeEventListener('pointermove', onMove);
                                window.removeEventListener('pointerup', onUp);
                                window.removeEventListener('pointercancel', onUp);
                                if (!didDrag) {
                                    openStepMenuId = openStepMenuId === stepId ? null : stepId;
                                }
                                render();
                            };

                            window.addEventListener('pointermove', onMove);
                            window.addEventListener('pointerup', onUp);
                            window.addEventListener('pointercancel', onUp);
                        });
                    });
                }
            }

            container.querySelectorAll('[data-rwp-round-up]').forEach((checkbox) => {
                checkbox.addEventListener('change', (e) => {
                    const blockId = checkbox.getAttribute('data-rwp-round-up');
                    const block = state.blocks.find((b) => b.id === blockId);
                    if (!block) return;
                    block.roundUpTo5 = Boolean(e.target.checked);
                    render();
                });
            });

            container.querySelectorAll('[data-rwp-remove]').forEach((btn) => {
                btn.addEventListener('click', () => {
                    const id = btn.getAttribute('data-rwp-remove');
                    state.blocks = state.blocks.filter((b) => b.id !== id);
                    if (selectedBlockId === id) selectedBlockId = null;
                    render();
                });
            });

            // Dragging:
            // - Dragging the already-selected block moves it before or after the previous/following block.
            // - Dragging otherwise shifts the whole workshop along the 07:00 - 19:00 time axis in 15-min increments.
            // - Clicking without dragging toggles block selection & details.
            const canvas = container.querySelector('[data-rwp-canvas]');
            const strip = container.querySelector('[data-rwp-strip]');
            if (canvas && strip) {
                strip.addEventListener('pointerdown', (e) => {
                    if (e.target.closest('[data-rwp-open-inserter]') || e.target.closest('[data-rwp-inserter-menu]')) return;
                    e.preventDefault();
                    const canvasRect = canvas.getBoundingClientRect();
                    if (canvasRect.width <= 0) return;

                    const initialClientX = e.clientX;
                    const initialStart = state.startMinutes;
                    const totalDuration = computeSchedule(state).totalDurationMinutes;
                    const totalDayMinutes = DAY_END_MINUTES - DAY_START_MINUTES;
                    const clickedBlockEl = e.target.closest('[data-rwp-select-block]');
                    const clickedBlockId = clickedBlockEl ? clickedBlockEl.getAttribute('data-rwp-select-block') : null;
                    const clickedBlockObj = clickedBlockId ? state.blocks.find((b) => b.id === clickedBlockId) : null;
                    const isEndBuffer = Boolean(clickedBlockObj && clickedBlockObj.type === 'end' && clickedBlockObj.category === 'buffer');
                    const isReorderingSelected = Boolean(
                        clickedBlockId &&
                        clickedBlockId === selectedBlockId &&
                        !isEndBuffer &&
                        state.blocks.length >= 2
                    );
                    let didDrag = false;

                    strip.classList.add('is-dragging');
                    if (isReorderingSelected && clickedBlockEl) {
                        clickedBlockEl.classList.add('is-dragging-block');
                    }
                    if (strip.setPointerCapture) {
                        try { strip.setPointerCapture(e.pointerId); } catch (_) {}
                    }

                    const onMove = (moveEvent) => {
                        const dx = moveEvent.clientX - initialClientX;
                        if (Math.abs(dx) > 4) didDrag = true;
                        if (!didDrag) return;

                        if (isReorderingSelected) {
                            const pointerMinutes = DAY_START_MINUTES + ((moveEvent.clientX - canvasRect.left) / canvasRect.width) * totalDayMinutes;
                            const schedule = computeSchedule(state);
                            const idx = state.blocks.findIndex((b) => b.id === clickedBlockId);
                            if (idx === -1) return;

                            const movedEl = strip.querySelector(`[data-rwp-select-block="${clickedBlockId}"]`);
                            if (idx > 0) {
                                const prev = schedule.blocks[idx - 1];
                                const prevMid = (prev.startMinutes + prev.endMinutes) / 2;
                                if (pointerMinutes < prevMid) {
                                    const [moved] = state.blocks.splice(idx, 1);
                                    state.blocks.splice(idx - 1, 0, moved);
                                    activeInserterIndex = null;
                                    showCustomInsertForm = false;
                                    if (movedEl && movedEl.previousElementSibling) {
                                        movedEl.previousElementSibling.before(movedEl);
                                    }
                                    return;
                                }
                            }
                            if (idx < state.blocks.length - 1) {
                                const next = schedule.blocks[idx + 1];
                                if (!(next.type === 'end' && next.category === 'buffer')) {
                                    const nextMid = (next.startMinutes + next.endMinutes) / 2;
                                    if (pointerMinutes > nextMid) {
                                        const [moved] = state.blocks.splice(idx, 1);
                                        state.blocks.splice(idx + 1, 0, moved);
                                        activeInserterIndex = null;
                                        showCustomInsertForm = false;
                                        if (movedEl && movedEl.nextElementSibling) {
                                            movedEl.nextElementSibling.after(movedEl);
                                        }
                                    }
                                }
                            }
                            return;
                        }

                        const deltaMinutes = (dx / canvasRect.width) * totalDayMinutes;
                        const nextStart = clampStartMinutes(initialStart + deltaMinutes, totalDuration);
                        if (nextStart !== state.startMinutes) {
                            state.startMinutes = nextStart;
                            const nextLeftPct = ((nextStart - DAY_START_MINUTES) / totalDayMinutes) * 100;
                            strip.style.left = nextLeftPct + '%';
                            const rangeEl = container.querySelector('[data-rwp-time-range]');
                            if (rangeEl) {
                                const currentSchedule = computeSchedule(state);
                                rangeEl.textContent = formatSummaryReadout(
                                    formatTime(nextStart),
                                    formatTime(nextStart + totalDuration),
                                    totalDuration,
                                    currentSchedule.coreWorkshopMinutes,
                                    currentSchedule.breaksMinutes,
                                    currentSchedule.bufferMinutes
                                );
                            }
                        }
                    };

                    const onUp = () => {
                        strip.classList.remove('is-dragging');
                        if (clickedBlockEl) clickedBlockEl.classList.remove('is-dragging-block');
                        window.removeEventListener('pointermove', onMove);
                        window.removeEventListener('pointerup', onUp);
                        window.removeEventListener('pointercancel', onUp);
                        if (didDrag) {
                            justFinishedDrag = true;
                            setTimeout(() => { justFinishedDrag = false; }, 0);
                        } else if (clickedBlockId) {
                            selectedBlockId = selectedBlockId === clickedBlockId ? null : clickedBlockId;
                        }
                        render();
                    };

                    window.addEventListener('pointermove', onMove);
                    window.addEventListener('pointerup', onUp);
                    window.addEventListener('pointercancel', onUp);
                });
            }
        }

        const onDocumentClick = (e) => {
            if (justFinishedDrag) return;
            if (openStepMenuId && !e.target.closest('[data-rwp-step-menu-container]')) {
                openStepMenuId = null;
                render();
                return;
            }
            if (!selectedBlockId && activeInserterIndex === null && !showCustomInsertForm) return;
            if (
                e.target.closest('[data-rwp-strip]') ||
                e.target.closest('[data-rwp-details-panel]') ||
                e.target.closest('[data-rwp-inserter-panel]') ||
                e.target.closest('[data-rwp-inserter-menu]')
            ) {
                return;
            }
            selectedBlockId = null;
            activeInserterIndex = null;
            showCustomInsertForm = false;
            render();
        };
        document.addEventListener('click', onDocumentClick);

        render();

        return {
            getState: () => computeSchedule(state),
            exportJSON: () => buildExportPayload(state),
            clearSelection: () => {
                if (
                    !selectedBlockId &&
                    activeInserterIndex === null &&
                    !showCustomInsertForm &&
                    !openDropdown &&
                    !openStepMenuId &&
                    !showActivityInfoModal &&
                    !showNewConfirmModal &&
                    !toastState
                ) {
                    return;
                }
                selectedBlockId = null;
                activeInserterIndex = null;
                showCustomInsertForm = false;
                openDropdown = null;
                openStepMenuId = null;
                showActivityInfoModal = false;
                showNewConfirmModal = false;
                clearToast();
                render({ persist: false });
            },
            destroy: () => {
                clearToast();
                document.removeEventListener('click', onDocumentClick);
                container.innerHTML = '';
            },
        };
    }

    const WorkshopPlannerCore = {
        DAY_START_MINUTES,
        DAY_END_MINUTES,
        SNAP_MINUTES,
        COCREATION_PRESETS,
        createDefaultWorkshop,
        calculateGroupCount,
        calculateStepMinutes,
        calculateDuration,
        computeSchedule,
        buildExportPayload,
        buildMarkdownTable,
        importJSON,
        mount,
    };

    global.WorkshopPlannerCore = WorkshopPlannerCore;

    // Alpine lightbox wrapper for raccoon-raumnebenan website embedding (CSP-safe)
    document.addEventListener('alpine:init', () => {
        if (!global.Alpine) return;
        global.Alpine.data('workshopPlannerLightbox', (config = {}) => ({
            isOpen: false,
            lastTrigger: null,
            instance: null,

            init() {
                if (this.$refs && this.$refs.plannerRoot) {
                    this.instance = WorkshopPlannerCore.mount(this.$refs.plannerRoot, config);
                }
            },

            open() {
                const trigger = document.activeElement;
                this.lastTrigger =
                    trigger instanceof HTMLElement && trigger !== document.body ? trigger : null;
                this.isOpen = true;
                this.$nextTick(() => {
                    if (this.$refs && this.$refs.closePlanner) {
                        this.$refs.closePlanner.focus();
                    }
                });
            },

            close() {
                if (!this.isOpen) return;
                this.isOpen = false;
                if (this.instance && typeof this.instance.clearSelection === 'function') {
                    this.instance.clearSelection();
                }
                const trigger = this.lastTrigger;
                this.lastTrigger = null;
                if (!trigger || !trigger.isConnected) return;
                this.$nextTick(() => trigger.focus());
            },

            closeIfOpen() {
                if (this.isOpen) {
                    this.close();
                }
            },
        }));
    });
})(window);

}
