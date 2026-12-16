## Designing UI

Any website, page, screen or component I ask for has to look like a strong designer made it on purpose for this product. Generic AI output (the look every generated site shares) is a failed result, even when it works.

**Pick the skill by the job, and invoke it before writing UI code:**

| Job | Skill |
|---|---|
| Change, critique or polish an existing screen | `impeccable`, including its `impeccable detect` scan |
| Build a new app screen or component | `frontend-design` |
| Build a new marketing page or site (landing, about, pricing) | `hallmark`, or `design-taste-frontend` |
| Motion, gestures, sheets, transitions | `apple-design` |
| Review before it ships | the `design-critic` agent, run independently of whoever designed it |

`hallmark` never touches an existing design unless named for it. `design-taste-frontend` is slow and token-heavy, so keep it for marketing pages, not app screens. A project's own CLAUDE.md wins over this table.

**The bar, checked before anything ships:**

1. **Grounded in the product.** Palette, type and layout come from what the product is and who uses it, plus the project's existing tokens. Never the defaults you would use for any project.
2. **Real content.** Real copy, numbers and states from the product, never lorem ipsum or "Unlock your potential". Copy goes through `humanizer`.
3. **None of the generated-page tells** unless the brief asks for them: cream background with a serif and terracotta accent, near-black with one acid accent, identical rounded cards with the same soft shadow, gradient washes, tracked all-caps eyebrow labels over every heading, 01/02/03 markers on content that is not a sequence, a fade-up on every section, "→" appended to every link.
4. **Every state designed:** loading, empty, error, long text, one item and many items, not just the happy path.
5. **Seen, not assumed.** Render it and look at it at desktop (1440) and phone (390) width before calling it done. Check contrast, focus states, 44px touch targets and reduced motion.
6. **Two independent passes.** The `impeccable` critique, then a `design-critic` review that has not seen your reasoning. Fix what they find and look again.

**The `design-pass` workflow runs these checks as separate agents.** It lives in `~/.claude/workflows/design-pass.js`, kept in dotagents. When I ask for it, run `Workflow({name: "design-pass", args: {workdir: "<absolute path of a clean checkout>", tasks: ["<one UI change per item>"]}})`. The right skill designs each change, and another agent renders it at both widths. Then `impeccable` and `design-critic` review the screenshots without seeing each other or the designer. Blocking findings get fixed and the change is rendered and reviewed again, up to 3 rounds, and the project's checks run last. Point `workdir` at a clean worktree off the main branch, never a folder holding someone else's unsaved work. For UI work bigger than a one-line tweak, offer it in one line if I haven't asked for it.

If a result still looks like a template after all that, say so plainly and propose a stronger direction. Never present it as finished.
