# Beads Task Visualizer - Design Document

**Author:** Claude (with user direction)
**Date:** 2024-12-08
**Status:** Draft

## Problem Statement

Developers using Beads for task tracking need a visual way to see their epics, tasks, status, and progress. The CLI is powerful but doesn't provide an at-a-glance view of work state.

## Goals

- Display Beads epics and tasks in a visual Kanban board
- Show full task hierarchy (epic → tasks → task details)
- Use real Beads data from the CLI (not mock data)
- Provide quick overview of work status (ready, in_progress, closed, blocked)

## Non-Goals

- Real-time updates (refresh manually or on interval)
- Editing tasks through the UI (use CLI for that)
- Multi-repo support (single repo at a time)

## Background

### Existing Implementation

The beads-visualizer project has been scaffolded with:
- React 18 + Vite for fast development
- Basic project structure in `examples/beads-visualizer/`

### Constraints

- Must work with Beads CLI v0.29.0+
- No external database - reads directly from Beads
- Should work in any git repo with Beads initialized

## Proposed Solution

### Overview

A React single-page application that:
1. Runs a shell script to export Beads data to JSON
2. Fetches the JSON and renders a Kanban board
3. Shows expandable task cards with full details

### Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     React Frontend                          │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐           │
│  │   Ready     │ │ In Progress │ │   Closed    │  Columns  │
│  │ ┌─────────┐ │ │ ┌─────────┐ │ │ ┌─────────┐ │           │
│  │ │Task Card│ │ │ │Task Card│ │ │ │Task Card│ │  Cards    │
│  │ └─────────┘ │ │ └─────────┘ │ │ └─────────┘ │           │
│  └─────────────┘ └─────────────┘ └─────────────┘           │
└─────────────────────────────────────────────────────────────┘
                          ↑
                    fetch('/data/beads.json')
                          ↑
┌─────────────────────────────────────────────────────────────┐
│  scripts/export-beads.sh                                    │
│  └─→ bd --no-daemon list (get IDs)                         │
│  └─→ bd --no-daemon show --json <ids> (get full data)      │
│  └─→ Output: public/data/beads.json                        │
└─────────────────────────────────────────────────────────────┘
                          ↑
┌─────────────────────────────────────────────────────────────┐
│  Beads Database (.beads/beads.db)                          │
└─────────────────────────────────────────────────────────────┘
```

### Key Components

#### Component 1: Data Export Script

**Purpose:** Generate JSON from Beads CLI
**Location:** `scripts/export-beads.sh`
**Output:** `public/data/beads.json`

```bash
#!/bin/bash
# Export all Beads issues to JSON for the visualizer
bd --no-daemon show --json $(bd --no-daemon list --format '{{.ID}}' | tr '\n' ' ') > public/data/beads.json
```

#### Component 2: Kanban Board

**Purpose:** Main visualization container
**Location:** `src/components/KanbanBoard.jsx`
**Responsibilities:**
- Fetch beads.json on load
- Group tasks by status
- Render columns for each status

#### Component 3: Task Card

**Purpose:** Display individual task
**Location:** `src/components/TaskCard.jsx`
**Features:**
- Show title, ID, priority badge
- Expandable to show description, design, acceptance criteria, notes
- Visual indicator for blocked status

#### Component 4: Epic Header

**Purpose:** Display epic summary above tasks
**Location:** `src/components/EpicHeader.jsx`
**Features:**
- Epic title and description
- Progress bar (tasks completed / total)
- Acceptance criteria

## Design Decisions

### Decision 1: Data Fetching Strategy

**Options:**
1. Express API server - runs bd commands on demand
2. Static JSON export - shell script generates JSON, frontend reads it
3. WebSocket/SSE - real-time updates from bd daemon

**Decision:** Static JSON export (Option 2)

**Rationale:**
- Simplest to implement
- No additional server process
- Works offline once exported
- User chose this approach

**Trade-offs:** Must manually refresh data (run export script)

### Decision 2: Kanban Column Organization

**Options:**
1. Status columns: ready, in_progress, blocked, closed
2. Priority columns: P0, P1, P2, P3
3. Type columns: epic, task, bug

**Decision:** Status columns (Option 1)

**Rationale:**
- Most intuitive for workflow tracking
- Matches Beads status model
- Clear visual of work state

### Decision 3: Task Card Expansion

**Options:**
1. Modal popup for details
2. Inline expansion (accordion)
3. Side panel

**Decision:** Inline expansion (Option 2)

**Rationale:**
- Keeps context visible
- No modal management complexity
- Natural reading flow

## Implementation Plan

1. **Data layer** - Export script + JSON fetching
2. **Components** - KanbanBoard, TaskCard, EpicHeader
3. **Styling** - Clean Kanban UI with status colors
4. **Polish** - Loading states, error handling, refresh button

## Testing Strategy

- Unit tests: Component rendering with mock data
- Integration tests: Export script produces valid JSON
- Manual testing: Visual verification with real Beads data

## Open Questions

- [x] Data access method → CLI wrapper chosen
- [x] Display scope → Full hierarchy chosen
- [ ] Auto-refresh interval? (or manual only)

## References

- Beads CLI: `bd --help`
- Existing React setup: `examples/beads-visualizer/`
- Threadwork config: `examples/beads-visualizer/.threadwork.yaml`
