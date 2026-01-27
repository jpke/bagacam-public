# Spec Workflow Templates

## Spec.md Template

```markdown
# Specification: [Feature Name]

## Goal
[1-2 sentences describing the core objective]

## User Stories
- As a [user type], I want to [action] so that [benefit]
- [max 3 user stories]

## Specific Requirements

**[Requirement Name]**
- [Up to 8 concise bullets covering behavior, UX, data, edge cases]
- [Include technical approach notes where helpful]

[Repeat for up to 10 requirements]

## Visual Design
[If mockups provided]

**`planning/visuals/[filename]`**
- [Bullets describing specific UI elements to implement]

## Existing Code to Leverage

**[Component/Pattern Name]**
- Path: `[file path]`
- How to reuse: [specific guidance]

[Repeat for up to 5 code areas]

## Out of Scope
- [Explicit exclusions - things NOT to build]
- [Future enhancements to defer]
```

## Tasks.md Template

```markdown
# Task Breakdown: [Feature Name]

## Overview
Total Task Groups: [count]
Estimated Complexity: [XS/S/M/L/XL]

## Parallel Execution Plan

### Wave 1 (No Dependencies)
- Task Group 1: [name]
- Task Group 2: [name]

### Wave 2 (Depends on Wave 1)
- Task Group 3: [name] - depends on TG1
- Task Group 4: [name] - depends on TG1, TG2

### Wave 3 (Depends on Wave 2)
- Task Group 5: [name]

## Task Groups

### Task Group 1: [Name]
**Dependencies:** None
**Complexity:** [S/M/L]
**Can Parallelize With:** [other task groups]

#### Sub-tasks
- [ ] 1.1 [Specific task]
  - Details: [what to do]
  - Files: [paths to create/modify]
  - Pattern: [existing code to reference]
- [ ] 1.2 [Next task]
  - ...

#### Acceptance Criteria
- [Specific, verifiable criteria]
- [Tests to run]

#### Files Summary
| Action | Path |
|--------|------|
| Create | `/path/to/new/file.ts` |
| Modify | `/path/to/existing.ts` |

---

[Repeat for each task group]

## Testing Strategy
- Task groups 1-N: 2-8 focused tests each
- Integration tests: max 10 additional
- E2E tests: [specific flows to verify]
```

## Requirements.md Template

```markdown
# Spec Requirements: [Feature Name]

## Initial Description
[User's original intent verbatim]

## Requirements Discussion

### Clarifying Questions

**Q1:** [Question asked]
**A1:** [User's answer]

[Continue for all Q&A]

### Existing Code References
[From user's response about similar features]

**Similar Features Identified:**
- Feature: [Name] - Path: `[path]`
- Reuse opportunity: [description]

## Visual Assets

### Files Provided:
[Based on actual check of planning/visuals/]
- `[filename]`: [Description of contents]

### Visual Insights:
- [Key design elements to honor]
- [Fidelity level: mockup vs wireframe]

## Requirements Summary

### Functional Requirements
- [Core functionality]
- [User actions]
- [Data handling]

### Technical Considerations
- [Integration points]
- [Constraints]
- [Patterns to follow]

### Scope Boundaries
**In Scope:**
- [What will be built]

**Out of Scope:**
- [What won't be built]
```
