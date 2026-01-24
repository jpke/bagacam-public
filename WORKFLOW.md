# Spec-Driven Development Workflow

A structured approach to implementing features that emphasizes planning before execution, human approval gates, and parallel implementation.

## Quick Start

**In Claude Code (local)**: Say "let's spec this out" or use `/spec [description]`

**In Claude Code (web)**: Share this document and say "follow the workflow in WORKFLOW.md to implement [feature]"

---

## Bug Fixes vs Feature Implementation

When `/spec` is triggered but the user intent is **bug fixes** rather than feature implementation:

1. **Skip the full spec workflow** - Bug fixes don't need spec.md/tasks.md
2. **Create beads for each bug** - Use `bd create --type=bug`
3. **ALWAYS delegate to sub-agents** - Never implement bugs directly yourself
4. **Use Sonnet model** for sub-agents - Cost-effective for focused bug fixes
5. **Provide mission packets** - Each bug fix needs context, files, and verification

**Bug Fix Mission Packet Format:**
```
Fix: [Bug Title]

## Bug Description
[What's broken and why]

## Root Cause
[Where the bug originates - file:line if known]

## Files to Read First
- `/path/to/buggy.ts` - [context]

## Fix Required
[Specific changes needed]

## Verification
- [ ] [How to verify the fix works]
```

**Example sub-agent launch for bug fix:**
```typescript
Task tool with:
- subagent_type: "executor"
- model: "sonnet"
- prompt: [mission packet above]
```

---

## Workflow Phases

### Phase 1: Intent Capture

**Trigger**: User describes a feature or references roadmap items.

**Actions**:
1. If referencing roadmap, find and read `roadmap.md` from `specs/product/`
2. Create spec folder: `specs/features/YYYY-MM-DD-kebab-name/`
3. Create subfolders: `planning/`, `planning/visuals/`, `verification/`
4. Save raw intent to `planning/initialization.md`

### Phase 2: Spec Shaping (Interactive)

**Goal**: Gather requirements through targeted questions.

**Context Files to Read** from `specs/product/`:
- `mission.md` - product purpose and users
- `roadmap.md` - what's built, what's next
- `tech-stack.md` - technologies available

**Assess Clarity First**:
- If intent is very clear with sufficient detail, few or no questions may be needed
- If intent is vague or complex, many questions across multiple rounds may be needed
- Use judgment - ask as many questions as needed to thoroughly understand

**Question Guidelines**:
- Frame as "I'm assuming X, is that correct?"
- Propose sensible defaults the user can confirm or correct
- Include question about exclusions/out-of-scope

**Always Include**:
```
**Existing Code Reuse:**
Are there existing features with similar patterns we should reference?
- UI components to reuse
- Backend logic to follow
- API patterns to match
Please provide file paths if they exist.

**Visual Assets:**
Do you have mockups or wireframes?
If yes, place them in: `[spec-path]/planning/visuals/`
```

**After User Answers**:
1. Check `planning/visuals/` for files (regardless of what user said)
2. Analyze any visuals found
3. Evaluate if you have enough information to create a thorough spec
4. If gaps remain, ask follow-up questions - continue until confident
5. Avoid endless loops, but don't artificially limit yourself
6. Save to `planning/requirements.md`

### Phase 3: Spec & Tasks Creation

**Spec Document** (`spec.md`):
```markdown
# Specification: [Feature Name]

## Goal
[1-2 sentences]

## User Stories
- As a [user], I want [action] so that [benefit]

## Specific Requirements
**[Requirement Name]**
- [Up to 8 bullets with technical detail]

## Visual Design
**`planning/visuals/[file]`**
- [UI elements to implement]

## Existing Code to Leverage
**[Component/Pattern]** - `/path/to/file.ts`
- [How to reuse it]

## Out of Scope
- [Things NOT to build]
```

**Tasks Document** (`tasks.md`):
- Group tasks by specialization (DB, API, Frontend)
- Identify dependencies between groups
- Design for parallel execution where possible
- Each task is a "mission packet" (see below)

### Phase 4: Human Approval Gate

**Present to User**:
```
## Spec Review

**Goal**: [summary]
**Requirements**: [bullet summary]
**Out of Scope**: [exclusions]

## Task Plan

### Wave 1 (Parallel - No Dependencies)
- Task Group 1: [name] - [files affected]
- Task Group 2: [name] - [files affected]

### Wave 2 (Parallel - After Wave 1)
- Task Group 3: [name] - depends on TG1

### Wave 3 (After Wave 2)
- Task Group 4: [name]

**Total Tasks**: [count]
**Estimated Complexity**: [S/M/L]

Ready to proceed? I'll create tracking issues and begin implementation.
```

**STOP and wait for approval.**

### Phase 5: Beads Creation

**CRITICAL: DO NOT SKIP THIS PHASE**

After user approval, you MUST create beads before any implementation:

1. Create beads for each task group using `bd create`
2. Set dependencies using `bd dep add`
3. Each bead description must be a complete "mission packet" (see task-design.md)

**NEVER jump directly to implementation after approval.** The approved plan means:
- ✅ Plan approved → Create beads → Launch sub-agents to implement
- ❌ Plan approved → Start writing code directly (WRONG!)

**NEVER implement beads yourself unless explicitly required.** Sub-agents should execute beads:
- ✅ Create beads → Launch sub-agents → Monitor progress
- ❌ Create beads → Implement yourself (WRONG!)

This phase ensures proper task tracking and enables parallel sub-agent execution.

**If `bd` (beads) is available**:
```bash
# Create task groups
bd create "[TG1 Name]" -t task -p 1
bd create "[TG2 Name]" -t task -p 1
bd create "[TG3 Name]" -t task -p 1

# Set dependencies
bd dep add [tg3-id] [tg1-id]  # TG3 depends on TG1
```

**If `bd` not available**:
- Use checkboxes in `tasks.md` to track progress

### Phase 6: Parallel Implementation

**Execution Loop**:
1. Check for ready tasks (`bd ready` or unchecked items with no pending dependencies)
2. For each ready task, launch sub-agent with mission packet
3. Sub-agents complete work and mark done
4. Check for newly unblocked tasks
5. Repeat until all done

**If Sub-agents Available**:
- Launch multiple agents in parallel for independent tasks
- Each agent gets full mission packet (no shared context)

**If No Sub-agents**:
- Execute tasks sequentially in main context

### Phase 7: Verification & Completion

1. Run relevant tests
2. If UI changes, verify with Playwright
3. Update `roadmap.md` to mark items complete
4. Report summary to user

---

## Mission Packet Format

Each task must be self-contained for context-less execution:

```
[ONE-LINE SUMMARY]

## Context
[Why this task exists, what feature it's part of]

## Objective
[Clear deliverable]

## Files to Read First
- `/path/to/pattern.ts` - [why to read this]
- `/path/to/types.ts` - [why to read this]

## Files to Create/Modify
| Action | Path | Purpose |
|--------|------|---------|
| Create | `/path/to/new.ts` | [what it does] |
| Modify | `/path/to/existing.ts` | [what changes] |

## Requirements
1. [Specific requirement with technical detail]
2. [Another requirement]

## Patterns to Follow
- Auth: Use `getUser()` from `/lib/auth/server.ts`
- API: Follow structure in `/app/api/example/route.ts`

## Verification
- [ ] [Test to run]
- [ ] [Behavior to check]

## Do NOT
- [Explicit things to avoid]
```

---

## Error Handling

**Sub-agent Failures**:
1. First: Retry with additional context
2. If persistent: Decompose into smaller tasks
3. If environmental: Escalate to user

**Environmental Issues** (escalate immediately):
- Missing MCP server
- External service down
- Missing required tool

---

## Parallel Execution Rules

**Can Parallelize When**:
- Tasks touch different files
- No import/export dependencies
- No shared database tables being created

**Must Be Serial When**:
- One creates types another imports
- One creates DB schema another queries
- One creates components another uses

---

## Directory Structure

```
specs/
├── product/
│   ├── mission.md          # Product purpose
│   ├── roadmap.md          # Features roadmap
│   └── tech-stack.md       # Technologies
├── features/
│   └── YYYY-MM-DD-feature-name/
│       ├── planning/
│       │   ├── initialization.md  # Raw user intent
│       │   ├── requirements.md    # Q&A and requirements
│       │   └── visuals/           # Mockups/wireframes
│       ├── spec.md                # Feature specification
│       ├── tasks.md               # Task breakdown
│       └── verification/          # Screenshots, test results
└── standards/                     # Optional coding standards
```

---

## Checklist Summary

- [ ] Intent captured in `initialization.md`
- [ ] Clarifying questions asked and answered
- [ ] Visual assets checked (regardless of user statement)
- [ ] Requirements saved to `requirements.md`
- [ ] Codebase searched for reusable patterns
- [ ] `spec.md` written with clear requirements
- [ ] `tasks.md` written with mission packets
- [ ] User approved spec and task plan
- [ ] Tasks created in tracking system
- [ ] Parallel execution waves identified
- [ ] Implementation complete
- [ ] Verification tests passing
- [ ] Roadmap updated
