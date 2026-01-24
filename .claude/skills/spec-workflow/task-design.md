# Designing Tasks for Context-less Sub-agents

Sub-agents receive ONLY the task description you provide. They have no memory of the conversation, no knowledge of other tasks, and no awareness of the broader feature. Each task must be a self-contained "mission packet."

## Mission Packet Structure

Every bead description should follow this structure:

```
[ONE-LINE SUMMARY]

## Context
[2-3 sentences explaining the feature this is part of and why this task matters]

## Objective
[Clear statement of the deliverable]

## Files to Read First
[Paths the sub-agent should read to understand patterns and context]
- `/path/to/similar/implementation.ts` - [why read this]
- `/path/to/types.ts` - [why read this]

## Files to Create/Modify
| Action | Path | Purpose |
|--------|------|---------|
| Create | `/path/to/new.ts` | [what this file does] |
| Modify | `/path/to/existing.ts` | [what changes needed] |

## Requirements
[Numbered list of specific requirements]
1. [Requirement with technical detail]
2. [Requirement with technical detail]

## Patterns to Follow
[Specific code patterns from the codebase]
- Auth pattern: Use `getUser()` from `/lib/auth/server.ts`
- API pattern: Follow structure in `/app/api/user/preferences/route.ts`
- Type pattern: Export types from `/lib/types/[name].ts`

## Verification
[How to confirm the task is complete]
- [ ] [Specific test to run]
- [ ] [Specific behavior to verify]

## Do NOT
[Explicit things to avoid]
- Do not modify [specific files]
- Do not add [specific features] - that's out of scope
- Do not run the full test suite - only run [specific tests]
```

## Example: API Endpoint Task

```
Implement GET /api/user/subscription endpoint

## Context
Part of Lemon Squeezy payment integration (Phase 2). Users need to check their subscription tier to see what features they can access. The frontend will call this to conditionally show Pro features.

## Objective
Create an API endpoint that returns the current user's subscription status.

## Files to Read First
- `/lib/auth/server.ts` - auth pattern with getUser()
- `/app/api/user/preferences/route.ts` - similar GET endpoint pattern
- `/lib/types/preferences.ts` - type export pattern
- `/lib/supabase/client.ts` - database query pattern

## Files to Create/Modify
| Action | Path | Purpose |
|--------|------|---------|
| Create | `/lib/types/subscription.ts` | Type definitions |
| Create | `/app/api/user/subscription/route.ts` | API endpoint |

## Requirements
1. Export `SubscriptionStatus` type: `{ tier: 'free' | 'pro', expiresAt?: string, features: string[] }`
2. GET handler uses `getUser()` for authentication
3. Returns 401 with `{ error: 'Unauthorized' }` if not authenticated
4. Queries `subscriptions` table by user_id
5. If no subscription found, return `{ tier: 'free', features: ['basic_briefs'] }`
6. If subscription found and active, return `{ tier: 'pro', expiresAt: subscription.expires_at, features: ['basic_briefs', 'unlimited_sources', 'priority_support'] }`
7. If subscription expired, return `{ tier: 'free', features: ['basic_briefs'] }`

## Patterns to Follow
- Auth: `const user = await getUser(); if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });`
- Response: `return NextResponse.json(data);`
- Database: `const { data } = await supabase.from('subscriptions').select('*').eq('user_id', user.id).single();`

## Verification
- [ ] `curl localhost:3000/api/user/subscription` without auth returns 401
- [ ] With valid session, returns subscription object with tier field
- [ ] TypeScript compiles without errors

## Do NOT
- Do not create the subscriptions table - that's a separate task
- Do not implement POST/PATCH - only GET for now
- Do not add caching - keep it simple
```

## Parallelization Guidelines

Tasks can run in parallel when:
1. They touch different files
2. They don't depend on each other's output
3. They don't need to import from each other

Tasks must be serial when:
1. One creates types/interfaces the other imports
2. One creates database tables the other queries
3. One creates components the other uses

## Dependency Modeling with Beads

```bash
# Create tasks
bd create "TG1: Database schema" -t task -p 1
bd create "TG2: Type definitions" -t task -p 1
bd create "TG3: API endpoints" -t task -p 1
bd create "TG4: Frontend components" -t task -p 1

# Model dependencies
bd dep add infogator-tg3 infogator-tg1  # API depends on DB
bd dep add infogator-tg3 infogator-tg2  # API depends on types
bd dep add infogator-tg4 infogator-tg3  # Frontend depends on API

# Now bd ready will only show TG1 and TG2 initially
```

## Common Pitfalls

1. **Vague objectives**: "Implement the API" vs "Create GET /api/subscription returning user tier"
2. **Missing file paths**: Sub-agent won't know where to look
3. **Assuming context**: Sub-agent doesn't know what other tasks exist
4. **No verification steps**: Sub-agent won't know when they're done
5. **Overly broad scope**: Better to have more smaller tasks than fewer large ones
