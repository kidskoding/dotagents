export const meta = {
  name: 'design-pass',
  description: 'Design, render, independently review and fix UI changes until they clear the design bar',
  whenToUse: 'Any UI change that has to look designed, not generated: new screens, redesigns, polish batches. Args: {workdir, tasks: [string], shots?}',
  phases: [
    { title: 'Design', detail: 'the right design skill builds each change' },
    { title: 'Render', detail: 'screenshots at 1440 and 390, every state' },
    { title: 'Review', detail: 'impeccable and design-critic, blind to each other and to the designer' },
    { title: 'Fix', detail: 'fix blocking findings, then render and review again' },
    { title: 'Ship check', detail: 'project checks and copy pass' },
  ],
}

const MAX_ROUNDS = 3
const workdir = args && args.workdir
const tasks = (args && args.tasks) || []
const shotsRoot = (args && args.shots) || `${workdir}/.design-pass`
if (!workdir || !tasks.length) throw new Error('design-pass needs args {workdir: "<absolute path of a clean checkout>", tasks: ["<one UI change per item>"]}')

const DESIGN = {
  type: 'object',
  properties: {
    skill: { type: 'string', description: 'design skill invoked for this change' },
    files: { type: 'array', items: { type: 'string' } },
    pages: { type: 'array', items: { type: 'string' }, description: 'URL paths where the change shows' },
    states: { type: 'array', items: { type: 'string' }, description: 'states to look at: default, empty, loading, error, long text, guest, phone' },
    summary: { type: 'string' },
  },
  required: ['skill', 'files', 'pages', 'states', 'summary'],
}
const RENDER = {
  type: 'object',
  properties: {
    screenshots: { type: 'array', items: { type: 'string' }, description: 'absolute PNG paths' },
    broken: { type: 'array', items: { type: 'string' }, description: 'ONLY real page failures: a page or state that did not load, crashed, threw errors or rendered visibly wrong. Empty when everything rendered.' },
    notes: { type: 'array', items: { type: 'string' }, description: 'observations, capture artifacts, setup details and anything that is not a page failure' },
  },
  required: ['screenshots', 'broken', 'notes'],
}
const REVIEW = {
  type: 'object',
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          severity: { type: 'string', enum: ['blocking', 'minor'] },
          where: { type: 'string' },
          problem: { type: 'string' },
          fix: { type: 'string' },
        },
        required: ['severity', 'where', 'problem', 'fix'],
      },
    },
    verdict: { type: 'string', enum: ['ships', 'needs-work'] },
  },
  required: ['findings', 'verdict'],
}
const CHECK = {
  type: 'object',
  properties: {
    passed: { type: 'boolean' },
    ran: { type: 'array', items: { type: 'string' } },
    failures: { type: 'array', items: { type: 'string' } },
  },
  required: ['passed', 'ran', 'failures'],
}

const render = (task, design, dir, i, round) =>
  agent(
    `Render this UI change and take screenshots. Work only in ${workdir}.

Change: ${task}
Pages: ${design.pages.join(', ')}
States to show: ${design.states.join(', ')}

Start the project's local site from ${workdir} the way its CLAUDE.md says, installing and building what it needs first. Only reuse a running server if you confirm it serves ${workdir}; if the usual port is taken by another checkout, serve on a free port instead. Leave the server running for the next round. Use a headless browser (Playwright or Chromium) to screenshot every page in every listed state at 1440x900 and 390x844, full page. Save PNGs in ${dir}/round-${round}/ with names like <page>-<state>-<width>.png. Open each image after saving. Put only real page failures in "broken"; capture artifacts (fixed bars drawn mid-page in full-page shots, dev toolbars, headless tooltip limits), setup details and other observations go in "notes". Do not change any project files.`,
    { label: `render:${i + 1}:r${round}`, phase: 'Render', schema: RENDER }
  )

const reviews = (task, design, shots, i, round) =>
  parallel([
    () =>
      agent(
        `Critique this UI change with the impeccable skill. Invoke it, run its critique on the changed files, and run \`impeccable detect\` on them. Work in ${workdir}; do not edit anything.

Change: ${task}
Changed files: ${design.files.join(', ')}
Screenshots (open every one): ${shots.join(', ')}

Judge it against the project's Designing UI rules and design tokens. Mark a finding blocking when it would make the screen look generic or AI-generated, breaks a project design rule, hurts readability or accessibility, or leaves a state undesigned. Everything else is minor. verdict is "ships" only with zero blocking findings.`,
        { label: `impeccable:${i + 1}:r${round}`, phase: 'Review', schema: REVIEW }
      ),
    () =>
      agent(
        `Review this UI change as an independent design critic. You have not seen the designer's reasoning, on purpose. Work in ${workdir}; do not edit anything.

Change: ${task}
Changed files: ${design.files.join(', ')}
Screenshots (open every one): ${shots.join(', ')}

Look for generic AI patterns, token or brand drift, weak hierarchy, cramped or broken phone layout, missing states, low contrast and copy that sounds machine-written. Mark a finding blocking when it would stop a careful designer shipping it. verdict is "ships" only with zero blocking findings.`,
        { label: `critic:${i + 1}:r${round}`, phase: 'Review', schema: REVIEW, agentType: 'design-critic' }
      ),
  ])

const results = []
for (let i = 0; i < tasks.length; i++) {
  const task = tasks[i]
  const dir = `${shotsRoot}/task-${i + 1}`
  log(`Task ${i + 1}/${tasks.length}: ${task.slice(0, 80)}`)

  const design = await agent(
    `Make this UI change in ${workdir} (work only there).

Change: ${task}

Pick the design skill for the job from the Designing UI rules in CLAUDE.md and invoke it before writing code. Use the project's existing tokens and components. Write real copy from the product, never placeholders, and run the humanizer skill on any new copy. Design every state the change touches, not only the happy path. Do not commit. Report the files you changed, the URL paths where the change shows, and the states a reviewer must look at.`,
    { label: `design:${i + 1}`, phase: 'Design', schema: DESIGN }
  )
  if (!design) {
    results.push({ task, status: 'design agent failed' })
    continue
  }

  let round = 1
  let open = []
  let shots = []
  let lastRender = null
  while (true) {
    const r = await render(task, design, dir, i, round)
    lastRender = r
    shots = (r && r.screenshots) || []
    const [imp, critic] = await reviews(task, design, shots, i, round)
    const missing = [imp, critic].filter((x) => !x).length
    open = [imp, critic]
      .filter(Boolean)
      .flatMap((x) => x.findings.filter((f) => f.severity === 'blocking'))
      .concat(((r && r.broken) || []).map((b) => ({ severity: 'blocking', where: 'render', problem: b, fix: 'make it load and render' })))
    if (missing) log(`Task ${i + 1} round ${round}: ${missing} reviewer(s) returned nothing, treated as not passed`)
    if (!open.length && !missing) break
    if (round >= MAX_ROUNDS) {
      log(`Task ${i + 1}: ${open.length} blocking finding(s) still open after ${MAX_ROUNDS} rounds`)
      break
    }
    if (open.length) await agent(
      `Fix these blocking design findings in ${workdir} (work only there). They come from two reviewers who looked at screenshots of the change.

Change: ${task}
Findings:
${open.map((f, n) => `${n + 1}. [${f.where}] ${f.problem} -> ${f.fix}`).join('\n')}

Fix the cause, not the symptom. If a finding is wrong for this project, leave it and say why in one line. Keep using the project's tokens and run humanizer on any copy you change. Do not commit.`,
      { label: `fix:${i + 1}:r${round}`, phase: 'Fix' }
    )
    round++
  }

  results.push({ task, skill: design.skill, files: design.files, rounds: round, screenshots: shots, render_notes: (lastRender && lastRender.notes) || [], open_blocking: open, status: open.length ? 'needs-work' : 'ships' })
}

phase('Ship check')
const check = await agent(
  `In ${workdir}, run the project's checks for what changed, as its CLAUDE.md's CI table says (for a web change that is the web check; run the Python or Markdown check if those files changed too). Fix only mechanical failures (formatting, a type error, an unused import) and rerun. Do not change design. Report what you ran and what still fails.`,
  { label: 'ship-check', phase: 'Ship check', schema: CHECK }
)

return { tasks: results, checks: check }
