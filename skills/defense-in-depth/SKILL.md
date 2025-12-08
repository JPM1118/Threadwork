# Defense-in-Depth Skill

Make bugs "structurally impossible" by validating at every layer data traverses.

## Core Principle

**VALIDATE AT EVERY LAYER**

Don't assume data is valid just because it passed a previous check. Each layer defends itself.

## When to Use This Skill

Use this skill when:
- Implementing any feature that handles external data
- Adding validation after fixing a bug
- Reviewing code for robustness
- Designing API boundaries
- After root-cause analysis reveals missing validation

## The Four Validation Layers

```
┌─────────────────────────────────────────────────────────────┐
│                  Defense-in-Depth Layers                     │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Layer 1: ENTRY POINT VALIDATION                            │
│     ↓     Reject invalid input at API boundaries            │
│                                                             │
│  Layer 2: BUSINESS LOGIC VALIDATION                         │
│     ↓     Ensure semantic correctness                       │
│                                                             │
│  Layer 3: ENVIRONMENT GUARDS                                │
│     ↓     Prevent dangerous operations in contexts          │
│                                                             │
│  Layer 4: DEBUG INSTRUMENTATION                             │
│           Capture context for forensic analysis             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Layer 1: Entry Point Validation

**Where:** API endpoints, message handlers, file parsers, CLI inputs

**Purpose:** Reject malformed data before it enters the system

### What to Validate

| Check | Example |
|-------|---------|
| Required fields present | `if (!request.userId) throw ValidationError` |
| Types are correct | `if (typeof amount !== 'number')` |
| Values in range | `if (age < 0 \|\| age > 150)` |
| Format is valid | `if (!email.match(emailRegex))` |
| Size within limits | `if (file.size > MAX_FILE_SIZE)` |

### Implementation Pattern

```typescript
// API endpoint - FIRST line of defense
app.post('/api/orders', (req, res) => {
  // Validate EVERYTHING before proceeding
  const errors = [];

  if (!req.body.userId) errors.push('userId is required');
  if (!req.body.items?.length) errors.push('items cannot be empty');
  if (typeof req.body.total !== 'number') errors.push('total must be a number');
  if (req.body.total < 0) errors.push('total cannot be negative');

  if (errors.length > 0) {
    return res.status(400).json({ errors });
  }

  // Only now is data safe to process
  processOrder(req.body);
});
```

### Key Principle

**Reject fast, reject early.** Invalid data should never get past this layer.

## Layer 2: Business Logic Validation

**Where:** Service functions, domain models, state transitions

**Purpose:** Ensure semantic correctness beyond basic format

### What to Validate

| Check | Example |
|-------|---------|
| Business rules | `if (order.total !== sum(items))` |
| State transitions | `if (order.status !== 'pending')` |
| Relationships | `if (!user.canAccessAccount(account))` |
| Invariants | `if (balance < 0)` |

### Implementation Pattern

```typescript
// Service layer - SECOND line of defense
class OrderService {
  async createOrder(orderData: OrderInput): Promise<Order> {
    // Even though API validated, check again
    // Different code paths (tests, internal calls) might skip API

    if (!orderData.userId) {
      throw new Error('OrderService: userId required - this should not happen');
    }

    // Business rule validation
    const user = await this.userRepo.find(orderData.userId);
    if (!user.isActive) {
      throw new BusinessError('User account is not active');
    }

    if (!user.canPlaceOrders) {
      throw new BusinessError('User is not authorized to place orders');
    }

    // Proceed with valid data
    return this.orderRepo.create(orderData);
  }
}
```

### Key Principle

**Don't trust the caller.** Even internal code can have bugs.

## Layer 3: Environment Guards

**Where:** Before destructive operations, in test/prod switches, at security boundaries

**Purpose:** Prevent dangerous operations in specific contexts

### What to Guard

| Danger | Guard |
|--------|-------|
| Deleting production data | `if (process.env.NODE_ENV === 'production')` |
| External API calls in tests | `if (isTestEnvironment()) return mock` |
| Admin operations | `if (!user.isAdmin)` |
| Dangerous defaults | `if (!explicitlyEnabled)` |

### Implementation Pattern

```typescript
// Database operations - THIRD line of defense
class Database {
  async deleteAll(table: string): Promise<void> {
    // NEVER allow in production without explicit flag
    if (process.env.NODE_ENV === 'production') {
      if (!process.env.ALLOW_DESTRUCTIVE_OPS) {
        throw new Error(
          'deleteAll blocked in production. ' +
          'Set ALLOW_DESTRUCTIVE_OPS=true if intentional.'
        );
      }
      // Log for audit trail
      console.warn(`DANGEROUS: deleteAll(${table}) in production`);
    }

    // Additional confirmation for large deletes
    const count = await this.count(table);
    if (count > 1000) {
      throw new Error(
        `deleteAll would affect ${count} rows. ` +
        'Use deleteInBatches for large deletions.'
      );
    }

    return this.execute(`DELETE FROM ${table}`);
  }
}
```

### Key Principle

**Dangerous operations require explicit intent.** Make it hard to cause harm accidentally.

## Layer 4: Debug Instrumentation

**Where:** Critical paths, error handlers, state changes

**Purpose:** Capture context for forensic analysis when things go wrong

### What to Instrument

| Event | Instrumentation |
|-------|-----------------|
| Unexpected state | Log full state snapshot |
| Caught exceptions | Log exception + context |
| State transitions | Log before/after |
| External calls | Log request + response |

### Implementation Pattern

```typescript
// State transitions - FOURTH line of defense
class StateMachine {
  transition(from: State, to: State, context: any): void {
    // Capture everything for debugging
    const snapshot = {
      timestamp: new Date().toISOString(),
      from,
      to,
      context: JSON.stringify(context),
      stack: new Error().stack,
    };

    // Validate transition is legal
    if (!this.isValidTransition(from, to)) {
      console.error('Invalid state transition:', snapshot);
      throw new Error(`Cannot transition from ${from} to ${to}`);
    }

    // Log for audit trail
    console.log('State transition:', snapshot);

    this.currentState = to;
  }
}
```

### Key Principle

**When something goes wrong, you need to know exactly what happened.** Instrument proactively.

## Why All Four Layers?

Each layer catches different failure modes:

| Layer | Catches |
|-------|---------|
| Entry Point | Malformed external data |
| Business Logic | Semantic errors, invalid state |
| Environment | Wrong environment, missing permissions |
| Debug | Provides forensic data when other layers fail |

### Why Not Just Entry Point?

- Tests may bypass API layer
- Internal services call each other
- Different code paths exist
- Refactoring may move validation

### Why Not Just Business Logic?

- Performance (reject fast)
- Clear error messages at boundary
- Security (don't leak internal details)

### Why All Layers?

**Because you can't predict which code path will be taken.** Defense-in-depth means bugs hit walls at every layer.

## Implementation Checklist

When implementing a feature, verify:

### Entry Point
- [ ] All required fields checked
- [ ] Types validated
- [ ] Values within bounds
- [ ] Format correct
- [ ] Size limited
- [ ] Clear error messages

### Business Logic
- [ ] Business rules enforced
- [ ] State transitions validated
- [ ] Relationships verified
- [ ] Invariants maintained
- [ ] Authorization checked

### Environment Guards
- [ ] Production safeguards in place
- [ ] Test isolation maintained
- [ ] Admin operations protected
- [ ] Dangerous defaults disabled

### Debug Instrumentation
- [ ] Critical paths logged
- [ ] State changes captured
- [ ] Errors include context
- [ ] Audit trail exists

## Integration with Other Skills

### After Root Cause Tracing

When you find a root cause, add defense-in-depth:

```bash
bd --no-daemon edit {task-id} --notes "
FIX APPLIED:
- Root cause: Missing validation in API layer
- Layer 1 (Entry): Added userId validation
- Layer 2 (Business): Added secondary check in OrderService
- Layer 3 (Guard): Added production safeguard for bulk operations
- Layer 4 (Debug): Added logging at state transitions
"
```

### During Code Review

Reviewer should check:
- Is validation at entry point?
- Is validation repeated in business logic?
- Are dangerous operations guarded?
- Is there debug instrumentation?

## Error Handling

| Situation | Response |
|-----------|----------|
| Validation fails at Layer 1 | Return 400 with clear message |
| Validation fails at Layer 2 | Log + throw business error |
| Environment guard triggers | Log + throw with explanation |
| Debug reveals issue | Use logs to trace root cause |

## Common Anti-Patterns

### Anti-Pattern 1: Validation Only at Entry

```
❌ WRONG: API validates, service trusts blindly
✓ RIGHT: Both validate independently
```

### Anti-Pattern 2: Generic Error Messages

```
❌ WRONG: throw new Error('Invalid input')
✓ RIGHT: throw new Error('userId must be a positive integer, got: -5')
```

### Anti-Pattern 3: Missing Production Guards

```
❌ WRONG: deleteAll() works the same in all environments
✓ RIGHT: deleteAll() requires explicit flag in production
```

### Anti-Pattern 4: No Audit Trail

```
❌ WRONG: State changes silently
✓ RIGHT: State changes logged with context
```
