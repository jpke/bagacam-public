---
name: spec-workflow
description: "Use when user wants to implement a feature, start a new phase, build something from the roadmap, or says 'next phase'. Guides spec-driven development from intent through parallel implementation."
---

# Spec-Driven Development Workflow

This skill guides the complete lifecycle from user intent to implemented feature. It emphasizes human approval before execution and parallel sub-agent implementation.

## Directory Structure

This workflow uses a `specs/` directory structure:

```
specs/
├── product/
│   ├── mission.md          # Product purpose
│   ├── roadmap.md          # Features roadmap
│   └── tech-stack.md       # Technologies
└── features/
    └── YYYY-MM-DD-feature-name/
        ├── planning/
        │   ├── initialization.md
        │   ├── requirements.md
        │   └── visuals/
        ├── spec.md
        ├── tasks.md
        └── verification/
```

## When This Skill Applies

Trigger this workflow when the user:
- Says "next phase", "start the next phase", "continue with the roadmap"
- Describes a feature to implement
- References specific roadmap items (e.g., "implement #16")
- Says "let's build X" or "I want to add Y"

## Bug Fixes vs Feature Implementation

When user intent turns out to be **bug fixes** rather than feature implementation:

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

## Workflow Phases

### Phase 1: Intent Capture
1. If user references roadmap, find and read `roadmap.md` from `specs/product/`
2. If user describes a feature directly, capture that description
3. Create spec folder: `specs/features/YYYY-MM-DD-kebab-name/`
4. Save raw intent to `planning/initialization.md`

### Phase 2: Spec Shaping (Interactive)
1. Read context files from `specs/product/`:
   - `mission.md` - product purpose
   - `roadmap.md` - what's done, what's next
   - `tech-stack.md` - technologies available

2. Assess clarity of intent:
   - If intent is very clear with sufficient detail, you may need few or no questions
   - If intent is vague or complex, you may need many questions across multiple rounds
   - Use your judgment - ask as many questions as needed to thoroughly understand

3. Generate clarifying questions with assumptions:
   - Frame as "I'm assuming X, is that correct?"
   - Propose sensible defaults the user can confirm or correct
   - Include visual asset request and code reuse question
   - **STOP and wait for user answers**

4. After answers:
   - Check for visuals in `planning/visuals/` (regardless of what user said)
   - Evaluate if you have enough information to create a thorough spec
   - If gaps remain, ask follow-up questions - continue until you're confident
   - Avoid endless loops, but don't artificially limit yourself

5. Save to `planning/requirements.md`

### Phase 3: Spec & Tasks Creation (No Approval Yet)
1. Search codebase for reusable patterns
2. Write `spec.md` following template (see reference.md)
3. Write `tasks.md` with detailed task groups
4. Design tasks for context-less sub-agents (see task-design.md)
5. Identify parallelizable vs. serial tasks

### Phase 4: Human Approval Gate
Present to user:
```
## Spec Review

[Summary of spec.md]

## Task Plan

[Task groups with dependencies]

### Parallel Execution Plan
- Wave 1 (parallel): [tasks with no deps]
- Wave 2 (parallel): [tasks depending on wave 1]
- ...

Ready to proceed? I'll create beads and begin implementation.
```

**STOP and wait for approval.**

### Phase 5: Beads Creation
**CRITICAL: DO NOT SKIP THIS PHASE**

After user approval, you MUST create beads before any implementation:

1. Create beads for each task group using `bd create`
2. Set dependencies using `bd dep add`
3. Each bead description must be a complete "mission packet" (see task-design.md)

**NEVER jump directly to implementation after approval.** The approved plan mode means:
- ✅ Plan approved → Create beads → Launch sub-agents to implement
- ❌ Plan approved → Start writing code directly (WRONG!)

**NEVER implement beads yourself unless explicitly required.** Sub-agents should execute beads:
- ✅ Create beads → Launch sub-agents → Monitor progress
- ❌ Create beads → Implement yourself (WRONG!)

This phase ensures proper task tracking and enables parallel sub-agent execution.

### Phase 6: Parallel Implementation
1. Check `bd ready` for unblocked tasks
2. Launch sub-agents in parallel for ready tasks
3. Sub-agents complete work and mark beads closed
4. As tasks complete, check for newly unblocked tasks
5. Repeat until all tasks done

### Phase 7: Verification & Completion
1. Run relevant tests
2. Verify with Playwright if UI changes
3. Update roadmap.md to mark items complete
4. Report summary to user

## Error Handling

When sub-agents fail:
1. First retry with additional context
2. If persistent, decompose into smaller tasks
3. If environmental issue (missing tool, service down), escalate to user
4. File beads for blockers rather than guessing

## Environment Adaptation

- **If `bd` available**: Use beads for task tracking
- **If `bd` not available**: Use tasks.md checkboxes
- **If sub-agents available**: Use parallel execution
- **If no sub-agents**: Execute sequentially in main context

## Reference Files

- `reference.md` - Templates for spec.md and tasks.md
- `task-design.md` - How to write tasks for context-less sub-agents
